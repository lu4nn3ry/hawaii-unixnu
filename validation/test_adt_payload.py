#!/usr/bin/env python3
"""Regressao da missao dontpad: conversao DTB->ADT e layout shim/payload enxuto.

Cobre as tres recomendacoes da nota `dontpad.com/hawaii-unixnu` verificaveis
sem gravar no aparelho:

1. DTB -> ADT correto (RAM, CPUs, PSCI, timebase, chips) -- a conversao que o
   XNU exige e que o U-Boot nao fornece.
2. O gerador de ADT nao confunde `cpu-map` (filho nao-cpu) com CPUs reais.
3. O boot.img mantem kernel-size enxuto (shim UEFI + FD), DTB no offset stock
   e o payload pesado separado no FAT/ramdisk.

Uso:
  python3 test_adt_payload.py [WORK_DIR]

Sai 0 se todos os checks passarem, 1 caso contrario. Imprime JSON com os
checks. Integrado como gate 9 em validate.py, portanto entra na regressao
completa de `run_regression.py`.
"""

from __future__ import annotations

import hashlib
import importlib.util
import json
import struct
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def detect_work() -> Path:
    """Artefatos vivem em .local/work, o codigo pode estar no worktree do git."""
    explicit = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None
    candidates = [explicit, HERE.parent,
                  Path("/home/luan/unixnu/hawaii-unixnu/.local/work")]
    for candidate in candidates:
        if candidate and (candidate / "adt/hawaii.adt").is_file():
            return candidate
    return explicit or HERE.parent


WORK = detect_work()
ADT = WORK / "adt/hawaii.adt"
DTB = WORK / "adt/hawaii.dtb"
BOARD = WORK / "adt/board-hawaii-dtb.toml"
REFERENCE = WORK / "boot_b.full.bin"
UNSIGNED = WORK / "xnu-build/boot_gate6_unsigned.img"
PAYLOAD = WORK / "xnu-build/payload_gate6.img"
KERNEL = Path("/home/luan/unixnu/UniXNU/out/hawaii/ipados-17.7.11-21H461/kernel.macho")
ADT_CHOSEN = Path("/home/luan/unixnu/UniXNU/local-tools/adt-chosen.py")

DTB_OFFSET = 0x2125840
DTB_LEN = 175402
EXPECTED_KERNEL_SIZE = 4198400
EXPECTED_DT_OFF = 0x2125800
EXPECTED_MEM_BASE = 0x80000000
EXPECTED_MEM_SIZE = 0x200000000
EXPECTED_TIMEBASE = 19200000
EXPECTED_UNIQUE_CHIP_ID = 0x0080423209
EXPECTED_CHIP_ID = 0x9230


def load_adt_reader():
    spec = importlib.util.spec_from_file_location("adt_chosen", ADT_CHOSEN)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def u32(value: bytes) -> int:
    return struct.unpack("<I", value)[0] if len(value) >= 4 else 0


def u64(value: bytes) -> int:
    return struct.unpack("<Q", value)[0] if len(value) >= 8 else 0


def children_by_name(reader, blob: bytes):
    """Retorna (root_props, {name: (props_dict, children_list)}, end)."""
    (root_props, root_children), end = reader.read_node(blob, 0)
    named = child_map(root_children)
    return {name: value for name, value, _ in root_props}, named, end


def child_map(children):
    named = {}
    for props, kids in children:
        data = {name: value for name, value, _ in props}
        name = data.get("name", b"").rstrip(b"\0").decode("ascii", "replace")
        named[name] = (data, kids)
    return named


def has_forbidden_property(children) -> bool:
    """Repo rule: never emit cluster-type or virtual-timer-intid."""
    forbidden = {"cluster-type", "virtual-timer-intid"}
    for props, kids in children:
        names = props.keys() if isinstance(props, dict) else [name for name, _v, _o in props]
        if any(name in forbidden for name in names):
            return True
        if has_forbidden_property(kids):
            return True
    return False


def main() -> int:
    checks = []

    def check(name: str, ok: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(ok), "detail": str(detail)[:400]})

    reader = load_adt_reader()

    # --- DTB bruto extraido do boot_b ------------------------------------
    dtb = DTB.read_bytes() if DTB.is_file() else b""
    check("dtb_present", bool(dtb), str(DTB))
    if dtb:
        check("dtb_magic", dtb[:4] == b"\xd0\x0d\xfe\xed", dtb[:8].hex(" "))
        total = struct.unpack_from(">I", dtb, 4)[0] if len(dtb) >= 8 else 0
        check("dtb_totalsize", total == len(dtb) == DTB_LEN,
              f"header=0x{total:x} file={len(dtb)} expected={DTB_LEN}")
        ref = REFERENCE.read_bytes() if REFERENCE.is_file() else b""
        want = ref[DTB_OFFSET:DTB_OFFSET + DTB_LEN]
        check("dtb_matches_boot_b", want == dtb,
              f"slice @0x{DTB_OFFSET:x} ({len(want)}B)")
        check("dtb_has_dram_node", b"memory@80000000" in dtb, "memory@80000000")
        check("dtb_has_psci", b"arm,psci-0.2" in dtb, "psci compat 0.2")
        check("dtb_cpu_topology",
              dtb.count(b"arm,cortex-a55") == 6 and dtb.count(b"arm,cortex-a75") == 2,
              "6x cortex-a55 + 2x cortex-a75")

    # --- ADT gerado ------------------------------------------------------
    adt = ADT.read_bytes() if ADT.is_file() else b""
    check("adt_present", bool(adt), str(ADT))
    if adt:
        try:
            root_props, named, end = children_by_name(reader, adt)
            check("adt_parses_whole", end == len(adt), f"end={end} len={len(adt)}")
        except Exception as exc:  # noqa: BLE001
            check("adt_parses_whole", False, repr(exc))
            root_props, named = {}, {}
        compat = root_props.get("compatible", b"").rstrip(b"\0").split(b"\0")
        check("adt_board_identity",
              b"J120AP" in compat and b"sprd,ums9230" in compat,
              ",".join(c.decode("ascii", "replace") for c in compat))

        chosen = named.get("chosen", ({}, []))[0]
        check("adt_chosen_window",
              u64(chosen.get("darwinboot-memory-size", b"")) == 0x10000000,
              hex(u64(chosen.get("darwinboot-memory-size", b""))))
        check("adt_dram_matches_dtb",
              u64(chosen.get("dram-base", b"")) == EXPECTED_MEM_BASE
              and u64(chosen.get("dram-size", b"")) == EXPECTED_MEM_SIZE,
              f"base={hex(u64(chosen.get('dram-base', b'')))} "
              f"size={hex(u64(chosen.get('dram-size', b'')))}")
        check("adt_unique_chip_id",
              u64(chosen.get("unique-chip-id", b"")) == EXPECTED_UNIQUE_CHIP_ID,
              hex(u64(chosen.get("unique-chip-id", b""))))
        check("adt_chip_id",
              u32(chosen.get("chip-id", b"")) == EXPECTED_CHIP_ID,
              hex(u32(chosen.get("chip-id", b""))))

        cpu_children = named.get("cpus", ({}, []))[1]
        check("adt_cpu_count", len(cpu_children) == 8, f"{len(cpu_children)} cpus")
        regs, timebases, compats, states = [], [], [], []
        for props, _kids in cpu_children:
            d = {n: v for n, v, _ in props}
            regs.append(u32(d.get("reg", b"")))
            tb = d.get("timebase-frequency", b"")
            timebases.append(u32(tb) if len(tb) == 4 else None)
            compats.append(d.get("compatible", b"").rstrip(b"\0"))
            states.append(d.get("state", b""))
        check("adt_cpu_regs", regs == [i * 0x100 for i in range(8)],
              str([hex(r) for r in regs]))
        check("adt_cpu_timebase", all(t == EXPECTED_TIMEBASE for t in timebases),
              str(timebases))
        check("adt_cpu_compat",
              compats.count(b"arm,cortex-a55") == 6
              and compats.count(b"arm,cortex-a75") == 2,
              f"a55={compats.count(b'arm,cortex-a55')} "
              f"a75={compats.count(b'arm,cortex-a75')}")
        check("adt_cpu_state",
              states[:1] == [b"running\0"]
              and all(s == b"waiting\0" for s in states[1:]),
              f"cpu0={states[0]!r} others={set(states[1:])!r}" if states else "-")

        psci = named.get("psci", ({}, []))[0]
        check("adt_psci_smc",
              b"arm,psci-0.2" in psci.get("compatible", b"")
              and psci.get("method", b"").rstrip(b"\0") == b"smc",
              f"compat={psci.get('compatible', b'')!r} "
              f"method={psci.get('method', b'')!r}")

        # --- hardware nodes the real kernel looks up ----------------------
        # `strings kernel.macho` contains `/arm-io/intc` and `/arm-io/wdt`.
        arm_props, arm_children = named.get("arm-io", ({}, []))
        arm_nodes = child_map(arm_children)
        intc = arm_nodes.get("intc", ({}, []))[0]
        wdt = arm_nodes.get("wdt", ({}, []))[0]
        check("adt_intc_gic_v3",
              b"arm,gic-v3" in intc.get("compatible", b"")
              and "interrupt-controller" in intc
              and u32(intc.get("#interrupt-cells", b"")) == 3,
              f"compatible={intc.get('compatible', b'')!r} "
              f"cells={u32(intc.get('#interrupt-cells', b''))}")
        intc_regs = struct.unpack(f"<{len(intc.get('reg', b'')) // 8}Q",
                                  intc.get("reg", b"")) if intc.get("reg") else ()
        check("adt_intc_gic_registers",
              intc_regs == (0, 0x20000, 0x40000, 0x100000),
              str([hex(value) for value in intc_regs]))
        check("adt_wdt_present",
              b"sprd,wdt-r2p0-fiq" in wdt.get("compatible", b""),
              f"compatible={wdt.get('compatible', b'')!r}")
        wdt_regs = struct.unpack("<QQ", wdt["reg"]) if len(wdt.get("reg", b"")) == 16 else ()
        check("adt_wdt_register",
              wdt_regs == (0x544E0000, 0x10000),
              str([hex(value) for value in wdt_regs]))
        check("adt_wdt_interrupt_parent",
              u32(wdt.get("interrupt-parent", b"")) == 1,
              hex(u32(wdt.get("interrupt-parent", b""))))
        arm_ranges = struct.unpack("<3Q", arm_props["ranges"]) if len(arm_props.get("ranges", b"")) == 24 else ()
        check("adt_arm_io_window",
              bool(arm_ranges) and arm_ranges[1] == 0x10000000
              and arm_ranges[2] > 0x544E0000,
              str([hex(value) for value in arm_ranges]))
        check("adt_no_forbidden_props",
              not has_forbidden_property(list(named.values())),
              "no cluster-type / virtual-timer-intid")

    # --- gerador: patch versionado + regeneracao deterministica ----------
    # O checkout do UniXNU e re-materializado por `unixnu tree/fetch` (gates
    # 2/4), entao checar o arquivo do upstream e fragil. O fix vive aqui.
    gen = (HERE / "patches/unixnu/devicetree.py")
    gen_text = gen.read_text() if gen.is_file() else ""
    check("generator_patch_versioned",
          "entry.strings('device_type') != ['cpu']" in gen_text,
          "patches/unixnu/devicetree.py: skip cpu-map children")
    regen = HERE / "regen_adt.py"
    if regen.is_file():
        proc = subprocess.run([sys.executable, str(regen)],
                              capture_output=True, text=True, timeout=300)
        check("adt_reproducible", proc.returncode == 0,
              (proc.stdout + proc.stderr).strip().splitlines()[-2:])
        regen_text = regen.read_text()
        check("regen_exports_hw_nodes",
              'unixnu,adt-name = \\"intc\\"' in regen_text
              and 'unixnu,adt-name = \\"wdt\\"' in regen_text,
              "/arm-io/intc and /arm-io/wdt injected from stock DTB")
    else:
        check("adt_reproducible", False, "regen_adt.py ausente")
        check("regen_exports_hw_nodes", False, "regen_adt.py ausente")

    board = BOARD.read_text() if BOARD.is_file() else ""
    check("board_toml_params",
          'dram_size = "0x200000000"' in board
          and 'chip_id = "0x9230"' in board
          and 'root_match_volume_uuid = "11111111-2222-3333-4444-555555555555"' in board,
          "dram/chip_id/uuid corrigidos no board gerado")

    # --- boot.img enxuto + payload separado ------------------------------
    unsigned = UNSIGNED.read_bytes() if UNSIGNED.is_file() else b""
    if unsigned:
        ksz = struct.unpack_from("<I", unsigned, 8)[0]
        rsz = struct.unpack_from("<I", unsigned, 0x10)[0]
        page = struct.unpack_from("<I", unsigned, 0x24)[0]

        def align(value: int) -> int:
            return ((value + page - 1) // page) * page

        dt_off = page + align(ksz) + align(rsz)
        check("bootimg_lean_shim", ksz == EXPECTED_KERNEL_SIZE,
              f"kernel_size={ksz} (shim+FD, esperado {EXPECTED_KERNEL_SIZE})")
        check("bootimg_dtb_offset", dt_off == EXPECTED_DT_OFF,
              f"dt_off=0x{dt_off:x} esperado=0x{EXPECTED_DT_OFF:x}")
    else:
        check("bootimg_lean_shim", False, "imagem unsigned ausente")
        check("bootimg_dtb_offset", False, "imagem unsigned ausente")

    if PAYLOAD.is_file():
        listing = subprocess.run(["mdir", "-s", "-i", str(PAYLOAD), "::"],
                                 capture_output=True, text=True, timeout=60)
        tree = listing.stdout
        check("payload_has_kernel", "kernel.macho" in tree, "kernel.macho no FAT")
        check("payload_has_toml", "unixnu.toml" in tree, "unixnu.toml no FAT")
        cfg = subprocess.run(["mtype", "-i", str(PAYLOAD), "::/EFI/UniXNU/unixnu.toml"],
                             capture_output=True, timeout=60)
        check("payload_default_ios",
              'default = "ios"' in cfg.stdout.decode("utf-8", "replace"),
              "menu default=ios")
        if KERNEL.is_file():
            km = subprocess.run(["mtype", "-i", str(PAYLOAD),
                                 "::/EFI/UniXNU/Payloads/kernel.macho"],
                                capture_output=True, timeout=120)
            got = hashlib.sha256(km.stdout).hexdigest()
            want = hashlib.sha256(KERNEL.read_bytes()).hexdigest()
            check("payload_kernel_hash", got == want,
                  f"{got[:16]} vs {want[:16]}")
    else:
        for name in ("payload_has_kernel", "payload_has_toml", "payload_default_ios"):
            check(name, False, "payload FAT ausente")

    failed = [c["name"] for c in checks if not c["ok"]]
    result = {
        "status": "PASS" if not failed else "FAIL",
        "checks": checks,
        "failed": failed,
        "artifacts": {
            "dtb": str(DTB),
            "adt": str(ADT),
            "adt_bytes": len(adt),
            "unsigned": str(UNSIGNED),
            "payload": str(PAYLOAD),
        },
    }
    print(json.dumps(result, indent=2, ensure_ascii=False))
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
