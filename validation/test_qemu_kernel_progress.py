#!/usr/bin/env python3
"""Gate 13: provar em QEMU que o kernel alcanca arm_init e bsd_init.

Cada marco e uma cave de semihosting numa COPIA do kernel: o QEMU imprime
`Unsupported SemiHosting SWI 0x20026` com o PC fisico da cave quando a
instrucao no VA escolhido executa. Nao e inferencia por cor de tela nem por
marker de bootloader. Nada e gravado no aparelho.

O ADT hawaii lista oito CPUs, mas so `cpu0` tem state=running. Sem o boot arg
`cpus=1`, `_ml_parse_cpu_topology()` espera quatro CPUs running (default do
kernel) e nunca retorna. `kt_fixed_zones=120` evita o assert de zonas fixas em
`kalloc.c`. O provider de crypto compilado dentro do kernel nao tem o Mach-O
do kext Apple para o POST de integridade, entao `fips_mode=320` (NOINTEG |
NOPANIC) e exigido pelo proprio `corecrypto_kext_start`. O patch do kernel
aceita somente esse valor. Os tres args tambem sao enviados no config de
producao (board.toml e unixnu.toml), porque a ADT e o kernel sao os mesmos.

O QEMU `virt` nao tem o watchdog da hawaii no GIC 0x10000000; o ADT usado na
emulacao e derivado do ADT de producao removendo apenas o no `wdt`. O
artefato de producao e o payload do aparelho nao sao alterados.

`-cpu cortex-a76` e obrigatorio: o kernel executa `msr PAN, #1` em
`_arm_init`, e o cortex-a72 (ARMv8.0) nao implementa PAN.
"""
from __future__ import annotations

import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
PROBE = HERE / "probe_qemu_progress.py"
MAKE_ADT = HERE / "qemu/make-qemu-adt.py"
sys.path.insert(0, str(HERE))
import probe_qemu_progress as P  # noqa: E402  (artefact discovery)

KERNEL = P.KERNEL
ADT = P.ADT
KERNEL_SHA = "ee598f17aaf14c9404d894629c3ec310ca7ec84a257924d0663d8a71acfe9892"
ADT_SHA = "88789cb89b1d3522df9fae5a8c9afc5860683908e7beb5b5f6a7212337f12f03"
QEMU_ADT_SHA = "276e1aa8afa08b0b996976d04022cdab7c00d86984dfce65ac48fc717c4f6e56"
BOOT_ARGS = "-v serial=3 cpus=1 kt_fixed_zones=120 fips_mode=320"


def sha256(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def symbol_va(name: str) -> int | None:
    out = subprocess.run(["llvm-nm", "-n", str(KERNEL)], capture_output=True,
                         text=True, check=True).stdout
    for line in out.splitlines():
        parts = line.split()
        if len(parts) >= 3 and parts[-1] == name:
            return int(parts[0], 16)
    return None


def first_printf_va() -> int | None:
    out = subprocess.run(["llvm-objdump", "--arch=arm64", "--disassemble",
                          "--disassemble-symbols=_bsd_init", str(KERNEL)],
                         capture_output=True, text=True, check=True).stdout
    for line in out.splitlines():
        if re.search(r"\bbl\s+0x[0-9a-f]+ <_printf>", line):
            return int(line.split(":", 1)[0], 16)
    return None


def milestones() -> list[tuple[str, int | None, str]]:
    return [
        ("arm_init_entry", symbol_va("_arm_init"), "entrou em _arm_init"),
        ("machine_startup", symbol_va("_machine_startup"),
         "chegou a _machine_startup em _arm_init"),
        ("bsd_init_entry", symbol_va("_bsd_init"), "entrou em _bsd_init"),
        ("bsd_init_printf", first_printf_va(),
         "chegou ao primeiro _printf de _bsd_init"),
    ]


def main() -> int:
    checks = []
    for name, path in (("probe_present", PROBE), ("adt_script_present", MAKE_ADT)):
        checks.append({"name": name, "ok": path.is_file(), "detail": str(path)})

    kernel_ok = sha256(KERNEL) == KERNEL_SHA
    adt_ok = sha256(ADT) == ADT_SHA
    checks.append({"name": "kernel_sha256", "ok": kernel_ok,
                   "detail": sha256(KERNEL)})
    checks.append({"name": "adt_sha256", "ok": adt_ok, "detail": sha256(ADT)})

    results = {}
    if all(c["ok"] for c in checks):
        marks = milestones()
        for label, va, _meaning in marks:
            checks.append({"name": f"symbol_{label}", "ok": va is not None,
                           "detail": hex(va) if va else "simbolo ausente"})
        with tempfile.TemporaryDirectory(prefix="gate13-") as tmp:
            qemu_adt = pathlib.Path(tmp) / "hawaii-qemu.adt"
            gen = subprocess.run([sys.executable, str(MAKE_ADT), str(ADT),
                                  str(qemu_adt)], capture_output=True, text=True)
            qemu_ok = gen.returncode == 0 and sha256(qemu_adt) == QEMU_ADT_SHA
            checks.append({"name": "qemu_adt_generated", "ok": qemu_ok,
                           "detail": sha256(qemu_adt)})
            if qemu_ok:
                env = dict(os.environ, HAWAII_ADT=str(qemu_adt),
                           UNIXNU_KERNEL=str(KERNEL),
                           UNIXNU_QEMU_CPU="cortex-a76",
                           UNIXNU_BOOT_ARGS=BOOT_ARGS)
                for label, va, meaning in marks:
                    if va is None:
                        results[label] = {"ok": False, "semi_hit": False}
                        continue
                    cmd = [sys.executable, str(PROBE), "--only", "stage3",
                           "--site-va", hex(va), "--semihosting",
                           "--timeout", "35"]
                    try:
                        run = subprocess.run(cmd, capture_output=True,
                                             text=True, timeout=150, env=env)
                        data = json.loads(run.stdout)
                    except (subprocess.TimeoutExpired, ValueError):
                        data = {"stages": [{"ok": False, "semi_hit": False,
                                            "runner_output": run.stderr[-400:]}]}
                    stage = data.get("stages", [{}])[0]
                    results[label] = stage
                    checks.append({
                        "name": f"reached_{label}",
                        "ok": bool(stage.get("ok")) and bool(stage.get("semi_hit")),
                        "detail": (f"{hex(va)}: {meaning}; "
                                   f"elapsed={stage.get('elapsed_s')}s"),
                    })
    else:
        for label, _va, _meaning in milestones():
            checks.append({"name": f"reached_{label}", "ok": False,
                           "detail": "artefatos nao conferem; sondas nao rodadas"})

    failed = [c["name"] for c in checks if not c["ok"]]
    out = {
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "milestones": [
            {"label": label, "va": hex(va) if va else None, "meaning": meaning,
             "ok": results.get(label, {}).get("ok"),
             "semi_hit": results.get(label, {}).get("semi_hit")}
            for label, va, meaning in milestones()
        ],
        "note": ("Semihosting HLT #0xf000 prova execucao da cave; PC fisico no "
                 "dump do QEMU. Nenhum acesso ao aparelho, nenhuma gravacao de "
                 "boot_a/boot_b. Os tres boot args (cpus=1, kt_fixed_zones=120, "
                 "fips_mode=320) tambem estao em board.toml e no config do "
                 "payload; a emulacao usa a mesma ADT de producao sem o no wdt."),
    }
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
