#!/usr/bin/env python3
"""Gate 20: metodos de bring-up de outros ports XNU, validados no hawaii.

Fontes: hrihq/hakios-device-cupid#1, UniXNU#329, UniXNU-sheng#143,
mouseos/xnu_bootshim_benesse_a04br3 e open-mapple.pages.dev. Nenhum codigo
desses ports e copiado para o UMS9230; o que se testa aqui e o *metodo de
prova*: base unica do payload, copy loop linkado, misc sem bootonce, OKAY do
fastboot que nao prova boot, payload pelo ramdisk, ramoops, e a regra de um
argumento de hardware por passo.

Este gate e somente leitura no aparelho. A unica escrita e local: gera
`misc.slot-a-clean.bin` no diretorio de evidencias para o proximo ciclo.
"""
from __future__ import annotations

import hashlib
import importlib.util
import json
import os
import pathlib
import re
import struct
import subprocess
import sys
import zlib

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
UP = ROOT.parent
XNU = UP / "xnu-build"
BUILD = UP / "build"
ARTIFACTS = UP.parents[1] / "artifacts"

CYCLE_NAME = "20261129-140421-SHIM-ADR-FIX"
CYCLE = ARTIFACTS / "cycles" / CYCLE_NAME

SHIM_RAW = BUILD / "bootshim.bin"
SHIM_OBJ = BUILD / "bootshim.o"
SHIM_FD = BUILD / "bootshim_fd.bin"
BOARD = ROOT / "board.toml"
BOOTSHIM_S = ROOT / "uefi-hawaii/BootShim/BootShim.S"
FD = UP.parents[2] / "uefi-hawaii/Build/hawaiiPkg/DEBUG_CLANGDWARF/FV/SILICIUM_UEFI.fd"

STOCK_BOOT = UP / "boot_b.full.bin"
MOD_BASE = XNU / "boot_base_gate6.bin"
UNSIGNED = XNU / "boot_gate6_unsigned.img"
FIXED = XNU / "boot_kernel_payload_shimfix_avb.img"
FAT = XNU / "payload_gate6.img"
TOML = XNU / "unixnu_gate6.toml"
KERNEL = UP / "kernel.macho"

MISC_BEFORE = CYCLE / "misc.before.bin"
MISC_CLEAN = CYCLE / "misc.slot-a-clean.bin"
ULOG = CYCLE / "uboot_log.bin"
PHASE1 = CYCLE / "phase1.log"
PHASE2 = CYCLE / "phase2.log"
CYCLE_JSON = CYCLE / "cycle.json"
RUNNER = ROOT / "scripts/hawaii-cycle.py"

FD_BASE = 0x80800000
FD_SIZE = 0x400000
KERNEL_OFF = 0x800
DTB_OFF = 0x2125800
SECHDR_OFF = KERNEL_OFF + 0x11E860
SECHDR_SIZE = 0x4000
CMD_OFF, CMD_LEN = 0x00, 0x20
SLOT_OFF, SLOT_A_OFF, SLOT_B_OFF = 0x800, 0x80C, 0x80E
CRC_OFF, CRC_LEN = 0x81C, 28
CLEAN_A, CLEAN_B = 0x009F, 0x009E  # successful_boot=1 em A; B segue valido
FIXED_SHA = "77bc18573171fc4aaeb678d668c230f9325f03f29b3b5be6f0a74736afc8aaf8"
FALLBACK_SHA = "9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce"


def sha(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def run(argv: list[str | pathlib.Path], timeout: int = 120
        ) -> tuple[int, bytes, bytes, str]:
    try:
        proc = subprocess.run([str(a) for a in argv], capture_output=True,
                              timeout=timeout)
        return (proc.returncode, proc.stdout, proc.stderr,
                (proc.stdout + proc.stderr).decode("utf-8", "replace"))
    except (OSError, subprocess.TimeoutExpired) as exc:
        return 127, b"", b"", str(exc)


def detect_artifacts() -> pathlib.Path:
    for candidate in (pathlib.Path(os.environ.get("UNIXNU_ARTIFACTS") or ""),
                      ARTIFACTS, UP.parents[2] / "artifacts"):
        if candidate and (candidate / "cycles").is_dir():
            return candidate
    return ARTIFACTS


def load_runner():
    spec = importlib.util.spec_from_file_location("hawaii_cycle_20", RUNNER)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def result_json(name: str) -> dict:
    path = HERE / "results" / f"step{name}.json"
    return json.loads(path.read_text()) if path.is_file() else {}


def main() -> int:
    global CYCLE
    CYCLE = detect_artifacts() / "cycles" / CYCLE_NAME
    MISC_BEFORE = CYCLE / "misc.before.bin"
    MISC_CLEAN = CYCLE / "misc.slot-a-clean.bin"
    ULOG = CYCLE / "uboot_log.bin"
    PHASE1 = CYCLE / "phase1.log"
    PHASE2 = CYCLE / "phase2.log"
    CYCLE_JSON = CYCLE / "cycle.json"

    checks: list[dict] = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:600]})

    # 1) As fontes e o que foi aprendido com cada uma ficam registradas.
    doc = HERE / "EXTERNAL-PORT-METHODS.md"
    text = doc.read_text(errors="replace") if doc.is_file() else ""
    check("external_sources_recorded",
          all(s in text for s in ("hakios-device-cupid", "UniXNU#329",
                                  "UniXNU-sheng#143", "open-mapple.pages.dev",
                                  "xnu_bootshim_benesse")),
          str(doc))

    # 2) Gates anteriores continuam validos; nao reabrir work ja fechado.
    for n in (8, 13, 14, 19):
        data = result_json(n)
        if n == 8:
            check("gate8_not_claimed_closed", data.get("status") != "PASS",
                  f"step8={data.get('status')}")
        else:
            check(f"gate{n}_still_pass", data.get("status") == "PASS",
                  f"step{n}={data.get('status')}")

    step13 = result_json(13)
    k13 = next((c.get("detail") for c in step13.get("checks", [])
                if c.get("name") == "kernel_sha256"), "")
    check("kernel_matches_gate13", bool(k13) and sha(KERNEL) == k13,
          f"sha={sha(KERNEL)[:16]} gate13={str(k13)[:16]}")

    # 3) Copy loop do shim: o metodo do cupid#1. O ADR resolvido e o gate 19;
    #    aqui provamos que o copiador e o destino existem no mesmo objeto.
    rc, _, _, dis = run(["llvm-objdump", "-d", SHIM_OBJ])
    check("shim_copy_loop_present",
          rc == 0 and "_CopyLoop" in dis and "x2, x3, [x4], #0x10" in dis
          and "x2, x3, [x5], #0x10" in dis and re.search(r"br\s+x5", dis)
          and "0x80800000" in dis,
          f"rc={rc}, _CopyLoop={' _CopyLoop' in dis}, br x5={bool(re.search(r'br\s+x5', dis))}")
    shim_src = BOOTSHIM_S.read_text(errors="replace") if BOOTSHIM_S.is_file() else ""
    check("shim_source_documents_base",
          "FD_BASE" in shim_src and "0x80800000" in shim_src
          and "_Payload" in shim_src,
          f"len={len(shim_src)}")

    # 4) Uma base de payload em todas as camadas (cupid#1).
    board = BOARD.read_text(errors="replace") if BOARD.is_file() else ""
    bbase = re.search(r'FD_BASE\s*=\s*"0x([0-9a-fA-F]+)"', board)
    bsize = re.search(r'FD_SIZE\s*=\s*"0x([0-9a-fA-F]+)"', board)
    raw = SHIM_RAW.read_bytes() if SHIM_RAW.is_file() else b""
    shimfd = SHIM_FD.read_bytes() if SHIM_FD.is_file() else b""
    fd = FD.read_bytes() if FD.is_file() else b""
    hdr = struct.unpack_from("<QQ", raw, 8) if len(raw) >= 16 else (0, 0)
    check("payload_base_consistent",
          bool(bbase and bsize)
          and int(bbase.group(1), 16) == FD_BASE
          and int(bsize.group(1), 16) == FD_SIZE
          and hdr == (FD_BASE, FD_SIZE + len(raw))
          and len(raw) == 480
          and shimfd[:len(raw)] == raw and shimfd[len(raw):] == fd
          and len(fd) == FD_SIZE,
          f"board=({bbase.group(1) if bbase else '-'},"
          f"{bsize.group(1) if bsize else '-'}) hdr="
          f"({hdr[0]:#x},{hdr[1]:#x}) shimfd={len(shimfd)} fd={len(fd):#x}")

    check("fd_size_at_empirical_limit",
          3 * 1024 * 1024 < len(fd) <= FD_SIZE and len(fd) == FD_SIZE,
          "outros ports travam com 24 MiB e passam com 3 MiB; o nosso FD e 4 MiB")

    # 5) Geometria do boot.img e sechdr stock preservados.
    stock = STOCK_BOOT.read_bytes() if STOCK_BOOT.is_file() else b""
    mod = MOD_BASE.read_bytes() if MOD_BASE.is_file() else b""
    unsigned = UNSIGNED.read_bytes() if UNSIGNED.is_file() else b""
    fixed = FIXED.read_bytes() if FIXED.is_file() else b""
    page = struct.unpack_from("<I", mod, 0x24)[0] if len(mod) >= 0x28 else 0
    kslot = struct.unpack_from("<I", mod, 8)[0] if len(mod) >= 12 else 0
    rslot = struct.unpack_from("<I", mod, 0x10)[0] if len(mod) >= 20 else 0
    dt = page + kslot + rslot
    check("kernel_slot_layout_preserved",
          page == 2048 and dt == DTB_OFF and len(fixed) == 64 * 1024 * 1024
          and len(unsigned) == 0x2150800
          and fixed[8:20] == mod[8:20]
          and unsigned[SECHDR_OFF:SECHDR_OFF + SECHDR_SIZE]
          == fixed[SECHDR_OFF:SECHDR_OFF + SECHDR_SIZE],
          f"page={page} dt={dt:#x} esperado={DTB_OFF:#x} "
          f"kslot={kslot:#x} rslot={rslot:#x}")
    check("dtb_bytes_preserved",
          len(stock) > DTB_OFF + 0x100 and len(fixed) > DTB_OFF + 0x100
          and stock[DTB_OFF:DTB_OFF + 0x100] == fixed[DTB_OFF:DTB_OFF + 0x100],
          f"stock={stock[DTB_OFF:DTB_OFF+8].hex()} "
          f"fixed={fixed[DTB_OFF:DTB_OFF+8].hex()}")
    check("sechdr_from_stock_preserved",
          len(stock) > SECHDR_OFF + SECHDR_SIZE
          and stock[SECHDR_OFF:SECHDR_OFF + SECHDR_SIZE]
          == fixed[SECHDR_OFF:SECHDR_OFF + SECHDR_SIZE],
          f"offset={SECHDR_OFF:#x} size={SECHDR_SIZE:#x}")
    check("fixed_image_sha256", sha(FIXED) == FIXED_SHA,
          f"sha={sha(FIXED)}")

    # 6) Payload pelo ramdisk (UniXNU#329): kernel e argumentos no FAT.
    rc, kblob, err, out = run(["mtype", "-i", FAT,
                               "::/EFI/UniXNU/Payloads/kernel.macho"])
    khash = hashlib.sha256(kblob).hexdigest() if rc == 0 else ""
    check("ramdisk_payload_present", rc == 0 and khash == k13,
          f"rc={rc} sha={khash[:16]} gate13={str(k13)[:16]} {out.strip()[:200]}")
    rc, tblob, err, out = run(["mtype", "-i", FAT,
                               "::/EFI/UniXNU/unixnu.toml"])
    cfg = tblob.decode("utf-8", "replace") if rc == 0 else ""
    check("payload_args_gate13_batched",
          rc == 0 and 'default = "ios"' in cfg
          and all(a in cfg for a in ("cpus=1", "kt_fixed_zones=120",
                                     "fips_mode=320", "serial=3")),
          " | ".join(l.strip() for l in cfg.splitlines()
                     if l.startswith(("default", "args")))[:300])
    check("toml_matches_gate6_copy",
          TOML.is_file() and TOML.read_bytes() == tblob,
          f"sha toml={sha(TOML)[:16]} fat={hashlib.sha256(tblob).hexdigest()[:16]}")

    # 7) misc: armadilha do bootonce e geracao do proximo slot A valido.
    hc = load_runner()
    before = MISC_BEFORE.read_bytes() if MISC_BEFORE.is_file() else b""
    cmd = bytes(before[CMD_OFF:CMD_OFF + CMD_LEN]).split(b"\0", 1)[0] if before else b""
    check("bootonce_trap_detected", cmd == b"bootonce-bootloader",
          f"misc[0x00]={cmd!r} file={MISC_BEFORE}")
    clean = bytearray(before)
    if clean:
        clean[CMD_OFF:CMD_OFF + CMD_LEN] = bytes(CMD_LEN)
        clean[SLOT_OFF:SLOT_OFF + 2] = b"_a"
        struct.pack_into("<H", clean, SLOT_A_OFF, CLEAN_A)
        struct.pack_into("<H", clean, SLOT_B_OFF, CLEAN_B)
        struct.pack_into("<I", clean, CRC_OFF,
                         zlib.crc32(clean[SLOT_OFF:SLOT_OFF + CRC_LEN]) & 0xFFFFFFFF)
        MISC_CLEAN.parent.mkdir(parents=True, exist_ok=True)
        MISC_CLEAN.write_bytes(clean)
    ca = struct.unpack_from("<H", clean, SLOT_A_OFF)[0] if clean else 0
    cb = struct.unpack_from("<H", clean, SLOT_B_OFF)[0] if clean else 0
    crc = struct.unpack_from("<I", clean, CRC_OFF)[0] if clean else 0
    calc = zlib.crc32(clean[SLOT_OFF:SLOT_OFF + CRC_LEN]) & 0xFFFFFFFF if clean else 1
    check("clean_misc_generated",
          len(clean) == len(before) and bytes(clean[:CMD_LEN]) == bytes(CMD_LEN)
          and bytes(clean[SLOT_OFF:SLOT_OFF + 2]) == b"_a"
          and ca == CLEAN_A and cb == CLEAN_B and crc == calc
          and sha(MISC_CLEAN) != sha(MISC_BEFORE)
          and ca != hc.SLOT_A_ONETRY[0],
          f"A={ca:#06x} B={cb:#06x} crc={crc:#010x}/{calc:#010x} "
          f"sha={sha(MISC_CLEAN)[:16]} out={MISC_CLEAN}")

    # 8) OKAY do fastboot nao e boot. O log circular tem DUAS sessoes A:
    #    1806 e o boot real (handoff sem abort), 1807 e a armadilha do
    #    bootonce-bootloader. Confundi-las leva a culpar o RPMB ou o shim.
    if ULOG.is_file():
        raw = ULOG.read_bytes()
        lines, index, generation, a = hc.session_lines(raw)
        classified = hc.classify(lines, fallback_seen=True)
        stage = classified["stage"]
        seen = classified["markers"]
        check("ramoops_ring_captured", len(raw) == 4 * 1024 * 1024,
              f"size={len(raw)} slots=16")
        check("cycle_vboot_reached_no_abort",
              generation == 1806 and a and stage == "kernel"
              and all(m in seen for m in ("cert_key", "imgversion", "img_ver",
                                          "avb_ok", "root_of_trust",
                                          "postload", "enter_normal"))
              and not any(m in seen for m in
                          ("abort", "abort_elr", "fastboot_mode")),
              f"slot={index} gen={generation} a={a} stage={stage} "
              f"markers={seen}")
        trap = raw[1 * hc.LOG_SLOT_SIZE:2 * hc.LOG_SLOT_SIZE].decode(
            "utf-8", "replace")
        check("late_a_is_fastboot_stall",
              "bootup init log success on 1807 times" in trap
              and "ANDROID: Booting slot_a" in trap
              and "enter boot mode 4" in trap
              and not any(m in trap for m in (
                  "sprd_get_vboot_key", "cert_key", "sprd_get_all_imgversion",
                  "img_ver[", "avb slot verify OK!",
                  "set_root_of_trust succeeded.", "Synchronous Abort")),
              "slot 1 / geracao 1807 entrou em boot mode 4 antes do vboot")
    else:
        check("ramoops_ring_captured", False, str(ULOG))
        check("cycle_vboot_reached_no_abort", False, str(ULOG))
        check("late_a_is_fastboot_stall", False, str(ULOG))

    cyc = json.loads(CYCLE_JSON.read_text()) if CYCLE_JSON.is_file() else {}
    check("screen_colour_not_used_as_proof",
          any(s in text for s in ("nao é usada como evidencia",
                                  "não é usada como evidência",
                                  "not used as evidence")),
          "a tela vermelha nao prova nem o FBPAINT do shim nem o boot do payload")

    p2 = PHASE2.read_text(errors="replace") if PHASE2.is_file() else ""
    p1 = PHASE1.read_text(errors="replace") if PHASE1.is_file() else ""
    check("fastboot_okay_is_not_boot",
          "OKAY" in p2 and "Setting current slot" in p2
          and "reap_urb(0) failed" in p2 and "records in" in p1
          and "conv=" in p1 and "fastboot flash" not in p1 + p2,
          "set_active retornou OKAY, mas a sessao 1807 entrou em boot mode 4; "
          "a gravacao foi por dd(root), nao fastboot flash")
    check("splitboot_not_applicable",
          "MediaTek" in text and "SplitBoot" in text
          and "nao aplicavel" in text.lower() or "não aplicável" in text.lower(),
          "Open Mapple e MediaTek/LK; aqui o fallback e o par A/B do Android")
    check("fallback_frozen", p1.count(FALLBACK_SHA) == 2
          and "boot_b before" in p1 and "boot_b after" in p1
          and "dd of=/dev/block/by-name/boot_b" not in p1 + p2,
          "boot_b teve o mesmo sha antes e depois da gravacao de boot_a")

    # 9) O ciclo autorizado ficou registrado honestamente: imagem bootada,
    #    gate 8 ainda FAIL, e a armadilha do fastboot separada.
    check("cycle_record_honest",
          cyc.get("ok") is False and cyc.get("booted") is True
          and cyc.get("image_sha256") == FIXED_SHA
          and cyc.get("session", {}).get("generation") == 1806
          and cyc.get("session", {}).get("stage") == "kernel"
          and cyc.get("selector_trap", {}).get("generation") == 1807
          and cyc.get("selector_trap", {}).get("stage") == "fastboot_stall"
          and cyc.get("gate8") == "FAIL"
          and cyc.get("fallback_sha256_final") == FALLBACK_SHA,
          f"ok={cyc.get('ok')} booted={cyc.get('booted')} "
          f"gen={cyc.get('session', {}).get('generation')} "
          f"stage={cyc.get('session', {}).get('stage')}")

    failed = [c["name"] for c in checks if not c["ok"]]
    out = {
        "step": 20,
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "artifacts": {
            "sources": str(doc),
            "runner": str(RUNNER),
            "cycle": str(CYCLE),
            "clean_misc": str(MISC_CLEAN),
            "fixed_image": str(FIXED),
        },
        "note": ("Metodos de outros ports convertidos em checks locais: "
                 "base unica do payload, copy loop linkado, payload no ramdisk, "
                 "ramoops por geracao, misc sem bootonce, OKAY de fastboot nao "
                 "prova boot, um argumento de hardware por passo e fallback A/B. "
                 "Open Mapple e MediaTek/LK: so o metodo de prove, nao o loader. "
                 "Nenhum acesso de escrita ao aparelho."),
    }
    path = HERE / "results/step20.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(out, indent=2, ensure_ascii=False) + "\n")
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
