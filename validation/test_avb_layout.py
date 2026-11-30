#!/usr/bin/env python3
"""Regressao de metadados AVB/DTB do boot.img hawaii.

Verifica que o footer e o vbmeta seguem o formato do `avbtool add_hash_footer`
usado pelo U-Boot stock, e que o ponteiro do DTB continua dentro da imagem
assinada e aponta para os mesmos bytes do boot_b sagrado.

Uso:
  python3 test_avb_layout.py IMAGE [REFERENCE_BOOT_B]

Sai 0 se todos os checks passarem, 1 caso contrario. Imprime JSON com os
checks. Chamado pela gate 6 em validate.py, portanto entra na regressao
completa de `run_regression.py`.
"""

from __future__ import annotations

import hashlib
import json
import re
import struct
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORK = HERE.parent.parent  # artefatos locais em .local/work, fora do repo
AVBTOOL = WORK / "halium/avbtool.py"
REFERENCE = WORK / "boot_b.full.bin"
PARTITION_SIZE = 67108864
SALT = "f83b993601311bca149a573c1e737666ff011f6cf2aa2a5ae822f91b97af0991"
VBMETA_SIZE = 0x840
DTB_LEN = 175466


def alignto(value: int, page: int) -> int:
    return ((value + page - 1) // page) * page


def boot_header(data: bytes) -> dict:
    if data[:8] != b"ANDROID!":
        raise ValueError("magic ANDROID! ausente")
    (ksz, _ka, rsz, _ra, ssz, _sa, _tags, page,
     _hv, _ov) = struct.unpack_from("<10I", data, 8)
    return {
        "page_size": page,
        "dt_off": page + alignto(ksz, page) + alignto(rsz, page)
                  + alignto(ssz, page),
    }


def info_fields(image: Path) -> dict:
    proc = subprocess.run(
        [sys.executable, str(AVBTOOL), "info_image", "--image", str(image)],
        capture_output=True, text=True, timeout=120,
    )
    if proc.returncode != 0:
        raise ValueError((proc.stderr + proc.stdout).strip()[:400])
    text = proc.stdout

    def one(pattern: str) -> str:
        m = re.search(pattern, text, re.MULTILINE)
        if not m:
            raise ValueError(f"campo ausente no avbtool info_image: {pattern}")
        return m.group(1).strip()

    return {
        "footer_version": one(r"^\s*Footer version:\s+(\S+)"),
        "original_size": int(one(r"^\s*Original image size:\s+(\d+) bytes")),
        "vbmeta_offset": int(one(r"^\s*VBMeta offset:\s+(\d+)")),
        "vbmeta_size": int(one(r"^\s*VBMeta size:\s+(\d+) bytes")),
        "algorithm": one(r"^\s*Algorithm:\s+(\S+)"),
        "rollback": int(one(r"^\s*Rollback Index:\s+(\d+)")),
        "salt": one(r"^\s*Salt:\s+([0-9a-fA-F]+)").lower(),
        "digest": one(r"^\s*Digest:\s+([0-9a-fA-F]+)").lower(),
        "descriptor_size": int(one(r"^\s*Image Size:\s+(\d+) bytes")),
    }


def main() -> int:
    if len(sys.argv) not in (2, 3):
        print("uso: test_avb_layout.py IMAGE [REFERENCE_BOOT_B]", file=sys.stderr)
        return 2
    image = Path(sys.argv[1])
    reference = Path(sys.argv[2]) if len(sys.argv) == 3 else REFERENCE

    checks: list[dict] = []

    def check(name: str, ok: bool, detail: str) -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:400]})

    raw = image.read_bytes()
    ref = reference.read_bytes()

    check("partition_size", len(raw) == PARTITION_SIZE, f"{len(raw)} bytes")
    check("android_magic", raw[:8] == b"ANDROID!", repr(raw[:8]))

    footer_pos = raw.rfind(b"AVBf")
    if footer_pos != len(raw) - 64:
        check("footer_magic", False, f"AVBf em {hex(footer_pos)}, esperado 0x3ffffc0")
        _finish(checks)
        return 1

    major, minor = struct.unpack_from(">II", raw, footer_pos + 4)
    image_size, vbmeta_off, vbmeta_size = struct.unpack_from(">QQQ", raw, footer_pos + 12)
    check("footer_version", (major, minor) == (1, 0), f"{major}.{minor}")
    check("footer_offsets_be64", image_size > 0 and vbmeta_off > image_size
          and vbmeta_size == VBMETA_SIZE,
          f"image=0x{image_size:x} vbmeta=0x{vbmeta_off:x} size=0x{vbmeta_size:x}")

    hdr = boot_header(raw)
    ref_hdr = boot_header(ref)
    dt_off, ref_dt_off = hdr["dt_off"], ref_hdr["dt_off"]
    check("dtb_offset_matches_stock", dt_off == ref_dt_off,
          f"imagem=0x{dt_off:x} stock=0x{ref_dt_off:x}")
    check("dtb_inside_signed_image", dt_off + DTB_LEN <= image_size,
          f"dtb termina em 0x{dt_off + DTB_LEN:x}, image_size=0x{image_size:x}")
    check("dtb_bytes_match_stock", raw[dt_off:dt_off + DTB_LEN]
          == ref[ref_dt_off:ref_dt_off + DTB_LEN],
          f"DTB 0x{dt_off:x}..0x{dt_off + DTB_LEN:x} byte-idêntico ao stock")
    check("armd_in_kernel", raw[hdr["page_size"] + 0x38:hdr["page_size"] + 0x3c]
          == b"ARMd", f"0x{hdr['page_size'] + 0x38:x}")

    check("vbmeta_aligned_after_image", vbmeta_off == alignto(image_size, 4096),
          f"0x{vbmeta_off:x} vs 0x{alignto(image_size, 4096):x}")

    if vbmeta_off + 4 <= len(raw):
        check("vbmeta_magic", raw[vbmeta_off:vbmeta_off + 4] == b"AVB0",
              repr(raw[vbmeta_off:vbmeta_off + 4]))
        vb_major = struct.unpack_from(">I", raw, vbmeta_off + 4)[0]
        check("vbmeta_libavb_major", vb_major == 1, str(vb_major))
    else:
        check("vbmeta_magic", False, "offset fora da partição")
        check("vbmeta_libavb_major", False, "offset fora da partição")

    try:
        info = info_fields(image)
    except Exception as exc:
        for name in ("avbtool_info", "avbtool_algorithm", "avbtool_rollback",
                     "avbtool_salt", "avbtool_digest", "avbtool_sizes"):
            check(name, False, str(exc))
        _finish(checks)
        return 1

    check("avbtool_info", info["footer_version"] == "1.0",
          f"footer {info['footer_version']}")
    check("avbtool_algorithm", info["algorithm"] == "SHA256_RSA4096",
          info["algorithm"])
    check("avbtool_rollback", info["rollback"] == 2, str(info["rollback"]))
    check("avbtool_salt", info["salt"] == SALT, info["salt"])
    # avbtool calcula o hash do descritor como SHA256(salt || imagem).
    want_digest = hashlib.sha256(bytes.fromhex(SALT) + raw[:image_size]).hexdigest()
    check("avbtool_digest", info["digest"] == want_digest,
          f"{info['digest']} vs {want_digest}")
    check("avbtool_sizes",
          info["original_size"] == image_size
          and info["descriptor_size"] == image_size
          and info["vbmeta_offset"] == vbmeta_off
          and info["vbmeta_size"] == vbmeta_size,
          f"info={info['original_size']}/{info['descriptor_size']}/"
          f"{info['vbmeta_offset']}/{info['vbmeta_size']}")

    return _finish(checks)


def _finish(checks: list[dict]) -> int:
    failed = [c["name"] for c in checks if not c["ok"]]
    print(json.dumps({
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
    }, indent=2, ensure_ascii=False))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
