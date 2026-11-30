#!/usr/bin/env python3
"""Dontpad tip 3: boot.img with only the UEFI stub; heavy payload on an
external FAT32/ESP image.

The boot image keeps the exact gate-6 geometry (same kernel/ramdisk slots and
DTB at 0x2125800).  The only change is that the in-boot ramdisk FAT is empty:
no unixnu.toml, no kernel.macho.  All heavy files move to a separate FAT32
image intended for the `unixnu` partition created by the dual-system helper or
an SD card.

Nothing here is written to the device.  Outputs:

  boot_stub_external_unsigned.img
  boot_stub_external_avb.img     (AVB SHA256_RSA4096, rollback index 2)
  unixnu-external-esp.img        (FAT32/ESP with config, EFIs, kernel and ADT)
  stub_external.json             (hashes for the regression gate)
"""

from __future__ import annotations

import hashlib
import json
import os
import pathlib
import shutil
import struct
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent


def detect_work() -> pathlib.Path:
    """Accept an explicit WORK_DIR, then probe the canonical .local/work tree."""
    candidates = [pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else None,
                  pathlib.Path(os.environ.get("UNIXNU_WORK") or ""),
                  HERE.parent, HERE.parent.parent]
    for candidate in candidates:
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate.resolve()
    return (candidates[0] or HERE.parent).resolve()


WORK = detect_work()
ROOT = WORK.parents[1]
UNI = pathlib.Path(os.environ.get("UNIXNU_ROOT") or (WORK.parents[2] / "UniXNU"))

BASE = WORK / "boot_b.full.bin"
SHIM = WORK / "build/bootshim_fd.bin"
KERNEL = WORK / "kernel.macho"
ADT = WORK / "adt/hawaii.adt"
SOURCE_TOML = WORK / "xnu-build/unixnu_gate6.toml"
UNIXNU_EFI = UNI / "package/Build/UniXNU/DEBUG_CLANGPDB/AARCH64/UniXNU.efi"
DARWIN_EFI = UNI / "build/DarwinBoot/DEBUG_CLANGPDB/AARCH64/DarwinBoot.efi"
KEY = WORK / "halium/avb-test-key.pem"
AVBTOOL = WORK / "halium/avbtool.py"
OUT = WORK / "xnu-build"

SALT = "f83b993601311bca149a573c1e737666ff011f6cf2aa2a5ae822f91b97af0991"
PARTITION_SIZE = 67108864


def sha(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def align(value: int, page: int) -> int:
    return (value + page - 1) // page * page


def run(argv: list, **kwargs):
    print("+", " ".join(str(a) for a in argv), flush=True)
    return subprocess.run([str(a) for a in argv], check=True, **kwargs)


def make_fat(path: pathlib.Path, sectors: int, spt: int = 32) -> None:
    """Create an exact-size FAT image with mtools CHS geometry."""
    assert sectors % spt == 0, (sectors, spt)
    cylinders = sectors // spt
    path.unlink(missing_ok=True)
    run(["mformat", "-C", "-t", str(cylinders), "-h", "1", "-s", str(spt),
         "-c", "1", "-m", "248", "-i", path])


def main() -> None:
    inputs = (BASE, SHIM, KERNEL, ADT, SOURCE_TOML, UNIXNU_EFI, DARWIN_EFI,
              KEY, AVBTOOL)
    missing = [str(p) for p in inputs if not p.is_file()]
    if missing:
        sys.exit("entradas ausentes: " + ", ".join(missing))

    base = BASE.read_bytes()
    page = struct.unpack_from("<I", base, 0x24)[0]
    stock_kslot = align(struct.unpack_from("<I", base, 8)[0], page)
    stock_rslot = align(struct.unpack_from("<I", base, 0x10)[0], page)
    dt_off = page + stock_kslot + stock_rslot

    shim = SHIM.read_bytes()
    track = 32 * 512
    rslot = (dt_off - page - align(len(shim), page)) // track * track
    kslot = dt_off - page - rslot
    assert kslot >= align(len(shim), page)
    assert dt_off == page + kslot + rslot

    # ---- in-boot ramdisk: empty FAT, deliberately no unixnu.toml ---------
    stub = OUT / "stub_ramdisk.img"
    make_fat(stub, rslot // 512)
    listing = subprocess.run(["mdir", "-s", "-i", str(stub), "::"],
                             capture_output=True, text=True, check=True)
    assert "unixnu.toml" not in listing.stdout
    assert "kernel.macho" not in listing.stdout

    # ---- boot image (same geometry as gate 6) + AVB ----------------------
    mod_base = OUT / "boot_base_stub_external.bin"
    data = bytearray(base)
    struct.pack_into("<I", data, 8, kslot)
    struct.pack_into("<I", data, 0x10, rslot)
    mod_base.write_bytes(data)

    unsigned = OUT / "boot_stub_external_unsigned.img"
    signed = OUT / "boot_stub_external_avb.img"
    run([sys.executable, str(ROOT / "scripts/pack_unixnu_boot.py"),
         "--base", mod_base, "--bootshim", SHIM, "--payload", stub,
         "--output", unsigned, "--no-sign"])
    shutil.copyfile(unsigned, signed)
    run([sys.executable, str(AVBTOOL), "add_hash_footer",
         "--image", signed, "--partition_name", "boot",
         "--partition_size", str(PARTITION_SIZE), "--key", KEY,
         "--algorithm", "SHA256_RSA4096", "--rollback_index", "2",
         "--salt", SALT])

    # ---- external ESP with the heavy payload ----------------------------
    esp = OUT / "unixnu-external-esp.img"
    make_fat(esp, 128 * 1024)  # 64 MiB FAT32/ESP
    for directory in ("::/EFI", "::/EFI/BOOT", "::/EFI/UniXNU",
                      "::/EFI/UniXNU/Payloads"):
        run(["mmd", "-i", esp, directory], stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL)

    config = OUT / "unixnu_external.toml"
    text = SOURCE_TOML.read_text()
    text = text.replace('title = "iOS 16.7.16 (kernel integrado)"',
                        'title = "iOS 16.7.16 (payload externo)"')
    text = text.replace("[kits]\nautoload = false\n",
                        "[kits]\nautoload = false\n\n"
                        "[[driver]]\n"
                        'path = "Payloads/DarwinBoot.efi"\n')
    config.write_text(text)

    run(["mcopy", "-i", esp, "-o", UNIXNU_EFI, "::/EFI/BOOT/BOOTAA64.EFI"])
    run(["mcopy", "-i", esp, "-o", config, "::/EFI/UniXNU/unixnu.toml"])
    for source, target in (
        (KERNEL, "Payloads/kernel.macho"),
        (ADT, "Payloads/kernel.macho.adt"),
        (DARWIN_EFI, "Payloads/DarwinBoot.efi"),
        (UNIXNU_EFI, "Payloads/UniXNU.efi"),
    ):
        run(["mcopy", "-i", esp, "-o", source, f"::/EFI/UniXNU/{target}"])

    report = {
        "work_layout": {
            "page_size": page,
            "kernel_slot": kslot,
            "ramdisk_slot": rslot,
            "dtb_offset": dt_off,
        },
        "stub_ramdisk": str(stub),
        "stub_ramdisk_sha256": sha(stub),
        "boot_unsigned": str(unsigned),
        "boot_unsigned_sha256": sha(unsigned),
        "boot_signed": str(signed),
        "boot_signed_sha256": sha(signed),
        "external_esp": str(esp),
        "external_esp_sha256": sha(esp),
        "kernel_sha256": sha(KERNEL),
        "adt_sha256": sha(ADT),
        "unixnu_efi_sha256": sha(UNIXNU_EFI),
        "darwin_boot_efi_sha256": sha(DARWIN_EFI),
    }
    manifest = OUT / "stub_external.json"
    manifest.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n")
    print(json.dumps(report, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
