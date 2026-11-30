#!/usr/bin/env python3
"""Gate 11: dontpad tip 3 -- boot.img com apenas o stub UEFI e payload externo.

O boot image de teste mantem exatamente a geometria do gate 6 (slots de
kernel/ramdisk e DTB em 0x2125800).  A unica mudanca e que o FAT interno nao
contem unixnu.toml nem kernel.macho: o payload pesado vive em uma imagem
FAT32/ESP separada, destinada a `userdata`/SD.

Nada e gravado no aparelho.  Falta de artefatos retorna SKIP, nao um PASS
falso.  Saida JSON com checks, status e hashes.
"""

from __future__ import annotations

import hashlib
import json
import struct
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def detect_work() -> Path:
    explicit = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None
    candidates = [explicit, HERE.parent, HERE.parent.parent]
    for candidate in candidates:
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return explicit or HERE.parent


WORK = detect_work()
BUILD = WORK / "xnu-build"
UNSIGNED = BUILD / "boot_stub_external_unsigned.img"
SIGNED = BUILD / "boot_stub_external_avb.img"
STUB_FAT = BUILD / "stub_ramdisk.img"
ESP = BUILD / "unixnu-external-esp.img"
MANIFEST = BUILD / "stub_external.json"
BUILDER = BUILD / "build_stub_external.py"
REFERENCE = WORK / "boot_b.full.bin"
KERNEL = WORK / "kernel.macho"
ADT = WORK / "adt/hawaii.adt"

EXPECTED_KERNEL_SLOT = 4198400
EXPECTED_RAMDISK_SLOT = 30556160
EXPECTED_DT_OFF = 0x2125800
PARTITION_SIZE = 67108864


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def mtype(image: Path, member: str) -> bytes | None:
    proc = subprocess.run(["mtype", "-i", str(image), f"::{member}"],
                          capture_output=True, timeout=120)
    return proc.stdout if proc.returncode == 0 else None


def main() -> int:
    required = {
        "boot_stub_external_unsigned.img": UNSIGNED.is_file(),
        "boot_stub_external_avb.img": SIGNED.is_file(),
        "stub_ramdisk.img": STUB_FAT.is_file(),
        "unixnu-external-esp.img": ESP.is_file(),
        "stub_external.json": MANIFEST.is_file(),
        "boot_b.full.bin": REFERENCE.is_file(),
        "kernel.macho": KERNEL.is_file(),
        "hawaii.adt": ADT.is_file(),
    }
    missing = [name for name, ok in required.items() if not ok]
    if missing:
        print(json.dumps({
            "status": "SKIP", "checks": [], "failed": [], "skipped": missing,
            "artifacts": {"work": str(WORK)},
            "note": "Artefatos do payload externo ausentes: gate 11 nao executada.",
        }, indent=2, ensure_ascii=False))
        return 0

    checks = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": detail[:400]})

    raw = UNSIGNED.read_bytes()
    signed = SIGNED.read_bytes()
    stock = REFERENCE.read_bytes()
    kernel_size = struct.unpack_from("<I", raw, 8)[0]
    ramdisk_size = struct.unpack_from("<I", raw, 0x10)[0]
    second_size = struct.unpack_from("<I", raw, 0x18)[0]
    page = struct.unpack_from("<I", raw, 0x24)[0]
    dt_off = page + ((kernel_size + page - 1) // page * page) + \
        ((ramdisk_size + page - 1) // page * page) + \
        ((second_size + page - 1) // page * page)

    check("stub_header_geometry",
          kernel_size == EXPECTED_KERNEL_SLOT
          and ramdisk_size == EXPECTED_RAMDISK_SLOT and page == 2048,
          f"kernel={kernel_size} ramdisk={ramdisk_size} page={page}")
    check("stub_dtb_offset", dt_off == EXPECTED_DT_OFF,
          f"dtb=0x{dt_off:x} esperado=0x{EXPECTED_DT_OFF:x}")
    dtb_size = struct.unpack_from("<I", raw, 0x670)[0]
    check("stub_dtb_identical",
          bool(dtb_size) and raw[dt_off:dt_off + dtb_size] ==
          stock[dt_off:dt_off + dtb_size],
          f"dtb_size={dtb_size}")
    check("stub_signed_prefix", signed[:len(raw)] == raw,
          f"unsigned={len(raw)} signed={len(signed)}")
    footer = signed.rfind(b"AVBf")
    check("stub_avb_footer", footer > len(raw) and footer > 0,
          f"AVBf @ 0x{footer:x}" if footer > 0 else "sem AVBf")
    check("stub_partition_size", len(signed) <= PARTITION_SIZE,
          f"{len(signed)} <= {PARTITION_SIZE}")

    listing = subprocess.run(["mdir", "-s", "-i", str(STUB_FAT), "::"],
                             capture_output=True, text=True, timeout=60)
    tree = (listing.stdout + listing.stderr).lower()
    check("stub_fat_no_config_or_kernel",
          "unixnu.toml" not in tree and "kernel.macho" not in tree
          and ".efi" not in tree,
          "FAT interno sem config, kernel ou EFI")

    config = mtype(ESP, "/EFI/UniXNU/unixnu.toml")
    cfg_text = config.decode("utf-8", "replace") if config else ""
    check("esp_has_config", config is not None, str(config is not None))
    check("esp_config_default_ios", 'default = "ios"' in cfg_text,
          "default = \"ios\"")
    check("esp_config_external_darwinboot",
          'path = "Payloads/DarwinBoot.efi"' in cfg_text
          and 'path = "Payloads/kernel.macho"' in cfg_text,
          "DarwinBoot e kernel referenciados")

    for name, reference in (
        ("/EFI/UniXNU/Payloads/kernel.macho", KERNEL),
        ("/EFI/UniXNU/Payloads/kernel.macho.adt", ADT),
    ):
        payload = mtype(ESP, name)
        got = hashlib.sha256(payload).hexdigest() if payload is not None else ""
        check("esp_" + reference.name.replace(".", "_") + "_hash",
              got == sha(reference), f"{got[:16]} vs {sha(reference)[:16]}")

    for name in ("/EFI/BOOT/BOOTAA64.EFI",
                 "/EFI/UniXNU/Payloads/DarwinBoot.efi",
                 "/EFI/UniXNU/Payloads/UniXNU.efi"):
        check("esp_has_" + name.rsplit("/", 1)[-1].lower(),
              mtype(ESP, name) is not None, name)

    try:
        manifest = json.loads(MANIFEST.read_text())
        check("manifest_matches",
              all(manifest.get(key) == sha(path) for key, path in (
                  ("boot_signed_sha256", SIGNED),
                  ("external_esp_sha256", ESP),
                  ("kernel_sha256", KERNEL),
                  ("adt_sha256", ADT),
              )), "hashes do manifesto conferem com os artefatos")
    except (ValueError, OSError) as exc:
        check("manifest_matches", False, repr(exc))

    source = BUILDER.read_text(errors="replace") if BUILDER.is_file() else ""
    check("builder_source_versioned",
          "boot_stub_external_avb.img" in source
          and "unixnu-external-esp.img" in source,
          "gerador dos artefatos presente")

    failed = [c["name"] for c in checks if not c["ok"]]
    print(json.dumps({
        "status": "PASS" if not failed else "FAIL",
        "checks": checks,
        "failed": failed,
        "artifacts": {
            "work": str(WORK),
            "boot_signed_sha256": sha(SIGNED),
            "external_esp_sha256": sha(ESP),
            "kernel_sha256": sha(KERNEL),
            "adt_sha256": sha(ADT),
        },
        "note": ("Artefatos da dica 3 da nota: boot.img sem kernel/config no FAT "
                 "interno e payload completo em ESP externo. Nao prova que o FD "
                 "hawaii consegue montar a particao externa."),
    }, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
