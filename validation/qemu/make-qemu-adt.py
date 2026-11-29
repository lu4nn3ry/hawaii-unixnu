#!/usr/bin/env python3
"""Derive the emulation-only ADT from the production hawaii ADT.

QEMU `virt` has no Unisoc watchdog at the hawaii GIC base.  IOKit otherwise
faults in IODTGetICellCounts while resolving the `wdt` interrupt.  Drop only
that node from a COPY; the production ADT and the device payload are never
modified.  The resulting blob is used by the gate-13 QEMU probes only.
"""
from __future__ import annotations

import importlib.util
import os
import struct
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[2]
UNIXNU = Path(os.environ.get("UNIXNU_ROOT", str(WORK.parents[2] / "UniXNU"))).resolve()
PARSER = UNIXNU / "local-tools/adt-chosen.py"
SRC = Path(os.environ.get("HAWAII_ADT_PRODUCTION", str(WORK / "adt/hawaii.adt")))


def load_parser():
    spec = importlib.util.spec_from_file_location("adt_chosen", PARSER)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def serialize(props, nodes) -> bytes:
    out = bytearray(struct.pack("<II", len(props), len(nodes)))
    for name, value, _ in props:
        raw = name.encode()[:32].ljust(32, b"\0")
        out += struct.pack("<32sI", raw, len(value)) + value
        out += b"\0" * (-len(value) % 4)
    for child in nodes:
        out += serialize(*child)
    return bytes(out)


def is_wdt(node) -> bool:
    return dict((n, v) for n, v, _ in node[0]).get("name", b"").rstrip(b"\0") == b"wdt"


def main() -> int:
    src = Path(sys.argv[1]) if len(sys.argv) > 1 else SRC
    dst = Path(sys.argv[2]) if len(sys.argv) > 2 else Path("/tmp/opencode/hawaii-qemu.adt")
    raw = src.read_bytes()
    mod = load_parser()
    root, end = mod.read_node(raw, 0)
    if end != len(raw):
        print(f"ADT trailing bytes: {end} != {len(raw)}", file=sys.stderr)
        return 1

    def visit(props, nodes, path=""):
        d = dict((n, v) for n, v, _ in props)
        name = d.get("name", b"?").rstrip(b"\0").decode(errors="replace")
        here = path + "/" + name
        kids = [visit(*child, here) for child in nodes]
        if here == "/device-tree/arm-io":
            kids = [kid for kid in kids if not is_wdt(kid)]
        return props, kids

    blob = serialize(*visit(*root))
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(blob)
    print(f"wrote {dst} ({len(blob)} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
