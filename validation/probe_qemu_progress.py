#!/usr/bin/env python3
"""Biseccao de progresso do kernel XNU em QEMU, via sondas de reset PSCI.

Cada configuracao patcha uma COPIA do kernel e roda o qemu-run.py upstream.
O runner usa `-no-reboot`: se a sonda dispara `smc SYSTEM_RESET`, o QEMU
termina antes do timeout. O tempo decorrido (e a presenca do marker de handoff)
diz qual estagio o kernel alcancou:

  stage3     -> passou do MMU
  arm_init   -> entrou em _arm_init e chegou ao 1o _printf
  bsd_init   -> entrou em _bsd_init e chegou ao 1o _printf

Uso:
  python3 probe_qemu_progress.py [WORK_DIR]
  python3 probe_qemu_progress.py --only stage3 [WORK_DIR]

Saida JSON. Nada e gravado no aparelho.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent


def detect_work() -> Path:
    for candidate in (HERE.parent, HERE.parent.parent):
        if (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return HERE.parent


WORK = detect_work()
UNIXNU = Path(os.environ.get(
    "UNIXNU_ROOT", str(WORK.parents[2] / "UniXNU"))).resolve()
RUNNER = UNIXNU / "package/Scripts/qemu-run.py"
RUNNER_SEMI = HERE / "qemu/qemu-run-semihosting.py"
PROBE = HERE / "qemu/patch-xnu-entry-probe.py"
KERNEL = Path(os.environ.get(
    "UNIXNU_KERNEL",
    str(UNIXNU / "out/hawaii/ipados-17.7.11-21H461/hawaii/kernel/kernel.macho")))
ADT = Path(os.environ.get("HAWAII_ADT", str(WORK / "adt/hawaii.adt")))
BASE_ESP = WORK / "qemu-esp-hawaii"

# The hawaii ADT has one running CPU; the kernel default is cpus=4 and its
# topology parser would wait forever. Emulation-only boot args.
BOOT_ARGS = os.environ.get("UNIXNU_BOOT_ARGS", "-v serial=3 cpus=1")

TOML = """version = 1

[boot]
timeout = 10
default = "ios"

[ui]
title = "UniXNU hawaii (progress probe)"

[kits]
autoload = false

[[driver]]
path = "Payloads/DarwinBoot.efi"

[[entry]]
id = "ios"
title = "iOS hawaii"
type = "xnu"
path = "Payloads/kernel.macho"
args = "{boot_args}"
""".format(boot_args=BOOT_ARGS)

STAGES = {
    "stage3": [],
    "common_ret": ["--site-va", "0xfffffff007416388"],
    "arm_tramp": ["--site-va", "0xfffffff0074163a0"],
    "arm_init": ["--site-va", "0xfffffff0079dcdf0"],
    "arm_tbi": ["--reset-after", "_arm_set_kernel_tbi", "--in", "_arm_init"],
    "arm_pe_kc": ["--reset-after", "_PE_set_kc_header", "--in", "_arm_init"],
    "arm_machine": ["--reset-after", "_machine_startup", "--in", "_arm_init"],
    "bsd_init": ["--reset-after", "_printf", "--in", "_bsd_init"],
}


def sha256(path: Path) -> str:
    import hashlib
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def run_stage(name: str, args: list[str], esp_template: Path,
              timeout: int, root: Path, delay: int = 2,
              semihosting: bool = False, cpus: int = 2) -> dict:
    kernel = root / f"kernel-{name}.macho"
    shutil.copyfile(KERNEL, kernel)
    cmd = [sys.executable, str(PROBE), str(kernel), "--reset-delay", str(delay),
           *(["--semihosting"] if semihosting else []), *args]
    patched = subprocess.run(cmd, capture_output=True, text=True, timeout=120)
    patch_text = (patched.stdout + patched.stderr).strip()
    if patched.returncode != 0:
        return {"stage": name, "ok": False, "error": "patch", "detail": patch_text[-500:]}

    esp = root / f"esp-{name}"
    payloads = esp / "EFI/UniXNU/Payloads"
    payloads.mkdir(parents=True)
    (esp / "EFI/BOOT").mkdir()
    shutil.copyfile(BASE_ESP / "EFI/BOOT/BOOTAA64.EFI", esp / "EFI/BOOT/BOOTAA64.EFI")
    shutil.copyfile(BASE_ESP / "EFI/UniXNU/Payloads/DarwinBoot.efi",
                    payloads / "DarwinBoot.efi")
    shutil.copyfile(ADT, payloads / "kernel.macho.adt")
    (esp / "EFI/UniXNU/unixnu.toml").write_text(TOML)
    shutil.copyfile(kernel, payloads / "kernel.macho")

    log = root / f"qemu-{name}.log"
    started = time.monotonic()
    runner_cmd = [
        sys.executable, str(RUNNER_SEMI if semihosting else RUNNER), str(esp),
        "--log", str(log),
        "--timeout", str(timeout),
        "--menu-marker", r"DARWINBOOT: hand-off to the kernel",
        "--expect", r"DARWINBOOT: hand-off to the kernel",
        "--cpus", str(cpus),
    ]
    try:
        run = subprocess.run(runner_cmd, capture_output=True, text=True,
                             timeout=timeout + 60)
        elapsed = round(time.monotonic() - started, 1)
        runner_text = (run.stdout + run.stderr).strip()
        rc = run.returncode
    except subprocess.TimeoutExpired:
        elapsed = round(time.monotonic() - started, 1)
        runner_text = "runner timeout (outer)"
        rc = None

    clean = log.with_suffix(".clean.log")
    clean_text = clean.read_text(errors="replace") if clean.is_file() else ""
    handoff = "DARWINBOOT: hand-off to the kernel" in clean_text
    menus = clean_text.count("UNIXNU: menu: shown")
    # -no-reboot: PSCI SYSTEM_RESET encerra o QEMU antes do timeout.
    early_exit = rc is not None and elapsed < timeout - 2
    # QEMU 10.2 recusa SYS_EXIT do kernel, mas imprime o dump de registradores
    # com o PC da nossa cave: isso prova que o cave foi executado.
    cave = re.search(r"cave (0x[0-9a-f]+)", patch_text)
    cave_va = cave.group(1) if cave else ""
    # Only our probe cave issues HLT #0xf000; QEMU prints the SWI dump when
    # it executes. The PC in that dump is the *physical* address of the cave.
    semi_hit = "Unsupported SemiHosting SWI 0x20026" in runner_text
    reached = handoff and (early_exit or semi_hit)

    return {
        "stage": name,
        "ok": reached,
        "reached": reached,
        "elapsed_s": elapsed,
        "timeout_s": timeout,
        "early_exit": early_exit,
        "semi_hit": semi_hit,
        "cave_va": cave_va,
        "handoff": handoff,
        "menu_count": menus,
        "runner_returncode": rc,
        "patch": patch_text[-300:],
        "runner_output": runner_text[-4000:],
        "clean_log": str(clean),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("work", nargs="?", type=Path, default=WORK)
    ap.add_argument("--only", choices=list(STAGES), help="run only one stage")
    ap.add_argument("--timeout", type=int, default=30)
    ap.add_argument("--delay", type=int, default=2,
                    help="seconds the probe waits before SYSTEM_RESET (0 = immediate)")
    ap.add_argument("--semihosting", action="store_true",
                    help="use semihosting SYS_EXIT instead of PSCI SMC")
    ap.add_argument("--site-va", help="probe an absolute VA instead of the stage3 site")
    ap.add_argument("--cpus", type=int, default=2,
                    help="QEMU virtual CPUs (default 2; the hawaii ADT lists 8)")
    opts = ap.parse_args()
    if opts.site_va:
        STAGES["stage3"] = ["--site-va", opts.site_va]

    missing = [str(p) for p in (RUNNER, RUNNER_SEMI, PROBE, KERNEL, ADT)
               if not p.is_file()]
    if not BASE_ESP.is_dir():
        missing.append(str(BASE_ESP))
    if missing:
        print(json.dumps({"status": "SKIP", "missing": missing}, indent=2))
        return 0

    names = [opts.only] if opts.only else list(STAGES)
    results = []
    keep = os.environ.get("PROBE_KEEP_DIR")
    if keep:
        root = Path(keep)
        root.mkdir(parents=True, exist_ok=True)
        results.append(run_stage(names[0], STAGES[names[0]], BASE_ESP,
                                 opts.timeout, root, opts.delay,
                                 opts.semihosting, opts.cpus))
    else:
        with tempfile.TemporaryDirectory(prefix="hawaii-progress-") as tmp:
            root = Path(tmp)
            for name in names:
                print(f"[progress] running {name} ...", file=sys.stderr, flush=True)
                results.append(run_stage(name, STAGES[name], BASE_ESP,
                                         opts.timeout, root, opts.delay,
                                         opts.semihosting, opts.cpus))

    first_failure = next((r["stage"] for r in results if not r["ok"]), None)
    out = {
        "status": "PASS" if first_failure is None else "PARTIAL",
        "first_failure": first_failure,
        "kernel_sha256": sha256(KERNEL),
        "adt_sha256": sha256(ADT),
        "stages": results,
        "note": ("PSCI SYSTEM_RESET encerra o QEMU (-no-reboot) antes do "
                 "timeout quando a sonda dispara. Sem reset, o estagio nao "
                 "foi alcancado. Nada e gravado no aparelho."),
    }
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
