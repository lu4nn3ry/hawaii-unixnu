#!/usr/bin/env python3
"""Gate 17: prova em QEMU que o payload vem da ESP externa do caminho stub.

O ESP interno do boot.img de teste so contem o BOOTAA64.EFI; a config, o
DarwinBoot, o kernel e o ADT vem de `unixnu-external-esp-autoboot.img`, ligado
ao QEMU como disco extra. O log serial precisa mostrar que o UniXNU carregou
o unixnu.toml, iniciou o driver DarwinBoot, entrou no boot entry 'ios' com o
titulo "(payload externo)" e entregou o kernel.

A unica diferenca em relacao ao ESP de producao e `timeout = -1` -> `10`:
a placa nao tem driver de teclado, entao o menu com timeout -1 nunca faz
autoboot. Isso e documentado em STUB-PIVOT.md.

Nada e gravado no aparelho. Saida JSON no formato das outras gates.
"""
from __future__ import annotations

import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent


def detect_work() -> pathlib.Path:
    explicit = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None
    for candidate in (explicit, HERE.parent, HERE.parent.parent):
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return explicit or HERE.parent.parent


WORK = detect_work()
BUILD = WORK / "xnu-build"
UNIXNU = pathlib.Path(os.environ.get("UNIXNU_ROOT") or
                      str(WORK.parents[2] / "UniXNU")).resolve()
RUNNER = UNIXNU / "package/Scripts/qemu-run.py"
ESP = BUILD / "unixnu-external-esp.img"
ESP_AUTO = BUILD / "unixnu-external-esp-autoboot.img"
MANIFEST = BUILD / "stub_external_autoboot.json"
BASE_MANIFEST = BUILD / "stub_external.json"
FIRMWARE = os.environ.get("QEMU_FIRMWARE")

EXPECTS = [
    (r"config_loaded", r"UNIXNU: config: loaded \\EFI\\UniXNU\\unixnu\.toml"),
    (r"menu_shown", r"UNIXNU: menu: shown"),
    (r"loader_el1", r"DARWINBOOT: loader v2 installed EL1"),
    (r"external_driver", r"UNIXNU: driver \\EFI\\UniXNU\\Payloads\\DarwinBoot\.efi "
                         r"\(config\): started"),
    (r"autoboot_default", r"UNIXNU: menu: timeout, booting default 0"),
    (r"external_entry", r"UNIXNU: boot: entry 'ios' "
                        r"\(iOS 16\.7\.16 \(payload externo\)\)"),
    (r"boot_services_exit", r"DARWINBOOT: inputs validated; exiting boot services"),
    (r"kernel_handoff", r"DARWINBOOT: hand-off to the kernel"),
]
REJECTS = [r"DARWINBOOT: boot refused"]


def sha(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def mtype(image: pathlib.Path, member: str) -> bytes:
    """Raw bytes: kernel.macho and the ADT are not UTF-8."""
    if not image.is_file():
        return b""
    proc = subprocess.run(["mtype", "-i", str(image), member],
                          capture_output=True, timeout=60)
    return proc.stdout if proc.returncode == 0 else b""


def mcopy_from(image: pathlib.Path, member: str, target: pathlib.Path) -> bool:
    return subprocess.run(["mcopy", "-i", str(image), "-o", member, str(target)],
                          capture_output=True, timeout=60).returncode == 0


def read_json(path: pathlib.Path) -> dict:
    try:
        return json.loads(path.read_text())
    except (OSError, ValueError):
        return {}


def main() -> int:
    required = {
        "qemu_runner": RUNNER.is_file(),
        "production_esp": ESP.is_file(),
        "autoboot_esp": ESP_AUTO.is_file(),
        "autoboot_manifest": MANIFEST.is_file(),
        "base_manifest": BASE_MANIFEST.is_file(),
    }
    missing = [name for name, ok in required.items() if not ok]
    if missing:
        print(json.dumps({
            "status": "SKIP", "checks": [], "failed": [], "skipped": missing,
            "artifacts": {"work": str(WORK), "unixnu": str(UNIXNU)},
            "note": "Artefatos/QEMU ausentes: gate 17 nao executada.",
        }, indent=2, ensure_ascii=False))
        return 0

    checks = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:400]})

    base = read_json(BASE_MANIFEST)
    manifest = read_json(MANIFEST)
    check("production_esp_hash", sha(ESP) == base.get("external_esp_sha256"),
          sha(ESP)[:16])
    check("autoboot_esp_hash", sha(ESP_AUTO) == manifest.get("autoboot_esp_sha256"),
          sha(ESP_AUTO)[:16])

    src_cfg = mtype(ESP, "::/EFI/UniXNU/unixnu.toml").decode("utf-8", "replace")
    auto_cfg = mtype(ESP_AUTO, "::/EFI/UniXNU/unixnu.toml").decode("utf-8", "replace")
    check("source_config_waits_for_key", "timeout = -1" in src_cfg,
          "producao: timeout = -1 (sem driver de teclado)")
    check("autoboot_config", "timeout = 10" in auto_cfg and
          'default = "ios"' in auto_cfg and "payload externo" in auto_cfg,
          "copia de teste: timeout = 10, default ios")
    check("autoboot_only_config_changed",
          manifest.get("source_esp_sha256") == base.get("external_esp_sha256")
          and manifest.get("only_change", "").startswith("unixnu.toml"),
          manifest.get("only_change", ""))

    kernel_adt_ok = all(
        hashlib.sha256(mtype(ESP_AUTO, member)).hexdigest() == manifest.get(key)
        for member, key in (
            ("::/EFI/UniXNU/Payloads/kernel.macho", "kernel_sha256"),
            ("::/EFI/UniXNU/Payloads/kernel.macho.adt", "adt_sha256"),
        ))
    check("external_kernel_adt_hashes", kernel_adt_ok,
          f"kernel={manifest.get('kernel_sha256', '')[:16]}")

    with tempfile.TemporaryDirectory(prefix="hawaii-qemu-extesp-") as tmp:
        root = pathlib.Path(tmp)
        internal = root / "esp"
        (internal / "EFI/BOOT").mkdir(parents=True)
        copied = mcopy_from(ESP, "::/EFI/BOOT/BOOTAA64.EFI",
                            internal / "EFI/BOOT/BOOTAA64.EFI")
        check("internal_esp_only_loader", copied and
              not (internal / "EFI/UniXNU/unixnu.toml").exists()
              and not (internal / "EFI/UniXNU/Payloads").exists(),
              "so BOOTAA64.EFI; config/kernel/ADT ficam no disco externo")

        log = root / "qemu.log"
        png = root / "handoff.png"
        cmd = [sys.executable, str(RUNNER), str(internal),
               "--log", str(log), "--screenshot", str(png),
               "--disk", str(ESP_AUTO),
               "--menu-marker", "DARWINBOOT: hand-off to the kernel",
               "--timeout", "90", "--finish-on-expect"]
        if FIRMWARE:
            cmd += ["--firmware", FIRMWARE]
        for _label, pattern in EXPECTS:
            cmd += ["--expect", pattern]
        for pattern in REJECTS:
            cmd += ["--reject", pattern]
        try:
            proc = subprocess.run(cmd, capture_output=True, text=True, timeout=150)
            runner_out = (proc.stdout + proc.stderr).strip()
        except subprocess.TimeoutExpired as exc:
            proc = None
            runner_out = str(exc)[:400]
        check("qemu_runner_returncode", proc is not None and proc.returncode == 0,
              runner_out[-600:])

        clean = log.with_suffix(".clean.log")
        text = clean.read_text(errors="replace") if clean.is_file() else ""
        for label, pattern in EXPECTS:
            check("marker_" + label, re.search(pattern, text) is not None, pattern)
        for pattern in REJECTS:
            check("no_boot_refused", re.search(pattern, text) is None, pattern)
        check("screenshot_present", png.is_file(), str(png))

    step12 = read_json(HERE / "results/step12.json")
    check("device_invariant_gate_pass", step12.get("status") == "PASS",
          str(step12.get("status")))

    failed = [c["name"] for c in checks if not c["ok"]]
    out = {
        "status": "PASS" if not failed else "FAIL",
        "checks": checks,
        "failed": failed,
        "artifacts": {
            "work": str(WORK),
            "unixnu": str(UNIXNU),
            "production_esp_sha256": sha(ESP),
            "autoboot_esp_sha256": sha(ESP_AUTO),
            "kernel_sha256": manifest.get("kernel_sha256", ""),
            "adt_sha256": manifest.get("adt_sha256", ""),
        },
        "note": ("QEMU com ESP interno contendo apenas o loader e o payload em "
                 "disco externo: config, DarwinBoot, kernel e ADT vem da ESP "
                 "externa; autoboot usa timeout=10 porque a placa nao tem "
                 "driver de teclado. Nenhum acesso de escrita ao aparelho."),
    }
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
