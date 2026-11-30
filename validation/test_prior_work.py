#!/usr/bin/env python3
"""Regressao de todo o trabalho feito nas sessoes anteriores (gate 15).

Nao toca no aparelho. Verifica, num unico lugar:

* kernel/ADT de producao e os 4 marcos de semihosting do gate 13;
* patches nativos, defconfig, board.toml e boot args do payload;
* pipeline de pack/payload com DTB stock em 0x2125800 e sechdr preservado;
* assinatura AVB com avbtool add_hash_footer (nao o footer proprietario);
* classificador generation-first do uboot_log circular;
* correcoes de caminho do harness e snapshot read-only do aparelho;
* commit do gate 13, tabela do AGENTS.md e nota Dontpad.

Saida JSON no mesmo formato das outras gates.
"""
from __future__ import annotations

import hashlib
import importlib.util
import json
import os
import pathlib
import struct
import subprocess
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
TREE = HERE.parent
WORK = HERE.parent.parent
CORE = pathlib.Path("/home/luan/unixnu/UniXNU")
ARTIFACTS = pathlib.Path("/home/luan/unixnu/artifacts")
KERNEL = CORE / "out/hawaii/ipados-17.7.11-21H461/hawaii/kernel/kernel.macho"
ADT = WORK / "adt/hawaii.adt"
QEMU_ADT = pathlib.Path("/tmp/opencode/hawaii-qemu.adt")
BASE = WORK / "boot_b.full.bin"
CANDIDATE = WORK / "xnu-build/boot_kernel_payload_avb.img"
PAYLOAD_FAT = WORK / "xnu-build/payload_gate6.img"
CYCLE = ARTIFACTS / "cycles/20261129-060214-GATE13-FULLBOOT"
KERNEL_SHA = "ee598f17aaf14c9404d894629c3ec310ca7ec84a257924d0663d8a71acfe9892"
ADT_SHA = "88789cb89b1d3522df9fae5a8c9afc5860683908e7beb5b5f6a7212337f12f03"
QEMU_ADT_SHA = "276e1aa8afa08b0b996976d04022cdab7c00d86984dfce65ac48fc717c4f6e56"
BOOT_B_SHA = "9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce"
BOOT_ARGS = ("cpus=1", "kt_fixed_zones=120", "fips_mode=320")
PATCHES = ("platform-sleep-hook-storage.patch",
           "source-crypto-early-bootstrap.patch",
           "disable-trust-cache-runtime.patch",
           "native-dt-max-cpus.patch")
# sechdr_offset is relative to the loaded kernel (shim+FD), which starts at
# file offset 0x800 inside boot.img.  Copy at least the cert at +0x60.
SECHDR_FILE_OFFSET = 0x800 + 0x11e860
SECHDR_SIZE = 0x4000
DTB_OFFSET = 0x2125800


def sha(path):
    return hashlib.sha256(pathlib.Path(path).read_bytes()).hexdigest()


def run(argv, timeout=300, env=None):
    proc = subprocess.run([str(a) for a in argv], capture_output=True,
                          text=True, timeout=timeout, env=env)
    return proc.returncode, proc.stdout, proc.stderr


def load_module(path):
    spec = importlib.util.spec_from_file_location(path.stem, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def result_json(checks, note, extra=None):
    failed = [c["name"] for c in checks if not c["ok"]]
    data = {
        "step": 15,
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "note": note,
    }
    data.update(extra or {})
    return data


def main():
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:1200]})

    # 1) Artefatos de producao e prova do gate 13.
    check("kernel_sha", KERNEL.is_file() and sha(KERNEL) == KERNEL_SHA,
          sha(KERNEL) if KERNEL.is_file() else str(KERNEL))
    check("adt_sha", ADT.is_file() and sha(ADT) == ADT_SHA,
          sha(ADT) if ADT.is_file() else str(ADT))
    step13 = TREE / "validation/results/step13.json"
    d13 = json.loads(step13.read_text()) if step13.is_file() else {}
    milestones = d13.get("milestones") or []
    check("gate13_pass", d13.get("status") == "PASS" and len(milestones) == 4
          and all(m.get("ok") and m.get("semi_hit") for m in milestones),
          f"{d13.get('status')} {[m.get('label') for m in milestones]}")

    # 2) Ferramentas de sonda: semihosting, site-va, ADT QEMU-only.
    patcher = (TREE / "validation/qemu/patch-xnu-entry-probe.py").read_text()
    runner = (TREE / "validation/qemu/qemu-run-semihosting.py").read_text()
    probe = (TREE / "validation/probe_qemu_progress.py").read_text()
    check("semihosting_tooling",
          "--semihosting" in patcher and "--site-va" in patcher
          and "-semihosting-config" in runner and "--only" in probe,
          "patcher --semihosting/--site-va, runner -semihosting-config, probe --only")
    check("qemu_adt_derivation",
          QEMU_ADT.is_file() and sha(QEMU_ADT) == QEMU_ADT_SHA
          and b"wdt" not in QEMU_ADT.read_bytes(),
          sha(QEMU_ADT) if QEMU_ADT.is_file() else str(QEMU_ADT))

    # 3) Patches nativos, defconfig e boot args de producao.
    series = (TREE / "patches/xnu/series").read_text()
    missing = [p for p in PATCHES if not (TREE / "patches/xnu" / p).is_file()
               or p not in series]
    check("native_patches", not missing, f"faltando: {missing}")
    defconfig = (TREE / "configs/hawaii_defconfig").read_text()
    expected_cfg = ('CONFIG_XNU_NATIVE_AES=n',
                    'CONFIG_XNU_CRYPTO_BOOTSTRAP="source"',
                    'CONFIG_XNU_TRUST_CACHE_RUNTIME=n')
    check("defconfig_flags", all(line in defconfig for line in expected_cfg),
          expected_cfg)
    board = (TREE / "board.toml").read_text()
    check("board_args", all(arg in board for arg in BOOT_ARGS), BOOT_ARGS)
    for name in ("unixnu_gate6.toml", "unixnu_external.toml"):
        toml = WORK / "xnu-build" / name
        text = toml.read_text() if toml.is_file() else ""
        check(f"payload_args_{name}", all(arg in text for arg in BOOT_ARGS),
              str(toml))

    # 4) Pack/payload: DTB stock, kernel embarcado, sechdr preservado.
    pack = (TREE / "scripts/pack_unixnu_boot.py").read_text()
    check("pack_preserves_stock_slots",
          'kernel_slot = stock["ramdisk"][0] - ps' in pack
          and 'ramdisk_slot = stock["dtb"][0] - stock["ramdisk"][0]' in pack,
          "pack_unixnu_boot.py preserva os slots stock e o DTB em 0x2125800")
    builder = (TREE / "scripts/build_gate6_payload.py").read_text()
    check("avbtool_signer",
          'str(WORK / "halium/avbtool.py")' in builder
          and '"add_hash_footer", "--image", str(signed)' in builder
          and 'str(ROOT / "scripts/avb_sign.py")' not in builder,
          "build_gate6_payload.py usa halium/avbtool.py add_hash_footer")
    if CANDIDATE.is_file() and BASE.is_file():
        cand = CANDIDATE.read_bytes()
        stock = BASE.read_bytes()
        ps = struct.unpack_from("<I", cand, 0x24)[0]
        ksz = struct.unpack_from("<I", cand, 8)[0]
        rsz = struct.unpack_from("<I", cand, 16)[0]
        dtb = ps + ((ksz + ps - 1) // ps) * ps + ((rsz + ps - 1) // ps) * ps
        check("dtb_offset_stock", dtb == DTB_OFFSET
              and cand[dtb:dtb + 0x1000] == stock[dtb:dtb + 0x1000],
              f"dtb={hex(dtb)}")
        src = stock[SECHDR_FILE_OFFSET:SECHDR_FILE_OFFSET + SECHDR_SIZE]
        dst = cand[SECHDR_FILE_OFFSET:SECHDR_FILE_OFFSET + SECHDR_SIZE]
        check("sechdr_preserved", src == dst,
              f"file offset {hex(SECHDR_FILE_OFFSET)} bytes {SECHDR_SIZE:#x}")
    else:
        check("dtb_offset_stock", False, "imagem candidata ou base ausente")
        check("sechdr_preserved", False, "imagem candidata ou base ausente")

    layout_script = HERE / "test_avb_layout.py"
    rc, out, err = run([sys.executable, layout_script, CANDIDATE, BASE])
    try:
        layout = json.loads(out)
        check("avb_layout", rc == 0 and layout.get("status") == "PASS",
              layout.get("failed", err.strip()[:300]))
    except ValueError:
        check("avb_layout", False, (out + err).strip()[:300])

    if PAYLOAD_FAT.is_file():
        with tempfile.TemporaryDirectory(prefix="prior-work-") as tmp:
            dest = pathlib.Path(tmp) / "kernel.macho"
            rc, out, err = run(["mcopy", "-i", PAYLOAD_FAT,
                                "::/EFI/UniXNU/Payloads/kernel.macho", dest], 60)
            check("embedded_kernel", rc == 0 and dest.is_file()
                  and sha(dest) == KERNEL_SHA,
                  sha(dest) if dest.is_file() else (out + err).strip()[:300])
    else:
        check("embedded_kernel", False, str(PAYLOAD_FAT))

    # 5) Classificador generation-first e ciclo real gravado.
    rc, out, err = run([sys.executable, HERE / "test_cycle_classifier.py"])
    try:
        cls = json.loads(out)
        check("classifier_generation_first", rc == 0 and cls.get("status") == "PASS",
              cls.get("failed", err.strip()[:300]))
    except ValueError:
        check("classifier_generation_first", False, (out + err).strip()[:300])
    log = CYCLE / "uboot_log.bin"
    if log.is_file():
        hc = load_module(TREE / "scripts/hawaii-cycle.py")
        lines, index, generation, a = hc.session_lines(log.read_bytes())
        stage = hc.classify(lines, fallback_seen=True)["stage"]
        check("cycle_generation_1799",
              generation >= 1799 and a and index == 10,
              f"slot={index} generation={generation} a={a} stage={stage}")
        cycle = json.loads((CYCLE / "cycle.json").read_text())
        check("cycle_hashes_selfconsistent",
              cycle.get("image_sha256") == cycle.get("boot_a_sha256_after_write")
              and cycle.get("fallback_sha256_final") == BOOT_B_SHA
              and cycle.get("fallback_sha256_before") == BOOT_B_SHA,
              f"image={cycle.get('image_sha256')} fallback={cycle.get('fallback_sha256_final')}")
    else:
        check("cycle_generation_1799", False, str(log))
        check("cycle_hashes_selfconsistent", False, str(CYCLE))

    # 6) Correcoes de caminho do harness e snapshot do aparelho.
    validate = (HERE / "validate.py").read_text()
    avb_layout = layout_script.read_text()
    device_test = (HERE / "test_device_state.py").read_text()
    classifier_test = (HERE / "test_cycle_classifier.py").read_text()
    check("harness_paths",
          "TREE = HERE.parent" in validate and "WORK = HERE.parent.parent" in validate
          and "WORK = HERE.parent.parent" in avb_layout
          and KERNEL_SHA in device_test
          and "20261129-020842-AVBTOOL-FOOTER/uboot_log.bin" in classifier_test,
          "validate.py/test_avb_layout.py/test_device_state.py/test_cycle_classifier.py")
    for step in (10, 11, 12, 14):
        path = HERE / f"results/step{step}.json"
        data = json.loads(path.read_text()) if path.is_file() else {}
        check(f"gate{step}_pass", data.get("status") == "PASS", data.get("status"))
    if device_test and (HERE / "results/step12.json").is_file():
        d12 = json.loads((HERE / "results/step12.json").read_text())
        check("fallback_sacred", BOOT_B_SHA in json.dumps(d12), BOOT_B_SHA)

    # 7) Commits, documentacao e nota original.
    env = dict(os.environ,
               GIT_OBJECT_DIRECTORY="/home/luan/unixnu/hawaii-unixnu/.git/objects-new",
               GIT_ALTERNATE_OBJECT_DIRECTORIES="/home/luan/unixnu/hawaii-unixnu/.git/objects")
    rc, out, err = run(["git", "-C", TREE, "cat-file", "-t", "2bec3dd"], 60, env)
    check("gate13_commit", rc == 0 and out.strip() == "commit",
          out.strip() or err.strip()[:200])
    agents = pathlib.Path("/home/luan/AGENTS.md").read_text()
    check("agents_table", "| 13 | `2bec3dd`" in agents
          and "objects-new" in agents and "b122a30f" in agents,
          "tabela de gates, workaround git e hash do candidato")
    report = HERE / "REGRESSION-20261129-055919.md"
    report_text = report.read_text() if report.is_file() else ""
    check("regression_report", bool(report_text)
          and "| 8 | FAIL" in report_text and "| 13 | PASS" in report_text,
          str(report))
    note = pathlib.Path("/tmp/opencode/dontpad/hawaii-unixnu.txt")
    check("dontpad_rule", note.is_file()
          and "arm_init" in note.read_text(errors="replace")
          and "bsd_init" in note.read_text(errors="replace"), str(note))

    out = result_json(checks,
                      "Regressao de todo o trabalho anterior: kernel/ADT, gate 13, "
                      "patches nativos, AVB add_hash_footer, DTB stock, sechdr, "
                      "classificador generation-first, harness, snapshot e commits. "
                      "Nenhum acesso de escrita ao aparelho.")
    path = HERE / "results/step15.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(out, indent=2, ensure_ascii=False) + "\n")
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0 if out["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
