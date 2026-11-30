#!/usr/bin/env python3
"""Relink BootShim.o before objcopy so ADR relocations are resolved.

`clang -c BootShim.S` leaves six R_AARCH64_ADR_PREL_LO21 relocations
(_Payload / _Head) in the relocatable object.  Running `llvm-objcopy
-O binary` on that object does not apply relocations: every ADR stays
encoded as `adr xN, #0` and points at its own PC.  On hardware this makes
`adr x4, _Payload` return 0x8008009c, so the first `ldp` faults with
ESR 0x96000021 (alignment) and ELR 0x800800c0.

Link first, then extract the binary.  The section layout and length do not
change: only the six instruction words are filled in.
"""
from __future__ import annotations

import argparse
import hashlib
import pathlib
import subprocess
import sys
import tempfile


def run(argv: list[str]) -> None:
    print("+", " ".join(str(a) for a in argv), flush=True)
    subprocess.run([str(a) for a in argv], check=True,
                   stdout=subprocess.DEVNULL)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--object", type=pathlib.Path, required=True,
                    help="BootShim.o produced by clang -c")
    ap.add_argument("--output", type=pathlib.Path, required=True,
                    help="resolved raw shim binary")
    ap.add_argument("--text", default="0x80080000",
                    help="link address (only relative ADR offsets matter)")
    ap.add_argument("--expect-size", type=int, default=0,
                    help="fail if the resolved binary has another size")
    args = ap.parse_args()
    if not args.object.is_file():
        ap.error(f"object not found: {args.object}")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="bootshim-relink-") as tmp:
        elf = pathlib.Path(tmp) / "bootshim.elf"
        run(["ld.lld", "-Ttext=" + args.text, "-o", elf, args.object])
        run(["llvm-objcopy", "-O", "binary", elf, args.output])

    data = args.output.read_bytes()
    if args.expect_size and len(data) != args.expect_size:
        print(f"ERRO: tamanho {len(data)} != {args.expect_size:#x}", file=sys.stderr)
        return 1
    print(f"{args.output}: {len(data)} bytes "
          f"sha256={hashlib.sha256(data).hexdigest()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
