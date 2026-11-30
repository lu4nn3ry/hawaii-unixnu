#!/usr/bin/env python3
"""Mount the built kernel.macho into a payload FAT and produce the final
AVB-signed boot.img for gate 6.

The stock Android boot.img header declares a 25 MiB kernel slot and a ~9 MiB
ramdisk slot.  A real Mach-O kernel does not fit in that FAT.  We redistribute
the two declared slot sizes while keeping their sum -- and therefore the DTB
offset (0x2125800) -- unchanged:

    aligned(kernel_size) + aligned(ramdisk_size) == stock sum

The BootShim + FD is byte-identical to the input and the FAT is byte-identical
to the payload used to pack the image.  Only the two header size fields change.
"""

from __future__ import annotations

import hashlib
import pathlib
import shutil
import struct
import subprocess
import sys

WORK = pathlib.Path("/home/luan/unixnu/hawaii-unixnu/.local/work")
ROOT = WORK.parents[1]
BASE = WORK / "boot_b.full.bin"
SHIM = WORK / "build/bootshim_fd.bin"
KERNEL = WORK / "kernel.macho"
SOURCE_FAT = WORK / "xnu-prep/payload_fat.img"
OUT = WORK / "xnu-build"
KEY = WORK / "halium/avb-test-key.pem"
SALT = "f83b993601311bca149a573c1e737666ff011f6cf2aa2a5ae822f91b97af0991"
# cboot reads the security header at kernel-relative offset 0x11e860 before
# AVB. The kernel field starts at file offset 0x800, so the file offset is
# 0x11f060. The shim+FD has unused FF there; the stock boot_b has the real
# header and cert. Preserve it, otherwise cert_key aborts before img_ver[].
SECHDR_OFFSET = 0x800 + 0x11e860
SECHDR_SIZE = 0x4000


def sha(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def align(n: int, ps: int) -> int:
    return (n + ps - 1) // ps * ps


def run(argv: list[str], **kwargs):
    print("+", " ".join(str(a) for a in argv), flush=True)
    return subprocess.run([str(a) for a in argv], check=True, **kwargs)


def main() -> None:
    for path in (BASE, SHIM, KERNEL, SOURCE_FAT, KEY):
        if not path.is_file():
            sys.exit(f"entrada ausente: {path}")

    base = BASE.read_bytes()
    ps = struct.unpack_from("<I", base, 0x24)[0]
    stock_kslot = align(struct.unpack_from("<I", base, 8)[0], ps)
    stock_rslot = align(struct.unpack_from("<I", base, 0x10)[0], ps)
    dt_off = ps + stock_kslot + stock_rslot
    print(f"page={ps} stock kernel slot={stock_kslot:#x} ramdisk slot={stock_rslot:#x}")
    print(f"DTB permanece em {dt_off:#x}")

    shim = SHIM.read_bytes()
    kernel = KERNEL.read_bytes()

    # Round the FAT down to a 32-sector (16 KiB) geometry that mformat likes;
    # hand the remainder back to the kernel slot so the DTB offset is exact.
    track = 32 * 512
    rslot = (dt_off - ps - align(len(shim), ps)) // track * track
    kslot = dt_off - ps - rslot
    assert kslot >= align(len(shim), ps), (kslot, len(shim))
    assert rslot > len(kernel) + 2 * 1024 * 1024, (rslot, len(kernel))

    sectors = rslot // 512
    assert sectors % 32 == 0
    cylinders = sectors // 32
    assert cylinders * 32 * 512 == rslot
    print(f"novo kernel slot={kslot:#x} ramdisk slot={rslot:#x} "
          f"FAT cylinders={cylinders} heads=1 spt=32")

    fat = OUT / "payload_gate6.img"
    fat.unlink(missing_ok=True)
    run(["mformat", "-C", "-t", str(cylinders), "-h", "1", "-s", "32", "-c", "1",
         "-m", "248", "-i", fat])

    toml = OUT / "unixnu_gate6.toml"
    with toml.open("wb") as stream:
        run(["mtype", "-i", SOURCE_FAT, "::/EFI/UniXNU/unixnu.toml"],
            stdout=stream)
    text = toml.read_text()
    old = next((line for line in text.splitlines() if line.startswith("default =")), "")
    assert old, text
    text = text.replace(old, 'default = "ios"', 1)
    text = text.replace("(kernel not packaged yet)", "(kernel integrado)", 1)
    # Ship the exact boot args proven by gate 13.  fips_mode=320 is required by
    # corecrypto_kext_start() (NOINTEG|NOPANIC); the production ADT has only
    # cpu0 in state=running, so cpus=1 is needed to leave the topology parser,
    # and kt_fixed_zones=120 avoids the kalloc.c assert.  These are not QEMU
    # workarounds: the same ADT and kernel run on the device.
    required = ("cpus=1", "kt_fixed_zones=120", "fips_mode=320")
    args_line = next((line for line in text.splitlines()
                      if line.startswith("args = ")), "")
    if args_line:
        value = args_line.partition("=")[2].strip().strip('"').strip("'").strip()
        words = value.split()
        words += [arg for arg in required if not any(w.startswith(arg.split("=")[0] + "=") for w in words)]
        text = text.replace(args_line, 'args = "' + " ".join(words) + '"', 1)
    toml.write_text(text)

    for directory in ("::/EFI", "::/EFI/UniXNU", "::/EFI/UniXNU/Payloads"):
        run(["mmd", "-i", fat, directory], stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL)
    run(["mcopy", "-i", fat, "-o", toml, "::/EFI/UniXNU/unixnu.toml"])
    run(["mcopy", "-i", fat, "-o", KERNEL, "::/EFI/UniXNU/Payloads/kernel.macho"])

    mod_base = OUT / "boot_base_gate6.bin"
    data = bytearray(base)
    struct.pack_into("<I", data, 8, kslot)
    struct.pack_into("<I", data, 0x10, rslot)
    mod_base.write_bytes(data)

    unsigned = OUT / "boot_gate6_unsigned.img"
    signed = OUT / "boot_kernel_payload_avb.img"
    run([sys.executable, str(ROOT / "scripts/pack_unixnu_boot.py"),
         "--base", mod_base, "--bootshim", SHIM, "--payload", fat,
         "--output", unsigned, "--no-sign"])

    # One deliberate change: put the stock sechdr/cert back into the unused FF
    # hole of our shim+FD. Without it the A boot stops at cert_key and never
    # reaches sprd_get_all_imgversion()/AVB. Refuse to overwrite real bytes.
    image = bytearray(unsigned.read_bytes())
    stock = BASE.read_bytes()
    hole = bytes(image[SECHDR_OFFSET:SECHDR_OFFSET + SECHDR_SIZE])
    if any(b != 0xff for b in hole):
        sys.exit("sechdr hole is no longer FF; refusing to overwrite firmware")
    image[SECHDR_OFFSET:SECHDR_OFFSET + SECHDR_SIZE] = \
        stock[SECHDR_OFFSET:SECHDR_OFFSET + SECHDR_SIZE]
    unsigned.write_bytes(image)

    # The stock U-Boot parser expects avbtool's hash footer (major 1, BE64
    # offsets, hash descriptor in vbmeta). scripts/avb_sign.py writes the old
    # proprietary format and must not be used for a boot candidate.
    shutil.copyfile(unsigned, signed)
    avb = subprocess.run([sys.executable, str(WORK / "halium/avbtool.py"),
                          "add_hash_footer", "--image", str(signed),
                          "--partition_name", "boot", "--partition_size",
                          str(64 * 1024 * 1024), "--key", str(KEY),
                          "--algorithm", "SHA256_RSA4096",
                          "--rollback_index", "2", "--salt", SALT],
                         check=True, capture_output=True, text=True)
    print(avb.stdout.strip()[-600:])

    print("kernel:", sha(KERNEL))
    print("payload:", sha(fat))
    print("unsigned:", sha(unsigned))
    print("signed:", sha(signed), signed.stat().st_size)


if __name__ == "__main__":
    main()
