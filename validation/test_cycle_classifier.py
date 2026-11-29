#!/usr/bin/env python3
"""Regressao do classificador do `uboot_log` circular (sem tocar no aparelho).

O log e um anel de 16 slots de 256 KiB; a posicao NO slot nao e cronologica.
O classificador deve escolher a geracao mais nova do boot que tentou slot A,
mesmo que um slot mais antigo tenha mais marcadores "avancados" (AVB OK).

Saida JSON com o formato usado pelas outras gates.
"""
from __future__ import annotations

import importlib.util
import json
import os
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
SCRIPT = ROOT / "scripts" / "hawaii-cycle.py"
# Local evidence stays outside the repository. Point this at a captured log
# when validating a real cycle; the synthetic ring below runs without it.
CYCLE = pathlib.Path(os.environ.get(
    "HAWAII_CYCLE_LOG",
    "/home/luan/unixnu/artifacts/cycles/20261129-020842-AVBTOOL-FOOTER/uboot_log.bin"))
SLOT = 0x40000


def load_module():
    spec = importlib.util.spec_from_file_location("hawaii_cycle", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def slot(*texts: str, generation: int, stamp: str, a: bool = True) -> bytes:
    text = "\n".join([
        "ANDROID: Booting slot_a" if a else "ANDROID: Booting slot_b",
        f"time is {stamp}",
        f"bootup init log success on {generation} times",
        *texts,
    ])
    return text.encode("ascii").ljust(SLOT, b"\0")


def main() -> int:
    checks = []
    if not SCRIPT.is_file():
        print(json.dumps({"status": "FAIL", "failed": ["script_present"],
                          "checks": [{"name": "script_present", "ok": False,
                                      "detail": str(SCRIPT)}]}, indent=2))
        return 1

    hc = load_module()

    # 1) Synthetic ring: the older slot has AVB OK and must NOT outrank the
    #    newer A boot that only reached cert_key.
    ring = slot("avb slot verify OK!", "set_root_of_trust succeeded.",
                generation=1796, stamp="2026.11.29_10:00:00") + \
           slot("sprd_get_vboot_key(): cert_key", "cert_key",
                "Error!handle_scsi_completion(): SCSI Command error, sense data=0x6",
                generation=1797, stamp="2026.11.29_10:09:46")
    lines, index, generation, a = hc.session_lines(ring)
    checks.append({"name": "newest_generation_wins",
                   "ok": index == 1 and generation == 1797 and a,
                   "detail": f"index={index} generation={generation} a={a}"})
    result = hc.classify(lines, fallback_seen=True)
    checks.append({"name": "synthetic_stage_rpmb_read",
                   "ok": result["stage"] == "rpmb_read",
                   "detail": result["stage"]})
    checks.append({"name": "synthetic_no_avb_marker",
                   "ok": "avb_ok" not in result["markers"],
                   "detail": ",".join(result["markers"])})

    # 2) The real captured cycle. Older slots in the same ring show AVB OK;
    #    the selected session must be generation 1797 and stop at cert_key.
    if CYCLE.is_file():
        data = CYCLE.read_bytes()
        lines, index, generation, a = hc.session_lines(data)
        checks.append({"name": "cycle_session_gen_1797",
                       "ok": index == 8 and generation == 1797 and a,
                       "detail": f"index={index} generation={generation} a={a}"})
        result = hc.classify(lines, fallback_seen=True)
        checks.append({"name": "cycle_stage_rpmb_read",
                       "ok": result["stage"] == "rpmb_read",
                       "detail": result["stage"]})
        markers = set(result["markers"])
        checks.append({"name": "cycle_cert_key_seen",
                       "ok": "cert_key" in markers,
                       "detail": ",".join(sorted(markers))})
        checks.append({"name": "cycle_no_imgversion",
                       "ok": "imgversion" not in markers and "img_ver" not in markers,
                       "detail": ",".join(sorted(markers))})
        checks.append({"name": "cycle_no_avb_ok",
                       "ok": "avb_ok" not in markers and "root_of_trust" not in markers,
                       "detail": ",".join(sorted(markers))})
        checks.append({"name": "old_slots_do_have_avb_ok",
                       "ok": any(b"avb slot verify OK!" in data[i:i + SLOT]
                                 for i in range(0, len(data), SLOT)
                                 if i // SLOT != index),
                       "detail": "circular log contains AVB OK from older boots"})
    else:
        checks.append({"name": "cycle_log_present", "ok": False,
                       "detail": str(CYCLE)})

    failed = [c["name"] for c in checks if not c["ok"]]
    out = {
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "note": ("Nao e evidencia de boot: valida apenas a selecao da sessao "
                 "correta no log circular e o diagnostico ate cert_key. "
                 "Nenhum acesso ao aparelho."),
    }
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
