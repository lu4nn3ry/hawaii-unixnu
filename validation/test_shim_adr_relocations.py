#!/usr/bin/env python3
"""Gate 19: o BootShim era objcopy'ado sem link e seus ADR apontavam para si.

Evidencia hardware (geracao 1805, ciclo SETCACTIVE-A):
  cert_key -> ab_slot_flag is 0 -> img_ver[] -> avb slot verify OK! ->
  set_root_of_trust succeeded. -> enter mode normal ->
  "Synchronous Abort" handler, esr 0x96000021 / ELR: 800800c0

0x800800c0 e o primeiro `ldp x2, x3, [x4], #0x10` do copiador do shim.
`llvm-readobj -r build/bootshim.o` mostra seis relocacoes
R_AARCH64_ADR_PREL_LO21 (_Payload/_Head) nao aplicadas; `llvm-objcopy -O
binary` direto do .o deixa `adr xN, #0`.  Assim x4 = PC = 0x8008009c
(desalinhado) e o ldp gera o alignment fault (esr 0x96000021).

Este gate e somente leitura: prova o bug no log, prova que a imagem que
esta em boot_a tem os ADR quebrados, e verifica a imagem corrigida
(relink com ld.lld + avbtool add_hash_footer) sem gravar no aparelho.
"""
from __future__ import annotations

import hashlib
import json
import os
import pathlib
import re
import struct
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
WORK = HERE.parent
UP = WORK.parent
XNU = UP / "xnu-build"
BUILD = UP / "build"
ARTIFACTS = UP.parents[1] / "artifacts"

OLD_IMAGE = XNU / "boot_kernel_payload_avb.img"       # a que esta em boot_a
FIX_IMAGE = XNU / "boot_kernel_payload_shimfix_avb.img"
UNSIGNED = XNU / "boot_gate6_unsigned.img"
SHIM_OBJ = BUILD / "bootshim.o"
SHIM_RAW = BUILD / "bootshim.bin"
AVBTOOL = UP / "halium/avbtool.py"
AVB_KEY = UP / "halium/avb-test-key.pem"
RELINK = WORK / "scripts/relink_bootshim.py"

KERNEL_OFF = 0x800
SHIM_LEN = 0x1E0                  # _Payload comeca logo apos os 480 bytes
PAYLOAD = SHIM_LEN
HEAD = 0x0
ADRS = {0x000: (1, PAYLOAD), 0x09C: (4, PAYLOAD), 0x0B0: (7, PAYLOAD),
        0x0B4: (8, HEAD), 0x108: (7, PAYLOAD), 0x10C: (8, HEAD)}
OLD_BOOT_A = "b122a30fbc31e39edaf89d097aa61c7ea2146cf13586d42b337c657785d33987"
NEW_BOOT_SHA = "77bc18573171fc4aaeb678d668c230f9325f03f29b3b5be6f0a74736afc8aaf8"


def sha(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else ""


def adr(rd: int, at: int, target: int) -> int:
    imm = target - at
    lo = imm & 3
    hi = (imm >> 2) & 0x7FFFF
    return (0x10000000 | (lo << 29) | (hi << 5) | rd) & 0xFFFFFFFF


def run(argv: list[str], timeout: int = 120) -> tuple[int, str, str]:
    try:
        proc = subprocess.run([str(a) for a in argv], capture_output=True,
                              text=True, timeout=timeout)
        return proc.returncode, proc.stdout, proc.stderr
    except (OSError, subprocess.TimeoutExpired) as exc:
        return 127, "", str(exc)


def detect_artifacts() -> pathlib.Path:
    candidates = [pathlib.Path(os.environ.get("UNIXNU_ARTIFACTS") or ""),
                  ARTIFACTS, UP.parents[2] / "artifacts", WORK / "artifacts"]
    for candidate in candidates:
        if candidate and (candidate / "cycles").is_dir():
            return candidate
    return ARTIFACTS


def hardware_sessions(artifacts: pathlib.Path) -> list[dict]:
    out = []
    for path in sorted((artifacts / "cycles").glob("*/uboot_log.bin")):
        raw = path.read_bytes()
        for idx in range(len(raw) // 0x40000):
            text = raw[idx * 0x40000:(idx + 1) * 0x40000].decode("utf-8", "replace")
            gens = re.findall(r"bootup init log success on (\d+) times", text)
            out.append({
                "log": str(path), "slot": idx,
                "generation": int(gens[-1]) if gens else -1,
                "a": "ANDROID: Booting slot_a" in text,
                "flag": "sprd_get_all_imgversion: ab_slot_flag is 0" in text,
                "avb": "avb slot verify OK!" in text,
                "trust": "set_root_of_trust succeeded." in text,
                "normal": "enter mode normal" in text,
                "abort": "Synchronous Abort" in text,
                "esr": "esr 0x96000021" in text,
                "elr": bool(re.search(r"ELR:\s+800800c0", text)),
                "marker": "UNIXNU:" in text or "DARWINBOOT:" in text,
            })
    return out


def main() -> int:
    artifacts = detect_artifacts()
    checks: list[dict] = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:500]})

    raw = SHIM_RAW.read_bytes() if SHIM_RAW.is_file() else b""
    check("raw_shim_has_zeroed_adrs",
          len(raw) == SHIM_LEN and all(
              struct.unpack_from("<I", raw, off)[0] == adr(rd, off, off)
              for off, (rd, _) in ADRS.items()),
          f"len={len(raw):#x}, {len(ADRS)} ADRs apontando para o proprio PC")

    rc, out, err = run(["llvm-readobj", "-r", SHIM_OBJ])
    relocs = [ln for ln in out.splitlines()
              if "R_AARCH64_ADR_PREL_LO21" in ln]
    check("object_has_six_unapplied_relocs", rc == 0 and len(relocs) == 6,
          f"rc={rc}, {len(relocs)} R_AARCH64_ADR_PREL_LO21: "
          + ", ".join(ln.strip().split()[-2] for ln in relocs))

    # Relink tool reproduces exactly the six fixed words.
    relinked = pathlib.Path(os.environ.get("TMPDIR", "/tmp/opencode")) / "gate19-bootshim.bin"
    rc, out, err = run([sys.executable, RELINK, "--object", SHIM_OBJ,
                        "--output", relinked, "--expect-size", str(SHIM_LEN)])
    linked = relinked.read_bytes() if relinked.is_file() else b""
    check("relink_resolves_adrs",
          rc == 0 and len(linked) == SHIM_LEN and all(
              struct.unpack_from("<I", linked, off)[0] == adr(rd, off, target)
              for off, (rd, target) in ADRS.items()),
          (out + err).strip()[-300:])

    old = OLD_IMAGE.read_bytes() if OLD_IMAGE.is_file() else b""
    fixed = FIX_IMAGE.read_bytes() if FIX_IMAGE.is_file() else b""
    check("old_image_matches_on_device",
          sha(OLD_IMAGE) == OLD_BOOT_A and len(old) == 67108864,
          f"sha={sha(OLD_IMAGE)[:16]} esperado={OLD_BOOT_A[:16]}")

    old_words = [struct.unpack_from("<I", old, KERNEL_OFF + off)[0]
                 for off in ADRS] if len(old) > KERNEL_OFF + 0x110 else []
    check("old_image_has_broken_adrs",
          old_words == [adr(rd, off, off) for off, (rd, _) in ADRS.items()],
          [f"{w:#010x}" for w in old_words])

    new_words = [struct.unpack_from("<I", fixed, KERNEL_OFF + off)[0]
                 for off in ADRS] if len(fixed) > KERNEL_OFF + 0x110 else []
    check("fixed_image_has_resolved_adrs",
          new_words == [adr(rd, off, target) for off, (rd, target) in ADRS.items()],
          [f"{w:#010x}" for w in new_words])
    check("fixed_image_sha256", sha(FIX_IMAGE) == NEW_BOOT_SHA,
          f"sha={sha(FIX_IMAGE)}")

    # Geometry must be byte-identical except for the six ADR words.
    unsigned = UNSIGNED.read_bytes() if UNSIGNED.is_file() else b""
    n = min(len(old), len(fixed), len(unsigned))
    diffs = [i for i in range(n) if old[i] != fixed[i]]
    expected_diffs = {KERNEL_OFF + off + i for off in ADRS for i in range(4)}
    check("geometry_preserved",
          len(old) == len(fixed) == 67108864
          and len(unsigned) == 34932736
          and set(diffs).issubset(expected_diffs)
          and all(any(KERNEL_OFF + off + i in diffs for i in range(4))
                  for off in ADRS)
          and old[KERNEL_OFF + 0x38:KERNEL_OFF + 0x3c]
          == fixed[KERNEL_OFF + 0x38:KERNEL_OFF + 0x3c] == b"ARMd"
          and old[8:16] == fixed[8:16],
          f"diffs={[hex(i) for i in diffs]} kslot/rslot="
          f"{struct.unpack_from('<II', fixed, 8) if len(fixed) >= 16 else None}")

    rc, out, err = run([sys.executable, AVBTOOL, "info_image",
                        "--image", FIX_IMAGE])
    fixed_unsigned = fixed[:34932736] if len(fixed) >= 34932736 else b""
    digest = hashlib.sha256(bytes.fromhex(
        "f83b993601311bca149a573c1e737666ff011f6cf2aa2a5ae822f91b97af0991")
        + fixed_unsigned).hexdigest()
    check("avb_footer_and_digest",
          rc == 0 and re.search(r"Rollback Index:\s+2\b", out)
          and "SHA256_RSA4096" in out and digest in out,
          f"rc={rc} digest={digest[:16]}")

    sessions = hardware_sessions(artifacts)
    abort = [s for s in sessions if s["a"] and s["flag"] and s["avb"]
             and s["trust"] and s["normal"] and s["abort"] and s["esr"]
             and s["elr"]]
    newest = max((s["generation"] for s in abort), default=-1)
    abort = [s for s in abort if s["generation"] == newest]
    check("hardware_abort_matches_unresolved_adr", bool(abort)
          and not any(s["marker"] for s in abort),
          f"{len(abort)} sessao A gen={newest} com AVB+root_of_trust+"
          f"ELR 800800c0/esr 96000021, nenhuma com UNIXNU:/DARWINBOOT:")

    step8 = json.loads((HERE / "results/step8.json").read_text())
    check("gate8_not_claimed_closed", step8.get("status") != "PASS",
          f"step8={step8.get('status')}")

    doc = HERE / "SHIM-ADR-RELOCATION.md"
    text = doc.read_text(errors="replace") if doc.is_file() else ""
    check("root_cause_documented",
          all(w in text for w in ("R_AARCH64_ADR_PREL_LO21", "ELR: 800800c0",
                                  "0x96000021", "ld.lld", "boot_b")),
          str(doc))

    failed = [c["name"] for c in checks if not c["ok"]]
    result = {
        "step": 19,
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "artifacts": {
            "old_image": str(OLD_IMAGE),
            "fixed_image": str(FIX_IMAGE),
            "object": str(SHIM_OBJ),
            "artifacts_dir": str(artifacts),
            "abort_generation": newest,
        },
        "note": ("O .o do BootShim tinha seis ADRs nao resolvidos; objcopy direto "
                 "deixou adr xN,#0. x4=0x8008009c causou alignment fault em "
                 "0x800800c0 (esr 0x96000021) depois do AVB/root_of_trust. "
                 "Relink com ld.lld corrige os seis ponteiros sem mudar a "
                 "geometria; imagem reassinada. Nenhum flash feito."),
    }
    path = HERE / "results/step19.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
    print(json.dumps(result, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
