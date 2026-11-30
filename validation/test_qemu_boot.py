#!/usr/bin/env python3
"""Gate 10: boot do kernel/ADT reais do hawaii em QEMU, ate o entry do XNU.

O hardware nao produz markers `UNIXNU:`/`DARWINBOOT:` (gate 8 fechada), mas o
mesmo kernel Mach-O e o mesmo ADT podem ser validados antes do shim: nesta
emulacao o firmware upstream UniXNU inicia, o DarwinBoot aceita o sidecar
`.adt` e entrega o kernel real. Sondas de entrada desenham tres faixas no
framebuffer: verde = handoff do DarwinBoot, azul = entry do kernel (MMU off),
magenta = imediatamente antes de ligar a MMU. A presenca das tres, nessa ordem,
e a prova deterministica de que o XNU realmente executou.

Uso:
  UNIXNU_ROOT=/caminho/para/UniXNU python3 test_qemu_boot.py [WORK_DIR]

Variaveis opcionais: UNIXNU_ROOT, UNIXNU_KERNEL, QEMU_FIRMWARE.
Nada e gravado no aparelho; o ESP e montado em um diretorio temporario e o
kernel com sondas e uma copia. Saida JSON com checks, status e hashes.
Integrado como gate 10 em validate.py e na regressao completa.
"""

from __future__ import annotations

import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent


def detect_work() -> Path:
    explicit = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None
    # diretorio canonico (.local/work) ou espelho versionado (worktree/validation)
    candidates = [explicit, HERE.parent, HERE.parent.parent]
    for candidate in candidates:
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return explicit or HERE.parent


WORK = detect_work()
ADT = WORK / "adt/hawaii.adt"


def detect_unixnu() -> Path:
    given = os.environ.get("UNIXNU_ROOT")
    if given:
        return Path(given).resolve()
    # layout padrao: <workspace>/UnixNU ao lado do repositorio do device
    return WORK.parents[2] / "UniXNU"


UNIXNU = detect_unixnu()
RUNNER = UNIXNU / "package/Scripts/qemu-run.py"
UNIXNU_EFI = UNIXNU / "package/Build/Out/AARCH64-DEBUG/UniXNU.efi"
DARWINBOOT_EFI = UNIXNU / "build/DarwinBoot/DEBUG_CLANGPDB/AARCH64/DarwinBoot.efi"
KERNEL = Path(os.environ.get("UNIXNU_KERNEL",
                             str(UNIXNU / "out/hawaii/ipados-17.7.11-21H461/hawaii/kernel/kernel.macho")))
PROBE = HERE / "qemu/patch-xnu-entry-probe.py"
FIRMWARE = os.environ.get("QEMU_FIRMWARE")

EXPECTS = [
    r"UNIXNU: config: loaded \\EFI\\UniXNU\\unixnu\.toml",
    r"UNIXNU: menu: shown",
    r"DARWINBOOT: loader v2 installed EL1",
    r"DARWINBOOT: ARM64 va=0x",
    r"DARWINBOOT: inputs validated; exiting boot services",
    r"DARWINBOOT: hand-off to the kernel",
]
REJECTS = [r"DARWINBOOT: boot refused"]

TOML = """version = 1

[boot]
timeout = 10
default = "ios"

[ui]
title = "UniXNU hawaii (QEMU)"

[kits]
autoload = false

[[driver]]
path = "Payloads/DarwinBoot.efi"

[[entry]]
id = "ios"
title = "iOS hawaii (ADT real)"
type = "xnu"
path = "Payloads/kernel.macho"
args = "-v serial=3"
"""


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def png_rows(path: Path):
    """Decodificador PNG minimo (8-bit RGB) sem dependencias externas."""
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("PNG invalido")
    pos = 8
    compressed = b""
    width = height = 0
    while pos + 8 <= len(data):
        length = struct.unpack_from(">I", data, pos)[0]
        tag = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + length]
        pos += 12 + length
        if tag == b"IHDR":
            width, height, depth, color, _, _, _ = struct.unpack_from(">IIBBBBB", body)
            if depth != 8 or color != 2:
                raise ValueError(f"PNG esperado 8-bit RGB, recebido depth={depth} color={color}")
        elif tag == b"IDAT":
            compressed += body
        elif tag == b"IEND":
            break
    raw = zlib.decompress(compressed)
    stride = width * 3
    if len(raw) != (stride + 1) * height:
        raise ValueError("raster PNG incompleto")
    rows = []
    offset = 0
    previous = bytearray(stride)
    for _ in range(height):
        kind = raw[offset]
        row = bytearray(raw[offset + 1:offset + 1 + stride])
        offset += stride + 1
        for i in range(stride):
            left = row[i - 3] if i >= 3 else 0
            up = previous[i]
            upper_left = previous[i - 3] if i >= 3 else 0
            if kind == 1:
                row[i] = (row[i] + left) & 0xFF
            elif kind == 2:
                row[i] = (row[i] + up) & 0xFF
            elif kind == 3:
                row[i] = (row[i] + ((left + up) // 2)) & 0xFF
            elif kind == 4:
                p = left + up - upper_left
                a, b, c = abs(p - left), abs(p - up), abs(p - upper_left)
                predictor = left if a <= b and a <= c else (up if b <= c else upper_left)
                row[i] = (row[i] + predictor) & 0xFF
            elif kind != 0:
                raise ValueError(f"filtro PNG desconhecido: {kind}")
        rows.append(row)
        previous = row
    return width, rows


def bar_rows(rows, rgb: tuple[int, int, int]) -> list[int]:
    target = bytes(rgb)
    width = len(rows[0]) // 3
    found = []
    for y, row in enumerate(rows):
        hits = 0
        for i in range(0, len(row), 3):
            if row[i:i + 3] == target:
                hits += 1
                if hits > width // 2:
                    found.append(y)
                    break
    return found


def main() -> int:
    checks = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:400]})

    required = {
        "qemu_binary": shutil.which("qemu-system-aarch64"),
        "runner": RUNNER if RUNNER.is_file() else None,
        "unixnu_efi": UNIXNU_EFI if UNIXNU_EFI.is_file() else None,
        "darwinboot_efi": DARWINBOOT_EFI if DARWINBOOT_EFI.is_file() else None,
        "kernel": KERNEL if KERNEL.is_file() else None,
        "adt": ADT if ADT.is_file() else None,
        "probe": PROBE if PROBE.is_file() else None,
    }
    missing = [name for name, value in required.items() if not value]
    if missing:
        result = {
            "status": "SKIP", "checks": [], "failed": [], "skipped": missing,
            "artifacts": {"unixnu_root": str(UNIXNU), "work": str(WORK)},
            "note": "QEMU/artefatos indisponiveis: gate 10 nao executada neste ambiente.",
        }
        print(json.dumps(result, indent=2, ensure_ascii=False))
        return 0

    kernel_hash = sha256(KERNEL)
    adt_hash = sha256(ADT)
    with tempfile.TemporaryDirectory(prefix="hawaii-qemu-gate10-") as tmp:
        root = Path(tmp)
        esp = root / "esp"
        payloads = esp / "EFI/UniXNU/Payloads"
        payloads.mkdir(parents=True)
        (esp / "EFI/BOOT").mkdir()
        (esp / "EFI/BOOT/BOOTAA64.EFI").write_bytes(UNIXNU_EFI.read_bytes())
        (payloads / "DarwinBoot.efi").write_bytes(DARWINBOOT_EFI.read_bytes())
        (payloads / "kernel.macho.adt").write_bytes(ADT.read_bytes())
        (esp / "EFI/UniXNU/unixnu.toml").write_text(TOML)

        patched = root / "kernel-probe.macho"
        shutil.copyfile(KERNEL, patched)
        probe = subprocess.run(
            [sys.executable, str(PROBE), str(patched), "--no-reset"],
            capture_output=True, text=True, timeout=120)
        probe_out = (probe.stdout + probe.stderr).strip()
        check("probe_applied", probe.returncode == 0
              and "stage 1 blue bar" in probe_out
              and "stage 2 magenta bar" in probe_out, probe_out[:300])
        if not checks[-1]["ok"]:
            failed = [c["name"] for c in checks if not c["ok"]]
            print(json.dumps({"status": "FAIL", "checks": checks, "failed": failed,
                              "artifacts": {"kernel": kernel_hash, "adt": adt_hash}},
                             indent=2, ensure_ascii=False))
            return 1
        shutil.copyfile(patched, payloads / "kernel.macho")

        check("esp_staged",
              (payloads / "kernel.macho").is_file()
              and (payloads / "kernel.macho.adt").is_file()
              and (payloads / "DarwinBoot.efi").is_file()
              and (esp / "EFI/BOOT/BOOTAA64.EFI").is_file()
              and (esp / "EFI/UniXNU/unixnu.toml").is_file(), str(payloads))
        check("adt_staged_hash", sha256(payloads / "kernel.macho.adt") == adt_hash,
              adt_hash[:16])
        check("kernel_staged_hash", sha256(payloads / "kernel.macho") == sha256(patched),
              kernel_hash[:16])

        log = root / "qemu.log"
        png = root / "handoff.png"
        cmd = [sys.executable, str(RUNNER), str(esp),
               "--log", str(log), "--screenshot", str(png),
               "--menu-marker", r"DARWINBOOT: hand-off to the kernel",
               "--timeout", "75", "--finish-on-expect"]
        if FIRMWARE:
            cmd += ["--firmware", FIRMWARE]
        for pattern in EXPECTS:
            cmd += ["--expect", pattern]
        for pattern in REJECTS:
            cmd += ["--reject", pattern]
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=150)
            runner_out = (run.stdout + run.stderr).strip()
        except subprocess.TimeoutExpired as exc:
            run = None
            runner_out = str(exc)[:400]

        check("qemu_runner_returncode", run is not None and run.returncode == 0,
              runner_out[-600:])
        clean = log.with_suffix(".clean.log")
        text = clean.read_text(errors="replace") if clean.is_file() else ""
        for index, pattern in enumerate(EXPECTS):
            label = ["config_loaded", "menu_shown", "loader_el1", "loader_args",
                     "boot_services_exit", "kernel_handoff"][index]
            check(f"marker_{label}", re.search(pattern, text) is not None, pattern)
        for pattern in REJECTS:
            check("no_boot_refused", re.search(pattern, text) is None, pattern)

        check("screenshot_present", png.is_file(), str(png))
        if png.is_file():
            try:
                width, rows = png_rows(png)
                check("screenshot_geometry", width >= 640 and len(rows) >= 480,
                      f"{width}x{len(rows)}")
                green = bar_rows(rows, (0, 255, 0))
                blue = bar_rows(rows, (0, 0, 255))
                magenta = bar_rows(rows, (255, 0, 255))
                check("green_bar_handoff", len(green) >= 20 and green[0] <= 5,
                      f"linhas {green[:1]}..{green[-1:]} total={len(green)}")
                check("blue_bar_kernel_entry", len(blue) >= 20 and blue[-1] < (magenta[0] if magenta else 10**9),
                      f"linhas {blue[:1]}..{blue[-1:]} total={len(blue)}")
                check("magenta_bar_pre_mmu", len(magenta) >= 20 and magenta[0] > (blue[-1] if blue else -1),
                      f"linhas {magenta[:1]}..{magenta[-1:]} total={len(magenta)}")
            except Exception as exc:
                check("screenshot_decode", False, repr(exc))

    failed = [c["name"] for c in checks if not c["ok"]]
    result = {
        "status": "PASS" if not failed else "FAIL",
        "checks": checks,
        "failed": failed,
        "artifacts": {
            "kernel_sha256": kernel_hash,
            "adt_sha256": adt_hash,
            "unixnu_root": str(UNIXNU),
            "runner": str(RUNNER),
            "probe": str(PROBE),
            "runner_output": runner_out[-400:],
        },
        "note": ("QEMU valida firmware/loader/entry/pre-MMU com o kernel e o ADT reais. "
                 "Nao prova drivers de hardware: a sonda de stage 4 em _bsd_init "
                 "nao disparou em 35 s no QEMU virt (UART/ADT sao do hawaii)."),
    }
    print(json.dumps(result, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
