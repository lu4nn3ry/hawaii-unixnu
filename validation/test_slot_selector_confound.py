#!/usr/bin/env python3
"""Gate 18: o seletor de slot e um confundimento nos ciclos de gate 8.

Leitura do historico (sessao antiga, seq 4255/4553/8077/11954/13764):
- `fastboot set_active a` escreve o par A/B com successful_boot=1 no slot A;
  esses boots imprimem `sprd_get_all_imgversion: ab_slot_flag is 0`, leem
  RPMB, imprimem `img_ver[]` e chegam ao AVB/set_root_of_trust.
- O runner `scripts/hawaii-cycle.py` escreve SLOT_A_ONETRY=(0x001F, 0x009E):
  A prio 15 / tries 1 / successful_boot=0. Nesses boots o cboot imprime
  `cert_key` e **nao chama** `sprd_get_all_imgversion()`; o boot termina antes
  do AVB, do shim e de qualquer marker UNIXNU:/DARWINBOOT:.

Ou seja: nenhum dos ciclos one-try testou o shim depois da verificacao RPMB.
Trocar kernel, FD, footer, geometria, modo de reboot ou sechdr nao podia
mover esse estagio. Este gate prova o confundimento apenas com evidencia
historica (logs locais + artefatos), sem gravar nada no aparelho e sem
autorizar um novo ciclo.

Na o executar um one-try A esperando avanco: a proxima validacao controlada
precisa de successful_boot=1 em A (caminho set_active), com recuperacao
imediata para B e boot_b verificado antes e depois.
"""
from __future__ import annotations

import hashlib
import json
import os
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
WORK = HERE.parent.parent
BOOT_B_SHA = "9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce"
SLOT_A_OFF = 0x80C
SLOT_B_OFF = 0x80E
RUNNER_START = "20261129-011445"  # primeiro ciclo com o runner one-try
OLD_GOOD_GEN = 1786  # ultimo boot A com ab_slot_flag is 0 (caminho set_active)
# One documented set_active control cycle (20261129-134800) later confirmed the
# same path; it is not a one-try runner cycle and is checked separately.
# 1806 is the controlled `set_active a` boot of the SHIM-ADR-FIX image: A has
# successful_boot=1, reaches AVB/root_of_trust/enter mode normal and, unlike
# 1804/1805, does NOT abort at the old unresolved-ADR address.
CONTROLLED_A_GENS = {1804, 1805, 1806}
CONTROLLED_BOOT_ID = "20261129-134800"


def detect_work() -> pathlib.Path:
    explicit = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None
    # The parent work directory also has adt/hawaii.adt, but the runner and
    # AGENTS.md with the slot-selection rule live in the restart worktree.
    for candidate in (explicit, HERE.parent, HERE.parent.parent):
        if candidate and (candidate / "validation/validate.py").is_file():
            return candidate
    for candidate in (explicit, HERE.parent, HERE.parent.parent):
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return explicit or WORK


def detect_artifacts(work: pathlib.Path) -> pathlib.Path:
    candidates = [pathlib.Path(os.environ.get("UNIXNU_ARTIFACTS") or "")] + [
        work.parents[3] / "artifacts",
        work.parents[2] / "artifacts",
        work.parent / "artifacts",
        work / "artifacts",
    ]
    for candidate in candidates:
        if candidate and (candidate / "cycles").is_dir():
            return candidate
    return candidates[1]


def read_json(path: pathlib.Path) -> dict:
    try:
        return json.loads(path.read_text())
    except (OSError, ValueError):
        return {}


def sha(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def sessions(raw: bytes) -> list[dict]:
    """One record per 256 KiB circular slot of uboot_log.bin."""
    size = 0x40000
    out = []
    for idx in range(len(raw) // size):
        text = raw[idx * size:(idx + 1) * size].decode("utf-8", "replace")
        gens = re.findall(r"bootup init log success on (\d+) times", text)
        out.append({
            "slot": idx,
            "generation": int(gens[-1]) if gens else -1,
            "a": "ANDROID: Booting slot_a" in text,
            "b": "ANDROID: Booting slot_b" in text,
            "cert_key": "cert_key" in text,
            "flag": (re.search(r"sprd_get_all_imgversion: ab_slot_flag is (\S+)", text) or [None, ""])[1],
            "imgver": "vboot_ver_info->img_ver[" in text,
            "avb": "avb slot verify OK!" in text,
            "root_of_trust": "set_root_of_trust succeeded." in text,
            "marker": "UNIXNU:" in text or "DARWINBOOT:" in text,
        })
    return out


def main() -> int:
    work = detect_work()
    artifacts = detect_artifacts(work)
    cycles_dir = artifacts / "cycles"
    cycles = []
    for path in sorted(cycles_dir.glob("*/cycle.json")):
        data = read_json(path)
        if data.get("boot_id"):
            cycles.append(data)

    checks = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:400]})

    # 1. The runner really writes successful_boot=0 on A.
    runner = work / "scripts/hawaii-cycle.py"
    runner_text = runner.read_text(errors="replace") if runner.is_file() else ""
    m = re.search(r"SLOT_A_ONETRY\s*=\s*\(\s*(0x[0-9A-Fa-f]+)\s*,\s*(0x[0-9A-Fa-f]+)", runner_text)
    a_val = int(m.group(1), 16) if m else -1
    b_val = int(m.group(2), 16) if m else -1
    check("runner_one_try_no_success_bit", bool(m) and not (a_val & 0x80) and bool(b_val & 0x80),
          f"SLOT_A_ONETRY=({a_val:#06x}, {b_val:#06x})")

    # 2. The persisted misc of a real cycle has the same fields.
    misc = sorted(cycles_dir.glob("*/misc.one-try-a.bin"))
    misc_ok = False
    misc_detail = "nenhum misc.one-try-a.bin salvo"
    if misc:
        data = (misc[-1]).read_bytes()
        a_bytes = int.from_bytes(data[SLOT_A_OFF:SLOT_A_OFF + 2], "little")
        b_bytes = int.from_bytes(data[SLOT_B_OFF:SLOT_B_OFF + 2], "little")
        misc_ok = (a_bytes, b_bytes) == (a_val, b_val)
        misc_detail = f"{misc[-1].parent.name}: A={a_bytes:#06x} B={b_bytes:#06x}"
    check("misc_artifact_matches_runner", misc_ok, misc_detail)

    # 3. Evidence from all saved circular logs.  A new cycle overwrites the
    # "last log" but does not erase older generations inside earlier logs.
    logs = sorted(cycles_dir.glob("*/uboot_log.bin"))
    sess = []
    for path in logs:
        sess.extend(sessions(path.read_bytes()))
    newest = logs[-1] if logs else None
    old_good = [s for s in sess if s["a"] and s["generation"] == OLD_GOOD_GEN
                and s["flag"] == "0" and s["imgver"] and s["avb"]]
    check("old_a_reached_rpmb_and_avb", bool(old_good),
          f"{len(old_good)} sessao A gen {OLD_GOOD_GEN} com ab_slot_flag is 0 + AVB")

    # 4. Every later one-try A boot stops after cert_key, before
    # spd_get_all_imgversion().  The single documented set_active control is
    # handled below, not counted here.
    recent_a = [s for s in sess if s["a"] and s["generation"] > OLD_GOOD_GEN
                and s["generation"] not in CONTROLLED_A_GENS and s["cert_key"]]
    recent_a_skipped = [s for s in recent_a if not s["flag"] and not s["imgver"]]
    check("recent_a_skips_rpmb_version", len(recent_a_skipped) >= 3 and
          len(recent_a_skipped) == len(recent_a),
          f"{len(recent_a_skipped)}/{len(recent_a)} boots A sem ab_slot_flag/img_ver")

    # 4b. The documented control boot took the successful_boot=1 path and
    # stopped at the BootShim, not at the RPMB selector.
    control = [s for s in sess if s["a"] and s["generation"] in CONTROLLED_A_GENS
               and s["flag"] == "0"]
    check("controlled_set_active_reaches_avb", bool(control)
          and all(s["imgver"] and s["avb"] and s["root_of_trust"]
                  for s in control)
          and not any(s["marker"] for s in control),
          f"{len(control)} sessoes A gen {sorted(CONTROLLED_A_GENS)} com "
          "AVB/root_of_trust, sem marker UNIXNU:/DARWINBOOT:")

    # 5. B keeps successful_boot=1 and takes the RPMB path in the same log.
    b_good = [s for s in sess if s["b"] and s["flag"] == "1" and s["imgver"]]
    check("current_b_has_success_bit_path", bool(b_good),
          f"{len(b_good)} sessao B com ab_slot_flag is 1 + img_ver[]")

    # 6. Not one runner cycle reached the shim on slot A, for any image.
    runner_cycles = [c for c in cycles
                     if str(c.get("boot_id") or "") >= RUNNER_START
                     and str(c.get("boot_id") or "") != CONTROLLED_BOOT_ID]
    reached = []
    manifest = sorted(cycles_dir.glob("*/uboot_log.bin"))
    for cycle in runner_cycles:
        boot_id = str(cycle.get("boot_id") or "")
        path = next((p for p in manifest if p.parent.name.startswith(boot_id)), None)
        if not path:
            continue
        for s in sessions(path.read_bytes()):
            if s["a"] and s["generation"] > OLD_GOOD_GEN and (s["flag"] or s["imgver"] or s["marker"]):
                reached.append(boot_id)
    check("no_runner_cycle_reached_shim", bool(runner_cycles) and not reached,
          f"{len(runner_cycles)} ciclos runner, {len(reached)} com A depois do RPMB: {sorted(set(reached))}")

    # 7. The stop is content-independent.
    images = {c.get("image_sha256") for c in runner_cycles if c.get("image_sha256")}
    check("failure_independent_of_image", len(images) >= 4,
          f"{len(images)} imagens diferentes, todas sem marker no A")

    # 8. Documentation and gate state: no false claim that gate 8 closed.
    doc = work / "AGENTS.md"
    doc_text = doc.read_text(errors="replace") if doc.is_file() else ""
    check("selector_rule_documented",
          all(w in doc_text for w in ("set_active a", "one-try", "ab_slot_flag is 0")),
          str(doc))
    step8 = read_json(HERE / "results/step8.json")
    check("gate8_not_claimed_closed", step8.get("status") != "PASS",
          f"step8={step8.get('status')}")
    step12 = read_json(HERE / "results/step12.json")
    check("fallback_still_verified", step12.get("status") == "PASS"
          and (artifacts / "cycles").is_dir(),
          f"step12={step12.get('status')} boot_b={BOOT_B_SHA[:12]}")

    note_doc = HERE / "SLOT-SELECTOR-CONFOUND.md"
    note = note_doc.read_text(errors="replace") if note_doc.is_file() else ""
    check("next_step_requires_success_bit",
          all(w in note for w in ("successful_boot=1", "set_active", "boot_b")),
          str(note_doc))

    failed = [c["name"] for c in checks if not c["ok"]]
    out = {
        "step": 18,
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "artifacts": {
            "work": str(work),
            "artifacts": str(artifacts),
            "runner_cycles": len(runner_cycles),
            "images_tested": len(images),
            "recent_a_stops": len(recent_a_skipped),
            "log": str(newest) if newest else "",
        },
        "note": ("O one-try do runner escreve A com successful_boot=0; nesses boots o "
                 "cboot nao chama sprd_get_all_imgversion() e termina em cert_key, "
                 "antes do AVB e do shim. O caminho set_active (successful_boot=1) "
                 "chegou a ab_slot_flag is 0 + AVB. Nenhum ciclo runner provou o "
                 "shim. Nao repetir one-try esperando avanco; validacao controlada "
                 "so com successful_boot=1 em A e recuperacao imediata para B. "
                 "Nenhum acesso de escrita ao aparelho."),
    }
    path = HERE / "results/step18.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(out, indent=2, ensure_ascii=False) + "\n")
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
