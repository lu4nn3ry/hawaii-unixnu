#!/usr/bin/env python3
"""Gate 16: nao repetir o ciclo integrado que sempre para em rpmb_read.

O histórico de ciclos mostra que trocar kernel, FD, footer, geometria, modo de reboot
e ate o sechdr nunca moveu a parada: falta sempre
sprd_get_all_imgversion()/img_ver[]/AVB. A imagem historica boa (HOLD0) tambem
falhou como controle. O gate impede um novo ciclo com
boot_kernel_payload_avb.img e exige o pivô para o stub externo da dica 3.

Nao toca no aparelho e nao grava nada alem do proprio results/step16.json.
"""
from __future__ import annotations

import hashlib
import json
import os
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
WORK = HERE.parent.parent
BOOT_B_SHA = "9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce"
CONTROL_SHA = "02fe09cf4e0f037bd7fe60b463eb6445e6415860af278e84c910c1fdf07f463d"
SECHDR_SHA = "b122a30fbc31e39edaf89d097aa61c7ea2146cf13586d42b337c657785d33987"
DUMP = "ab81445eafc8c405cb81d8286247602696cdf0cf0b75db0e5f51c0902b8e6019"
SECHDR_FILE_OFFSET = 0x11F060
SECHDR_SIZE = 0x4000
PIVOT_BOOT_ID = "20261129-131031"
INTEGRATED = "boot_kernel_payload_avb.img"
STUB = "boot_stub_external_avb.img"
CLOSED = ("20261129-013052", "20261129-060214", "20261129-131031")
# One controlled set_active validation was requested to prove that the
# successful_boot=1 path reaches AVB/BootShim.  It must be documented in
# STUB-PIVOT.md and must not be repeated with the same integrated image.
CONTROLLED_SET_ACTIVE = {"20261129-134800"}


def detect_work() -> pathlib.Path:
    explicit = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None
    for candidate in (explicit, HERE.parent, HERE.parent.parent):
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return explicit or WORK


def detect_artifacts(work: pathlib.Path) -> pathlib.Path:
    candidates = [pathlib.Path(os.environ.get("UNIXNU_ARTIFACTS") or "")] + [
        work.parents[2] / "artifacts",
        work.parent / "artifacts",
        work / "artifacts",
    ]
    for candidate in candidates:
        if candidate and (candidate / "cycles").is_dir():
            return candidate
    return candidates[1]


def sha(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def read_json(path: pathlib.Path) -> dict:
    try:
        return json.loads(path.read_text())
    except (OSError, ValueError):
        return {}


def section(text: str, heading: str) -> str:
    if heading not in text:
        return ""
    return text.split(heading, 1)[1].split("\n## ", 1)[0]


def main() -> int:
    work = detect_work()
    artifacts = detect_artifacts(work)
    build = work / "xnu-build"
    cycles_dir = artifacts / "cycles"
    cycles = []
    for path in sorted(cycles_dir.glob("*/cycle.json")):
        data = read_json(path)
        if data.get("boot_id"):
            cycles.append(data)

    checks = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:400]})

    failed_stages = [c for c in cycles
                     if (c.get("classification") or {}).get("stage") == "rpmb_read"]
    check("cycle_evidence_present", len(cycles) >= 9,
          f"{len(cycles)} ciclos com cycle.json em {cycles_dir}")
    check("rpmb_read_repeated", len(failed_stages) >= 5,
          f"{len(failed_stages)} ciclos pararam em rpmb_read")

    control = [c for c in failed_stages
               if (c.get("image_sha256") or "").startswith(CONTROL_SHA)]
    check("known_good_control_failed", bool(control),
          "boot_hold0_avb.img (imagem historica boa) tambem parou em rpmb_read")

    sechdr_cycle = [c for c in failed_stages if c.get("change") == "GATE15-SECHDR"
                    and (c.get("image_sha256") or "").startswith(SECHDR_SHA)]
    stock = work / "boot_b.full.bin"
    candidate = build / INTEGRATED
    sechdr_preserved = (stock.is_file() and candidate.is_file() and
                        stock.read_bytes()[SECHDR_FILE_OFFSET:
                                           SECHDR_FILE_OFFSET + SECHDR_SIZE] ==
                        candidate.read_bytes()[SECHDR_FILE_OFFSET:
                                               SECHDR_FILE_OFFSET + SECHDR_SIZE])
    check("sechdr_change_was_negative", bool(sechdr_cycle) and sechdr_preserved,
          "sechdr stock preservado e ciclo GATE15-SECHDR ainda em rpmb_read")

    dump_bytes = bytes.fromhex(DUMP)
    in_images = [p.name for p in (stock, candidate)
                 if p.is_file() and p.read_bytes().find(dump_bytes) >= 0]
    check("cert_dump_not_from_image", not in_images,
          "dump do cert_key nao existe em nenhum boot.img: vem do OTP")

    good_log = artifacts / "cycles/20261128-193710-reclassificar sessao atu/uboot_log.strings.txt"
    bad_log = artifacts / "cycles/20261129-131031-GATE15-SECHDR/uboot_log.strings.txt"
    # The serial log wraps the 64 hex digits into two 32-digit lines.
    dump_in = lambda p: (p.is_file() and
                         p.read_bytes().find(DUMP[:32].encode()) >= 0 and
                         p.read_bytes().find(DUMP[32:].encode()) >= 0)
    check("cert_dump_in_good_and_bad_logs", dump_in(good_log) and dump_in(bad_log),
          "mesmo dump em sessao que chegou ao AVB e sessao que parou")

    preserved = all(c.get("android_back") is True and
                    c.get("fallback_sha256_final") == BOOT_B_SHA
                    for c in failed_stages)
    check("fallback_preserved_in_history", bool(failed_stages) and preserved,
          f"boot_b intacto e Android de volta em {len(failed_stages)} ciclos")

    pivot = HERE / "STUB-PIVOT.md"
    text = pivot.read_text(errors="replace") if pivot.is_file() else ""
    check("pivot_doc_present", bool(text), str(pivot))
    decision = section(text, "## 2. Decisão")
    manifest = read_json(build / "stub_external.json")
    stub_sha = manifest.get("boot_signed_sha256", "")
    check("pivot_chooses_external_stub", STUB in decision and stub_sha in decision,
          f"{STUB} {stub_sha[:16]}")
    prereqs = section(text, "## 3. Pré-requisitos")
    check("pivot_requires_qemu_esp_proof",
          all(word in prereqs for word in ("QEMU", "ESP", "STUB-EXTERNAL", "boot_b")),
          "sem flash antes de provar a ESP externa em QEMU")
    check("pivot_closes_old_attempts", all(boot_id in text for boot_id in CLOSED),
          ", ".join(CLOSED))
    later_integrated = [c for c in cycles
                        if str(c.get("boot_id") or "") > PIVOT_BOOT_ID
                        and INTEGRATED in str(c.get("image") or "")]
    uncontrolled = [c.get("boot_id") for c in later_integrated
                    if str(c.get("boot_id")) not in CONTROLLED_SET_ACTIVE
                    or "SETCACTIVE" not in str(c.get("change") or "")
                    or c.get("image_sha256") != SECHDR_SHA]
    check("no_integrated_cycle_after_pivot", not uncontrolled,
          f"ciclos integrados nao controlados depois de {PIVOT_BOOT_ID}: "
          f"{uncontrolled}")
    controlled = [c for c in later_integrated
                  if str(c.get("boot_id")) in CONTROLLED_SET_ACTIVE]
    check("controlled_set_active_is_documented", bool(controlled)
          and all("SETCACTIVE" in str(c.get("change") or "")
                  and "sem flash" in str(c.get("change") or "")
                  and c.get("image_sha256") == SECHDR_SHA
                  and c.get("android_back") is True
                  and c.get("fallback_sha256_final") == BOOT_B_SHA
                  and "20261129-134800" in text
                  for c in controlled),
          f"{len(controlled)} ciclo de controle documentado, boot_b preservado")

    step11 = read_json(HERE / "results/step11.json")
    step12 = read_json(HERE / "results/step12.json")
    check("gate11_artifacts_pass", step11.get("status") == "PASS",
          str(step11.get("status")))
    check("gate12_device_invariant_pass", step12.get("status") == "PASS",
          str(step12.get("status")))

    hashes_ok = bool(stub_sha) and all(sha(path) == manifest.get(key)
                    for path, key in (
                        (build / STUB, "boot_signed_sha256"),
                        (build / "unixnu-external-esp.img", "external_esp_sha256"),
                        (work / "kernel.macho", "kernel_sha256"),
                        (work / "adt/hawaii.adt", "adt_sha256"),
                    ))
    check("stub_manifest_hashes", hashes_ok,
          f"boot={stub_sha[:16]} esp={manifest.get('external_esp_sha256', '')[:16]}")

    unsigned = build / "boot_stub_external_unsigned.img"
    signed = build / STUB
    prefix_ok = (unsigned.is_file() and signed.is_file() and
                 signed.read_bytes()[:unsigned.stat().st_size] == unsigned.read_bytes()
                 and signed.read_bytes().find(b"AVBf") > unsigned.stat().st_size)
    check("stub_boot_avb_signed", prefix_ok, "prefixo unsigned + footer AVBf")

    failed = [c["name"] for c in checks if not c["ok"]]
    out = {
        "step": 16,
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "artifacts": {
            "work": str(work),
            "artifacts": str(artifacts),
            "cycles": len(cycles),
            "rpmb_read_cycles": len(failed_stages),
            "last_cycle": cycles[-1].get("boot_id") if cycles else "",
            "next_image": STUB,
            "next_image_sha256": stub_sha,
            "external_esp_sha256": manifest.get("external_esp_sha256", ""),
        },
        "note": ("Regressao de decisao: o dump do cert_key vem do OTP, o controle "
                 "com imagem boa falhou e a copia do sechdr nao mudou o estagio. "
                 "Nenhum ciclo integrado novo e permitido; proximo mecanismo e o "
                 "stub externo, com prova da ESP em QEMU antes de qualquer flash. "
                 "Nenhum acesso de escrita ao aparelho."),
    }
    path = HERE / "results/step16.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(out, indent=2, ensure_ascii=False) + "\n")
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
