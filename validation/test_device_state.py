#!/usr/bin/env python3
"""Gate 12: snapshot read-only do estado do aparelho e dos artefatos da nota.

Responde duas perguntas de forma verificavel:

1. O que ha **no dispositivo** agora? Slot ativo, Android pronto, root,
   hash de boot_b (fallback sagrado), hash de boot_a e o ultimo ciclo salvo.
2. O que ja foi feito **da nota Dontpad** e esta consistente no host? ADT com
   intc/wdt, kernel real usado no QEMU e manifesto do payload externo.

Invariantes desta snapshot (2026-11-29): boot_a contem exatamente a imagem do
**ultimo ciclo registrado** e boot_b continua byte-a-byte igual a referencia
antes, durante e depois desse ciclo, com o Android de volta. Nao ha checkpoint
congelado: um ciclo novo e legitimo desde que essas invariantes continuem
valendo. Assim a gate 12 nao expira toda vez que um ciclo e executado.

Nada e gravado no aparelho. Sem aparelho/servidor disponivel retorna SKIP;
com aparelho online, qualquer quebra de invariante e FAIL.
"""

from __future__ import annotations

import hashlib
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def detect_work() -> Path:
    explicit = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None
    for candidate in (explicit, HERE.parent, HERE.parent.parent):
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return explicit or HERE.parent


WORK = detect_work()
MCP = WORK / "tools" / "device_mcp.py"
GATE6_IMAGE = WORK / "xnu-build" / "boot_gate6_avbtool.img"
ADT = WORK / "adt" / "hawaii.adt"
KERNEL = WORK / "kernel.macho"
MANIFEST = WORK / "xnu-build" / "stub_external.json"
RESULTS = HERE / "results" / "step8.json"

EXPECTED_BOOT_B = "9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce"
EXPECTED_ADT = "88789cb89b1d3522df9fae5a8c9afc5860683908e7beb5b5f6a7212337f12f03"
EXPECTED_KERNEL = "ee598f17aaf14c9404d894629c3ec310ca7ec84a257924d0663d8a71acfe9892"


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def mcp_calls(calls: list[tuple[int, str, dict]]) -> dict[int, dict]:
    """Run read-only device_mcp tools over its real stdio JSON-RPC server."""
    # device_mcp v1.1 backgrounds every tool by default. This harness needs the
    # value in the same reply, so opt out explicitly.
    payload = "".join(json.dumps({
        "jsonrpc": "2.0", "id": msg_id, "method": "tools/call",
        "params": {"name": name,
                   "arguments": dict(args, background=False)},
    }) + "\n" for msg_id, name, args in calls)
    proc = subprocess.run([sys.executable, str(MCP)], input=payload,
                          capture_output=True, text=True, timeout=120)
    out = {}
    for line in proc.stdout.splitlines():
        try:
            msg = json.loads(line)
        except ValueError:
            continue
        if "id" not in msg:
            continue
        content = (msg.get("result") or {}).get("content") or []
        raw = content[0].get("text", "") if content else ""
        try:
            out[msg["id"]] = json.loads(raw)
        except (ValueError, TypeError):
            out[msg["id"]] = {"_error": str(raw)[:300]}
    return out


def main() -> int:
    checks = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": detail[:400]})

    missing = [str(p) for p in (MCP, GATE6_IMAGE, ADT, KERNEL, MANIFEST)
               if not p.is_file()]
    if missing:
        print(json.dumps({
            "status": "SKIP", "checks": [], "failed": [], "skipped": missing,
            "artifacts": {"work": str(WORK)},
            "note": "Snapshot indisponivel neste ambiente: gate 12 nao executada.",
        }, indent=2, ensure_ascii=False))
        return 0

    replies = mcp_calls([
        (1, "device_status", {}),
        (2, "verify_fallback", {}),
        (3, "list_cycles", {"limit": 1}),
    ])
    status = replies.get(1) or {}
    fallback = replies.get(2) or {}
    cycles = ((replies.get(3) or {}).get("cycles") or [{}])[0]
    evidence_dir = Path(str(cycles.get("dir") or ""))
    evidence = (json.loads((evidence_dir / "cycle.json").read_text())
                if (evidence_dir / "cycle.json").is_file() else {})

    if not status.get("online"):
        print(json.dumps({
            "status": "SKIP", "checks": [], "failed": ["device_offline"],
            "skipped": ["aparelho offline"],
            "artifacts": {"work": str(WORK), "adb_devices": status.get("adb_devices", "")},
            "note": "Sem aparelho online; snapshot de hardware nao executada.",
        }, indent=2, ensure_ascii=False))
        return 0

    hashes = status.get("hashes") or {}
    check("device_online", status.get("online") is True, "ADB respondeu")
    check("device_rooted", status.get("rooted") is True, "root via mali_kroot")
    check("slot_b", status.get("slot") == "_b", str(status.get("slot")))
    check("android_ready", status.get("boot_completed") == "1",
          str(status.get("boot_completed")))
    check("fallback_ok", status.get("fallback_ok") is True,
          "verify_fallback=%s" % fallback.get("fallback_ok"))
    check("fallback_boot_b_hash", hashes.get("boot_b") == EXPECTED_BOOT_B,
          "%s vs %s" % (hashes.get("boot_b", "")[:16], EXPECTED_BOOT_B[:16]))

    # boot_a is allowed to hold any deliberately tested image; the invariant is
    # that it matches the last recorded cycle, and that this cycle never
    # touched boot_b and came back to Android. No frozen hash/checkpoint.
    check("latest_cycle_matches_boot_a",
          cycles.get("image_sha256") == hashes.get("boot_a"),
          "device=%s cycle=%s" % (hashes.get("boot_a", "")[:16],
                                  str(cycles.get("image_sha256", ""))[:16]))
    check("fallback_untouched_across_cycle",
          evidence.get("fallback_sha256_before") == EXPECTED_BOOT_B
          and evidence.get("fallback_sha256_after_write") == EXPECTED_BOOT_B
          and evidence.get("fallback_sha256_final") == EXPECTED_BOOT_B
          and evidence.get("android_back") is True
          and evidence.get("boot_a_sha256_after_write") == hashes.get("boot_a"),
          "before=%s final=%s android_back=%s cycle=%s" % (
              str(evidence.get("fallback_sha256_before", ""))[:12],
              str(evidence.get("fallback_sha256_final", ""))[:12],
              evidence.get("android_back"), cycles.get("boot_id")))

    check("dontpad_adt_hash", sha(ADT) == EXPECTED_ADT,
          sha(ADT)[:16])
    check("dontpad_qemu_kernel_hash", sha(KERNEL) == EXPECTED_KERNEL,
          sha(KERNEL)[:16])
    try:
        manifest = json.loads(MANIFEST.read_text())
        check("dontpad_external_manifest",
              manifest.get("boot_signed_sha256") ==
              sha(WORK / "xnu-build/boot_stub_external_avb.img")
              and manifest.get("external_esp_sha256") ==
              sha(WORK / "xnu-build/unixnu-external-esp.img")
              and manifest.get("adt_sha256") == EXPECTED_ADT
              and manifest.get("kernel_sha256") == EXPECTED_KERNEL,
              "boot/esp/kernel/adt conferem com o host")
    except (ValueError, OSError) as exc:
        check("dontpad_external_manifest", False, repr(exc))

    if RESULTS.is_file():
        try:
            step8 = json.loads(RESULTS.read_text())
            check("gate8_blocker_recorded", step8.get("status") == "FAIL",
                  "sem markers UNIXNU:/DARWINBOOT: no aparelho")
        except (ValueError, OSError) as exc:
            check("gate8_blocker_recorded", False, repr(exc))
    else:
        check("gate8_blocker_recorded", False, "results/step8.json ausente")

    failed = [c["name"] for c in checks if not c["ok"]]
    print(json.dumps({
        "status": "PASS" if not failed else "FAIL",
        "checks": checks,
        "failed": failed,
        "artifacts": {
            "work": str(WORK),
            "slot": status.get("slot"),
            "boot_a": hashes.get("boot_a"),
            "boot_b": hashes.get("boot_b"),
            "last_cycle": cycles.get("boot_id"),
            "last_cycle_finished_at": cycles.get("finished_at"),
        },
        "note": ("Snapshot read-only: estado real do aparelho + invariantes da "
                 "nota Dontpad. Nenhuma escrita, flash ou RUN-CYCLE neste teste."),
    }, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
