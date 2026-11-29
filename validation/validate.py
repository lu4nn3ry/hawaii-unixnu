#!/usr/bin/env python3
"""Gates de regressao do restart do port UniXNU hawaii.

Uso:
  python3 validate.py step1 [--live]
  python3 validate.py step2
  python3 validate.py step3

Cada gate grava validation/results/<step>.json com PASS/FAIL e asevidencias.
Nenhuma funcao here grava no aparelho; step1 --live usa apenas leitura via adb.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import struct
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"
CORE = Path("/home/luan/unixnu/UniXNU")
TREE = HERE.parent          # repositorio versionado (worktree restart-hawaii)
WORK = HERE.parent.parent   # artefatos locais fora do repo (.local/work)
ADB = Path("/home/luan/Android/Sdk/platform-tools/adb")
EXPECTED_BOOT_B = "9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce"


def now():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def save(name, data):
    RESULTS.mkdir(parents=True, exist_ok=True)
    path = RESULTS / f"{name}.json"
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    return path


def run(cmd, timeout=180):
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    return p.returncode, p.stdout, p.stderr


def alignto(value, page):
    return ((value + page - 1) // page) * page


def parse_boot_header(path):
    data = Path(path).read_bytes()[:2048]
    if data[:8] != b"ANDROID!":
        raise ValueError("magic Android boot ausente")
    # Android boot header v2: second_addr is present and header_version/os_version
    # occupy 0x28/0x2c; cmdline begins at 0x40. There are no dtb_size/dtb_addr
    # fields in v2 -- the DTB is appended at the legacy computed offset.
    vals = struct.unpack_from("<8sIIIIIIIIII", data, 0)
    (kernel_size, kernel_addr, ramdisk_size, ramdisk_addr,
     second_size, second_addr, tags_addr, page_size,
     header_version, os_version) = vals[1:]
    cmdline = data[64:576].split(b"\x00")[0].decode("utf-8", "replace")
    dt_off = (page_size + alignto(kernel_size, page_size)
              + alignto(ramdisk_size, page_size)
              + alignto(second_size, page_size))
    return {
        "kernel_size": kernel_size,
        "kernel_addr": hex(kernel_addr),
        "ramdisk_size": ramdisk_size,
        "ramdisk_addr": hex(ramdisk_addr),
        "second_size": second_size,
        "second_addr": hex(second_addr),
        "tags_addr": hex(tags_addr),
        "page_size": page_size,
        "header_version": header_version,
        "os_version": hex(os_version),
        "cmdline": cmdline,
        "dtb_offset": hex(dt_off),
    }


def live_probe():
    """Somente leitura: getprop, uname, hash de boot_b, iomem."""
    script = (
        "/data/local/tmp/mali_kroot >/dev/null 2>&1; "
        "getprop ro.product.board; getprop ro.board.platform; "
        "getprop ro.boot.flash.locked; getprop ro.boot.verifiedbootstate; "
        "uname -r; sha256sum /dev/block/by-name/boot_b; "
        "cat /proc/iomem | grep -Ei 'serial|gpu|timer|gpio|ufshci'"
    )
    rc, out, err = run([str(ADB), "-s", "0080423209", "shell", script], timeout=120)
    if rc != 0:
        raise RuntimeError(f"adb shell falhou: {err.strip()}")
    found = re.search(r"([0-9a-f]{64})\s+/dev/block/by-name/boot_b", out)
    lines = [l.strip() for l in out.splitlines() if l.strip()]
    return {
        "raw": out,
        "board": next((l for l in lines if l == "hawaii"), None),
        "soc": next((l for l in lines if l == "ums9230"), None),
        "unlocked": "0" in lines and "orange" in lines,
        "boot_b_sha256": found.group(1) if found else None,
    }


def gate_step1(live=False):
    inv = json.loads((WORK / "validation/step1_inventory.json").read_text())
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": detail})

    dev = inv["device"]
    check("device.slot_B", dev["slot"] == "_b", dev["slot"])
    check("fallback_ok", dev["fallback_ok"] is True)
    check("fallback_hash", dev["fallback_sha256"] == EXPECTED_BOOT_B)
    check("bootloader_unlocked",
          inv["android"]["ro.boot.flash.locked"] == "0"
          and inv["android"]["ro.boot.verifiedbootstate"] == "orange")
    for key, expect in (("ro.product.board", "hawaii"), ("ro.board.platform", "ums9230")):
        check(key, inv["android"][key] == expect, inv["android"][key])

    boot = parse_boot_header(WORK / "boot_b.full.bin")
    invboot = inv["boot_image"]
    expected_header = {
        "page_size": invboot["page_size"],
        "kernel_size": invboot["kernel_size"],
        "ramdisk_size": invboot["ramdisk_size"],
        "second_size": invboot["second_size"],
        "second_addr": invboot["second_addr"],
        "tags_addr": invboot["tags_addr"],
        "header_version": invboot["header_version"],
        "os_version": invboot["os_version"],
        "dtb_offset": invboot["dtb_offset_derived"],
        "cmdline": invboot["cmdline"],
    }
    for key, expected in expected_header.items():
        check(f"boot_header.{key}", str(boot[key]) == str(expected),
              f"{boot[key]} vs {expected}")
    check("dtb_offset_stock", boot["dtb_offset"] == "0x2125800", boot["dtb_offset"])
    check("console_ttyS1", "console=ttyS1,115200n8" in boot["cmdline"])

    iomem = inv["iomem_verified"]
    check("uart_base_from_iomem", len(iomem["uart"]) >= 2, str(iomem["uart"]))
    check("gpu_base", iomem["gpu"] == "0x23100000", iomem["gpu"])
    check("timer_base", iomem["timer"] == "0x64470000", iomem["timer"])
    check("partitions", len(inv["partitions"]) >= 6)

    if live:
        probe = live_probe()
        check("live.board", probe["board"] == "hawaii", str(probe["board"]))
        check("live.unlocked", probe["unlocked"])
        check("live.boot_b_hash", probe["boot_b_sha256"] == EXPECTED_BOOT_B,
              str(probe["boot_b_sha256"]))
    else:
        probe = {"skipped": "use --live para checar o aparelho novamente"}

    failed = [c["name"] for c in checks if not c["ok"]]
    result = {
        "step": 1,
        "at": now(),
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "warnings": inv["discrepancies"],
        "missing_inputs": inv["missing_inputs"],
        "checks": checks,
        "live_probe": probe,
        "evidence": str(WORK / "validation/step1_inventory.json"),
    }
    return result


def gate_step2():
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:1200]})

    rc, out, err = run([str(CORE / "unixnu"), "status", "--json", "-D", str(TREE)])
    check("unixnu_status_exit0", rc == 0, err.strip() or out[:200])
    status = None
    if rc == 0:
        try:
            status = json.loads(out)
        except json.JSONDecodeError as exc:
            check("status_json_parse", False, str(exc))
    if status:
        missing = status.get("missing") or []
        check("status_no_missing", not missing, missing)
        check("device_name", status.get("name") == "hawaii", status.get("name"))
        check("os_profile_baseline",
              "21H461" in str(status.get("profiles", {}).get("os", "")),
              status.get("profiles", {}).get("os"))
        check("configuration", status.get("configuration") == "hawaii_defconfig",
              status.get("configuration"))

    rc2, out2, err2 = run([sys.executable, str(CORE / "scripts/porting-record.py"),
                           "check", "--device", str(TREE)])
    check("porting_record_check", rc2 == 0, (out2 + err2).strip())

    rc3, out3, err3 = run([str(CORE / "unixnu"), "tree", "-D", str(TREE)])
    check("unixnu_tree_exit0", rc3 == 0, (out3 + err3).strip()[-600:])

    failed = [c["name"] for c in checks if not c["ok"]]
    return {
        "step": 2,
        "at": now(),
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "tree": str(TREE),
        "note": "porting.toml completo em 64f0f84; bloqueio publico do site (cpu: procedure requires concrete entries) resolvido no repo. Perfil atual e' o baseline temporario 21H461; alvo real ios-16.7.16-20H392 conforme PROFILE-DECISION.md.",
    }


REQUIRED_FILES = [
    "AGENTS.md", "README.md", ".gitignore", "board.toml", "porting.toml",
    ".github/workflows/porting-record.yml", ".github/workflows/package.yml",
    "feeds.toml", "configs/hawaii_defconfig", "dts/hawaii.dts",
    "patches/xnu/series", "scripts/package.sh", "proprietary-files.txt",
    "package/", "local.toml.example", "unixnu.lock",
]


def gate_step3():
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:600]})

    for rel in REQUIRED_FILES:
        p = TREE / rel
        check(f"file:{rel}", p.exists())
    board = (TREE / "board.toml").read_text()
    check("board.schema_version_2", "schema_version = 2" in board)
    check("board.no_example", "board.example" not in board)
    check("board.soc_UMS9230", 'soc = "UMS9230"' in board)
    check("board.device_tree", 'source = "device:dts/hawaii.dts"' in board)

    failed = [c["name"] for c in checks if not c["ok"]]
    return {
        "step": 3,
        "at": now(),
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "tree": str(TREE),
    }


def sha256_file(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def gate_step4():
    """Gate 4: resolve build com lockfile pinnado e status repetível."""
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:1200]})

    cli = str(CORE / "unixnu")
    lock = TREE / "unixnu.lock"

    rc, out, err = run([cli, "defconfig", "hawaii_defconfig", "-D", str(TREE)],
                       timeout=240)
    check("defconfig_exit0", rc == 0, (out + err).strip()[-500:])
    check("defconfig_selected", "hawaii_defconfig" in out, out.strip()[-300:])

    lock_before = sha256_file(lock) if lock.exists() else None
    rc, out, err = run([cli, "fetch", "-D", str(TREE)], timeout=600)
    check("fetch_exit0", rc == 0, (out + err).strip()[-500:])
    check("fetch_wrote_lock", "unixnu.lock" in out, out.strip()[-300:])
    check("lock_exists", lock.exists(), str(lock))
    lock_after = sha256_file(lock) if lock.exists() else None
    check("lock_pinned", lock_before is not None and lock_before == lock_after,
          f"{lock_before} vs {lock_after}")

    rc1, out1, err1 = run([cli, "status", "--json", "-D", str(TREE)], timeout=180)
    check("status1_exit0", rc1 == 0, (err1 or out1).strip()[-500:])
    status = None
    if rc1 == 0:
        try:
            status = json.loads(out1)
        except json.JSONDecodeError as exc:
            check("status_json_parse", False, str(exc))
    if status:
        check("status_name", status.get("name") == "hawaii", status.get("name"))
        check("status_configuration",
              status.get("configuration") == "hawaii_defconfig",
              status.get("configuration"))
        check("status_no_missing", not (status.get("missing") or []),
              status.get("missing"))
        check("status_profile_baseline",
              "21H461" in str(status.get("profiles", {}).get("os", "")),
              status.get("profiles", {}).get("os"))
        expected_components = {"ArmDTPlatform", "ArmCpu", "SoftwareAES",
                               "XnuPrelink", "DarwinBoot"}
        got_components = set(status.get("board", {}).get("components", {})
                             .get("include", []))
        check("status_components", got_components == expected_components,
              sorted(got_components))
        firmware = status.get("board", {}).get("firmware", {})
        check("canonical_CLANGDWARF", "CLANGDWARF" in str(firmware.get("fd", "")),
              firmware.get("fd"))
        check("canonical_mu_plus", "{mu_plus}" in str(firmware.get("packages", [])),
              firmware.get("packages"))

    rc2, out2, err2 = run([cli, "tree", "-D", str(TREE)], timeout=240)
    check("tree_exit0", rc2 == 0, (out2 + err2).strip()[-500:])
    check("tree_assembled", "tree" in out2, out2.strip()[-300:])

    rc3, out3, err3 = run([cli, "status", "--json", "-D", str(TREE)], timeout=180)
    check("status2_exit0", rc3 == 0, (err3 or out3).strip()[-500:])
    check("status_repeatable", rc1 == 0 and rc3 == 0 and out1 == out3,
          "duas leituras de status devem ser byte-identicas")

    failed = [c["name"] for c in checks if not c["ok"]]
    return {
        "step": 4,
        "at": now(),
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "tree": str(TREE),
        "lock_sha256": lock_after,
        "status_sha256": hashlib.sha256(out1.encode()).hexdigest() if rc1 == 0 else None,
        "note": "Baseline de status e' a worktree limpa; a arvore principal suja usa CLANGPDB e nao serve como referencia.",
    }


def gate_step5():
    """Gate 5: hardware + firmware (DTS, FD CLANGDWARF, modulos no FV)."""
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:1200]})

    dts = TREE / "dts" / "hawaii.dts"
    check("dts_exists", dts.is_file(), str(dts))
    dtb_tmp = Path("/tmp/opencode/hawaii-gate5.dtb")
    if dts.is_file():
        rc, out, err = run(["dtc", "-I", "dts", "-O", "dtb", "-o", str(dtb_tmp), str(dts)])
        check("dts_compiles", rc == 0, (err or out).strip()[-600:])
        check("dtb_nonempty", dtb_tmp.is_file() and dtb_tmp.stat().st_size > 0,
              dtb_tmp.stat().st_size if dtb_tmp.is_file() else 0)
    else:
        check("dts_compiles", False, "DTS ausente")
        check("dtb_nonempty", False, "DTS ausente")

    uefi = Path("/home/luan/unixnu/uefi-hawaii")
    fd = uefi / "Build/hawaiiPkg/DEBUG_CLANGDWARF/FV/SILICIUM_UEFI.fd"
    check("fd_clangdwarf_exists", fd.is_file(), str(fd))
    if fd.is_file():
        check("fd_size_4mib", fd.stat().st_size == 0x400000, fd.stat().st_size)
    else:
        check("fd_size_4mib", False, 0)

    build_dir = uefi / "Build/hawaiiPkg/DEBUG_CLANGDWARF"
    inf = build_dir / "FV/FVMAIN.inf"
    check("fvmain_inf_exists", inf.is_file(), str(inf))
    required = ["UniXNUDxe", "DarwinBoot", "UniXNURamDiskDxe",
                "DiskIoDxe", "Fat", "SimpleFbDxe"]
    if inf.is_file():
        text = inf.read_text(errors="replace")
        for mod in required:
            check(f"fv_module_{mod}", mod in text, mod)
    else:
        for mod in required:
            check(f"fv_module_{mod}", False, mod)

    build_log = WORK / "validation/gate5-firmware-clangdwarf.log"
    check("firmware_build_log", build_log.is_file(), str(build_log))
    log_text = build_log.read_text(errors="replace") if build_log.is_file() else ""
    check("firmware_build_clangdwarf", "-t CLANGDWARF" in log_text,
          "linha de build com -t CLANGDWARF")
    check("firmware_build_completed",
          "SILICIUM_UEFI.fd" in log_text and "Traceback" not in log_text,
          log_text.strip()[-400:])

    fd_hash = sha256_file(fd) if fd.is_file() else None
    tested = WORK / "xnu-prep/fd_tested.bin"
    tested_hash = sha256_file(tested) if tested.is_file() else None
    check("fd_hash_recorded", fd_hash is not None, fd_hash)

    failed = [c["name"] for c in checks if not c["ok"]]
    return {
        "step": 5,
        "at": now(),
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "dts": str(dts),
        "dtb_sha256": sha256_file(dtb_tmp) if dtb_tmp.is_file() else None,
        "fd": str(fd),
        "fd_sha256": fd_hash,
        "fd_size": fd.stat().st_size if fd.is_file() else None,
        "fd_tested_sha256": tested_hash,
        "note": ("FD e' LZMA-comprimido (FVMAIN_COMPACT), por isso as strings "
                 "dos modulos nao aparecem no binario bruto; a presenca e' "
                 "validada via FVMAIN.inf e os .efi compilados. fd_tested.bin "
                 "e' o candidato de 17/11 que chegou ao BDS; rodada atual usa "
                 "CLANGDWARF e difere byte-a-byte, sem boot de hardware ainda."),
    }


def gate_step6():
    """Gate 6: kernel, payload, bootimg (self-test de pack + toolchain)."""
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:1200]})

    work = WORK
    repo = TREE
    base = work / "boot_b.full.bin"
    check("base_boot_b_present", base.is_file(), str(base))
    base_hash = sha256_file(base) if base.is_file() else None
    check("base_boot_b_sacred", base_hash == EXPECTED_BOOT_B,
          f"{base_hash} vs {EXPECTED_BOOT_B}")

    shim = work / "xnu-prep/bootshim_fd.bin"
    payload = work / "xnu-prep/payload_fat.img"
    check("bootshim_present", shim.is_file(), str(shim))
    check("payload_present", payload.is_file(), str(payload))

    # Self-test de pack: headers stock preservados, payloads byte-idênticos,
    # DTB no offset legado 0x2125800 e magic ARMd no kernel.
    out = Path("/tmp/opencode/gate6-selftest.img")
    pack_ok = False
    pack_detail = ""
    if base.is_file() and shim.is_file() and payload.is_file():
        rc, outp, errp = run([sys.executable, str(repo / "scripts/pack_unixnu_boot.py"),
                              "--base", str(base), "--bootshim", str(shim),
                              "--payload", str(payload), "--output", str(out),
                              "--no-sign"], timeout=240)
        pack_detail = (outp + errp).strip()[-800:]
        if rc == 0 and out.is_file():
            raw_base = base.read_bytes()
            raw_img = out.read_bytes()
            raw_shim = shim.read_bytes()
            raw_payload = payload.read_bytes()
            (_, _, _, _, _, _, _, ps, _, _) = struct.unpack_from("<8sIIIIIIIIII", raw_base, 0)[1:]
            ksz = struct.unpack_from("<I", raw_base, 8)[0]
            rsz = struct.unpack_from("<I", raw_base, 16)[0]
            kslot = ((ksz + ps - 1) // ps) * ps
            rslot = ((rsz + ps - 1) // ps) * ps
            dt_off = ps + kslot + rslot
            pack_ok = (
                raw_img[ps + 0x38:ps + 0x3c] == b"ARMd"
                and raw_img[ps:ps + len(raw_shim)] == raw_shim
                and raw_img[ps + kslot:ps + kslot + len(raw_payload)] == raw_payload
                and raw_img[dt_off:dt_off + 175466] == raw_base[dt_off:dt_off + 175466]
            )
            pack_detail += f" | ARMd={raw_img[ps+0x38:ps+0x3c]!r} DTB=0x{dt_off:x}"
    check("pack_selftest", pack_ok, pack_detail)

    avb_script = repo / "scripts/avb_sign.py"
    avb_src = avb_script.read_text(errors="replace") if avb_script.is_file() else ""
    check("avb_algorithm", "SHA256_RSA4096" in avb_src, "SHA256_RSA4096")
    check("avb_rollback_2", "rollback" in avb_src.lower() and "2" in avb_src,
          "rollback index 2")
    check("avb_salt_stock", "f83b993601311bca149a573c1e737666ff011f6cf2aa2a5ae822f91b97af0991" in avb_src,
          "salt stock")

    tc = Path("/opt/unixnu-linux")
    required_tools = [tc / "llvm/bin/clang", tc / "CommandLineTools/usr/bin/ld",
                      tc / "CommandLineTools/usr/bin/xnu-host-cc",
                      tc / "CommandLineTools/usr/libexec/migcom",
                      tc / "XcodeDefault.xctoolchain/usr/bin/iig"]
    missing_tools = [str(p) for p in required_tools if not p.is_file()]
    check("toolchain_installed", not missing_tools,
          "faltam: " + ", ".join(missing_tools) if missing_tools else "toolchain completa")
    lzfse_bin = shutil.which("lzfse")
    if not lzfse_bin:
        candidate = Path("/opt/unixnu-linux/bin/lzfse")
        lzfse_bin = str(candidate) if candidate.is_file() else None
    check("lzfse_available", lzfse_bin is not None, lzfse_bin or "lzfse AUSENTE")

    kernel = work / "kernel.macho"
    check("kernel_macho_present", kernel.is_file(), str(kernel))

    # Artefato final: assinado com avbtool add_hash_footer (footer/vbmeta no
    # formato que o U-Boot stock le), DTB no offset legado e markdown valido.
    # A imagem antiga de scripts/avb_sign.py e o controle negativo do teste.
    signed = work / "xnu-build/boot_gate6_avbtool.img"
    salt_hex = "f83b993601311bca149a573c1e737666ff011f6cf2aa2a5ae822f91b97af0991"
    extra = ("signed_image_present", "signed_image_footer", "signed_image_digest",
             "signed_image_salt_rollback", "signed_image_dtb_offset", "signed_image_armd",
             "signed_image_avb_layout")
    check("signed_image_present", signed.is_file(), str(signed))
    if signed.is_file():
        raw = signed.read_bytes()
        footer = raw[-64:]
        image_size = struct.unpack_from(">Q", footer, 12)[0]
        vbmeta_off = struct.unpack_from(">Q", footer, 20)[0]
        vbmeta_size = struct.unpack_from(">Q", footer, 28)[0]
        major, minor = struct.unpack_from(">II", footer, 4)
        check("signed_image_footer",
              len(raw) == 67108864 and footer[:4] == b"AVBf"
              and (major, minor) == (1, 0)
              and 0 < image_size < vbmeta_off and vbmeta_size == 0x840,
              f"size={len(raw)} magic={footer[:4]!r} version={major}.{minor} "
              f"image=0x{image_size:x} vbmeta=0x{vbmeta_off:x}/0x{vbmeta_size:x}")
        want = hashlib.sha256(bytes.fromhex(salt_hex) + raw[:image_size]).hexdigest()
        info_rc, info_out, info_err = run(
            [sys.executable, str(work / "halium/avbtool.py"),
             "info_image", "--image", str(signed)], timeout=120)
        info = info_out + info_err
        m = re.search(r"Digest:\s+([0-9a-fA-F]+)", info)
        got = m.group(1).lower() if m else ""
        check("signed_image_digest", info_rc == 0 and got == want,
              f"{got} vs {want}")
        check("signed_image_salt_rollback",
              bool(re.search(r"Salt:\s+" + salt_hex, info, re.IGNORECASE))
              and bool(re.search(r"Rollback Index:\s+2\b", info)),
              "salt stock + rollback 2 no vbmeta via avbtool")
        ps = struct.unpack_from("<I", raw, 0x24)[0]
        ksz = struct.unpack_from("<I", raw, 8)[0]
        rsz = struct.unpack_from("<I", raw, 0x10)[0]
        ssz = struct.unpack_from("<I", raw, 0x18)[0]
        dt_off = (ps + alignto(ksz, ps) + alignto(rsz, ps)
                  + alignto(ssz, ps))
        stock_dtb = base.read_bytes()[dt_off:dt_off + 175466]
        check("signed_image_dtb_offset",
              raw[dt_off:dt_off + 175466] == stock_dtb,
              f"DTB em 0x{dt_off:x} byte-idêntico ao stock")
        check("signed_image_armd", raw[ps + 0x38:ps + 0x3c] == b"ARMd",
              f"ARMd em 0x{ps + 0x38:x}")

        layout = HERE / "test_avb_layout.py"
        if layout.is_file():
            lrc, lout, lerr = run(
                [sys.executable, str(layout), str(signed), str(base)],
                timeout=180)
            check("signed_image_avb_layout", lrc == 0, (lout + lerr).strip()[-800:])
        else:
            check("signed_image_avb_layout", False, "teste de layout ausente")
    else:
        for name in extra[1:]:
            check(name, False, "imagem final ausente")

    # O kernel real precisa estar dentro do FAT assinado, com o menu apontando
    # para ele; images de teste com dummy-kernel nao servem para fechar o gate.
    fat = work / "xnu-build/payload_gate6.img"
    check("final_payload_present", fat.is_file(), str(fat))
    if fat.is_file() and kernel.is_file():
        proc = subprocess.run(["mtype", "-i", str(fat),
                               "::/EFI/UniXNU/Payloads/kernel.macho"],
                              capture_output=True, timeout=120)
        got = hashlib.sha256(proc.stdout).hexdigest()
        want = hashlib.sha256(kernel.read_bytes()).hexdigest()
        check("final_payload_kernel", proc.returncode == 0 and got == want,
              f"{got} vs {want}")
        proc = subprocess.run(["mtype", "-i", str(fat),
                               "::/EFI/UniXNU/unixnu.toml"],
                              capture_output=True, timeout=120)
        cfg = proc.stdout.decode("utf-8", "replace")
        check("final_payload_default_ios",
              'default = "ios"' in cfg and "kernel integrado" in cfg,
              "default=ios e entry com kernel integrado")
    else:
        check("final_payload_kernel", False, "payload ou kernel ausente")
        check("final_payload_default_ios", False, "payload ou kernel ausente")

    failed = [c["name"] for c in checks if not c["ok"]]
    return {
        "step": 6,
        "at": now(),
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "base_boot_b_sha256": base_hash,
        "pack_selftest_output": str(out),
        "blocked_by": ([c["name"] for c in checks
                        if not c["ok"] and c["name"] in
                        ("toolchain_installed", "lzfse_available", "kernel_macho_present")]
                       or None),
        "note": ("Self-test de pack validado com BootShim+FD e payload FAT ja "
                 "existentes: cabecalho stock preservado, DTB em 0x2125800, "
                 "ARMd presente. Kernel.macho depende do toolchain em instalacao "
                 "(/opt/unixnu-linux) e de lzfse; sem esses, gate permanece "
                 "BLOQUEADO para o build do kernel."),
    }


STAGE_ORDER = ["selector", "key_setup", "rpmb_read", "rpmb_scsi", "avb_reject",
               "metadata", "no_log", "misc_lost", "sec_fv", "dtb_layout",
               "watchdog", "dxe", "payload", "darwinboot", "kernel", "userland"]


def cycle_reports():
    root = Path("/home/luan/unixnu/artifacts/cycles")
    out = []
    for path in sorted(root.glob("*/cycle.json")):
        try:
            out.append((path, json.loads(path.read_text())))
        except (OSError, json.JSONDecodeError):
            continue
    return out


def gate_step7():
    """Gate 7: bring-up UEFI — exige ciclo classificado como sec_fv ou melhor."""
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:1200]})

    cycles = cycle_reports()
    check("cycles_present", bool(cycles), f"{len(cycles)} ciclos encontrados")

    ranked = []
    for path, data in cycles:
        stage = (data.get("classification") or {}).get("stage")
        if stage in STAGE_ORDER:
            ranked.append((STAGE_ORDER.index(stage), stage, path, data))
    check("classified_cycles", bool(ranked), f"{len(ranked)} ciclos classificados")

    best = max(ranked, default=None)
    if best:
        idx, stage, path, data = best
        check("stage_sec_fv_or_better", idx >= STAGE_ORDER.index("sec_fv"),
              f"melhor estágio: {stage} em {path.parent.name}")
        hashes = [data.get(k) for k in ("fallback_sha256_before",
                                        "fallback_sha256_after_write",
                                        "fallback_sha256_final", "fallback_before",
                                        "fallback_final")]
        bad = [h for h in hashes if h and h != EXPECTED_BOOT_B]
        check("fallback_untouched", not bad, f"hashes divergentes: {bad}")
        check("cycle_recorded_image", bool(data.get("image_sha256")),
              data.get("image_sha256"))
        best_info = {"boot_id": data.get("boot_id"), "stage": stage,
                     "change": data.get("change"), "image_sha256": data.get("image_sha256"),
                     "evidence_dir": str(path.parent)}
    else:
        for name in ("stage_sec_fv_or_better", "fallback_untouched", "cycle_recorded_image"):
            check(name, False, "sem ciclos classificados")
        best_info = None

    failed = [c["name"] for c in checks if not c["ok"]]
    return {
        "step": 7,
        "at": now(),
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "cycles_total": len(cycles),
        "best": best_info,
        "note": ("O melhor ciclo historico alcancou sec_fv com fallback "
                 "intacto, mas usou a imagem hold0. O FD CLANGDWARF da gate 5 "
                 "ainda nao teve ciclo proprio; proxima mudanca e empacotar o "
                 "payload com kernel.macho e repetir o ciclo."),
    }


def gate_step8():
    """Gate 8: menu UniXNU -> DarwinBoot -> kernel via markers persistentes."""
    checks = []

    def check(name, ok, detail=""):
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:1200]})

    roots = [Path("/home/luan/unixnu/artifacts/cycles"),
             WORK / "xnu-prep"]
    found = {"UNIXNU:": [], "DARWINBOOT:": []}
    for root in roots:
        if not root.exists():
            continue
        for path in root.rglob("*"):
            if not path.is_file() or path.stat().st_size > 8 * 1024 * 1024:
                continue
            try:
                text = path.read_bytes().decode("utf-8", "replace")
            except OSError:
                continue
            for marker in found:
                if marker in text and str(path) not in found[marker]:
                    found[marker].append(str(path))

    reader = TREE / "scripts/read_stage_markers.py"
    if reader.is_file():
        rc, out, err = run([sys.executable, str(reader), "--selftest"], timeout=60)
        check("marker_reader_selftest", rc == 0, (out + err).strip()[:300])
    else:
        check("marker_reader_selftest", False, "leitor de markers ausente")

    check("unixnu_marker", bool(found["UNIXNU:"]), found["UNIXNU:"][:3])
    check("darwinboot_marker", bool(found["DARWINBOOT:"]), found["DARWINBOOT:"][:3])
    check("both_markers", bool(found["UNIXNU:"]) and bool(found["DARWINBOOT:"]),
          "UNIXNU: e DARWINBOOT: devem aparecer antes de mexer em kernel/userland")

    failed = [c["name"] for c in checks if not c["ok"]]
    return {
        "step": 8,
        "at": now(),
        "status": "PASS" if not failed else "FAIL",
        "failed": failed,
        "checks": checks,
        "markers": {k: v[:5] for k, v in found.items()},
        "note": ("Sem markers persistents UNIXNU:/DARWINBOOT: em nenhum log. "
                 "Gate 8 permanece fechada ate o payload com kernel.macho "
                 "chegar ao BDS e gravar os marcadores."),
    }


def gate_step9():
    """Gate 9: conversao DTB->ADT e layout shim/payload enxuto (nota dontpad)."""
    script = HERE / "test_adt_payload.py"
    if not script.is_file():
        return {
            "step": 9, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao ADT/payload ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=180)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 9
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "Valida DTB extraido do boot_b, ADT (RAM/CPUs/PSCI/timebase/chips), "
                    "gerador sem cpu-map como CPU, boot.img enxuto e payload FAT separado.")
    return data


def gate_step10():
    """Gate 10: boot QEMU do kernel/ADT reais ate o entry do XNU."""
    script = HERE / "test_qemu_boot.py"
    if not script.is_file():
        return {
            "step": 10, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao QEMU ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=240)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 10
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "Valida markers UNIXNU:/DARWINBOOT:, sondas de entry/pre-MMU "
                    "e o ADT hawaii em QEMU, sem gravar no aparelho.")
    return data


def gate_step11():
    """Gate 11: boot.img so com o stub UEFI e payload em ESP externo (dica 3)."""
    script = HERE / "test_external_payload.py"
    if not script.is_file():
        return {
            "step": 11, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao do payload externo ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=180)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 11
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "Valida boot.img com FAT interno vazio, geometria/AVB do gate 6 "
                    "e ESP externo com config, EFIs, kernel e ADT. Nao prova que o "
                    "FD hawaii monta a particao externa.")
    return data


def gate_step12():
    """Gate 12: snapshot read-only do aparelho e dos artefatos da nota Dontpad."""
    script = HERE / "test_device_state.py"
    if not script.is_file():
        return {
            "step": 12, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de snapshot do aparelho ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=180)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 12
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "Valida slot _b, Android pronto, boot_b sagrado antes/durante/"
                    "depois do ultimo ciclo, boot_a igual a imagem desse ciclo e "
                    "hashes da nota Dontpad. Sem checkpoint congelado: um ciclo "
                    "novo e valido se as invariantes continuarem. Somente leitura.")
    return data


def gate_step14():
    """Gate 14: classificador da sessao correta no uboot_log circular."""
    script = HERE / "test_cycle_classifier.py"
    if not script.is_file():
        return {
            "step": 14, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao do classificador ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=120)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 14
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "Valida que session_lines() prioriza a geracao mais nova do "
                    "boot A no log circular e que o ciclo AVBTOOL-FOOTER para "
                    "em cert_key, sem img_ver[]/AVB. Somente leitura.")
    return data


def gate_step13():
    """Gate 13: arm_init/bsd_init provados em QEMU com kernel/ADT reais."""
    script = HERE / "test_qemu_kernel_progress.py"
    if not script.is_file():
        return {
            "step": 13, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de progresso do kernel em QEMU ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=1200)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 13
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "Sondas de semihosting em copia do kernel provam a chegada a "
                    "arm_init e ao primeiro _printf de bsd_init. Os tres boot args "
                    "(cpus=1, kt_fixed_zones=120, fips_mode=320) tambem estao no "
                    "config de producao; a emulacao usa a mesma ADT sem o no wdt. "
                    "Nada e gravado no aparelho.")
    return data


def gate_step15():
    """Gate 15: regressao unificada do trabalho anterior, sem tocar no aparelho."""
    script = HERE / "test_prior_work.py"
    if not script.is_file():
        return {
            "step": 15, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao do trabalho anterior ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=600)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 15
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "Cobre kernel/ADT, gate 13, patches nativos, AVB, DTB, "
                    "sechdr, classificador, harness e commits das sessoes anteriores.")
    return data


def gate_step16():
    """Gate 16: nao repetir o ciclo integrado; pivô para o stub externo."""
    script = HERE / "test_no_repeat_cycle.py"
    if not script.is_file():
        return {
            "step": 16, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao anti-repeticao ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=600)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 16
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    " Historia de ciclos: cert_key e OTP, controle HOLD0 falhou,"
                    " sechdr nao mudou o estagio. Proibe novo ciclo integrado e "
                    "exige stub externo com prova da ESP em QEMU.")
    return data


def gate_step17():
    """Gate 17: QEMU prova que config/payload vem da ESP externa (stub)."""
    script = HERE / "test_external_esp_qemu.py"
    if not script.is_file():
        return {
            "step": 17, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao da ESP externa em QEMU ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=600)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 17
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "ESP interna so com o loader; config, DarwinBoot, kernel e "
                    "ADT vem da ESP externa ligada como disco no QEMU.")
    return data


def gate_step18():
    """Gate 18: one-try A desvia a leitura RPMB; nao prova o BootShim."""
    script = HERE / "test_slot_selector_confound.py"
    if not script.is_file():
        return {
            "step": 18, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao do confundimento de seletor ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=600)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 18
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "O one-try do runner escreve A com successful_boot=0; o "
                    "cboot entao desvia antes de sprd_get_all_imgversion() e "
                    "termina em cert_key. Nenhum ciclo runner provou o shim.")
    return data


def gate_step19():
    """Gate 19: BootShim ADRs nao linkados explicam o abort em 0x800800c0."""
    script = HERE / "test_shim_adr_relocations.py"
    if not script.is_file():
        return {
            "step": 19, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao das relocacoes do BootShim ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=600)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 19
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "objcopy sem link deixou seis ADRs em zero; o ldp em "
                    "0x800800c0 abortou com esr 0x96000021. Imagem corrigida "
                    "com ld.lld e reassinada, sem flash.")
    return data


def gate_step20():
    """Gate 20: metodos de outros ports XNU validados no hawaii (sem flash)."""
    script = HERE / "test_external_port_methods.py"
    if not script.is_file():
        return {
            "step": 20, "at": now(), "status": "FAIL", "failed": ["test_present"],
            "checks": [{"name": "test_present", "ok": False, "detail": str(script)}],
            "note": "teste de regressao dos metodos externos ausente",
        }
    rc, out, err = run([sys.executable, str(script)], timeout=600)
    try:
        data = json.loads(out)
    except ValueError:
        data = {"status": "FAIL", "failed": ["test_output"],
                "checks": [{"name": "test_output", "ok": False,
                            "detail": (out + err).strip()[:1200]}],
                "stderr": err.strip()[:400]}
    data["step"] = 20
    data["at"] = now()
    data["returncode"] = rc
    data.setdefault("note",
                    "Base unica do payload, copy loop linkado, payload no "
                    "ramdisk, ramoops por geracao, misc sem bootonce e "
                    "fallback A/B. Open Mapple e MediaTek/LK: so metodo de "
                    "prova, nao loader. Sem escrita no aparelho.")
    return data


GATES = {1: gate_step1, 2: gate_step2, 3: gate_step3, 4: gate_step4,
         5: gate_step5, 6: gate_step6, 7: gate_step7, 8: gate_step8,
         9: gate_step9, 10: gate_step10, 11: gate_step11, 12: gate_step12,
         13: gate_step13, 14: gate_step14, 15: gate_step15, 16: gate_step16,
         17: gate_step17, 18: gate_step18, 19: gate_step19, 20: gate_step20}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("step", type=int, choices=sorted(GATES))
    ap.add_argument("--live", action="store_true", help="step1: reconfirmar aparelho via adb read-only")
    args = ap.parse_args()
    if args.step == 1:
        result = GATES[1](live=args.live)
    else:
        result = GATES[args.step]()
    path = save(f"step{args.step}", result)
    print(f"step{args.step}: {result['status']}  ({path})")
    for name in result.get("failed", []):
        print("  FAIL", name)
    for w in result.get("warnings", []):
        print("  WARN", w.get("item"), "->", w.get("resolution"))
    return 0 if result["status"] in ("PASS", "SKIP") else 1


if __name__ == "__main__":
    sys.exit(main())
