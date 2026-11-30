#!/usr/bin/env python3
"""Read persistent stage markers from a raw boot log or ramoops dump.

The board has no working UART key input, so a boot cycle can only be ranked
from the circular log it leaves behind.  Two markers gate the handoff to XNU:

    UNIXNU:<text>       UniXNUDxe registered and started the boot menu
    DARWINBOOT:<text>   DarwinBoot selected the XNU entry and called ExitBootServices

Neither marker is proof of a kernel boot; both are required before touching
kernel or userland.  The reader is deliberately binary-safe: the log is a
circular buffer with stale slots and NUL padding.

Usage:
    python3 scripts/read_stage_markers.py DUMP [--json] [--strict]
    python3 scripts/read_stage_markers.py --selftest
"""

import argparse
import json
import re
import sys

MARKERS = ("UNIXNU:", "DARWINBOOT:")
PATTERN = re.compile(rb"(UNIXNU:|DARWINBOOT:)[^\x00\r\n]{0,200}")

NEXT_ACTIONS = {
    False: "Sem marker persistente: o boot parou antes do BDS. Nao mexer em kernel/userland.",
    "UNIXNU:": "Menu UniXNU alcancado; falta DARWINBOOT: (selecao da entry XNU).",
    "DARWINBOOT:": "DarwinBoot alcancado; verificar o kernel e o userland.",
}


def read_markers(data):
    """Return {marker: [unique payload strings]} in order of first appearance."""
    found = {marker: [] for marker in MARKERS}
    for match in PATTERN.finditer(data):
        marker = match.group(1).decode("ascii")
        text = match.group(0).decode("utf-8", "replace").strip()
        if text not in found[marker]:
            found[marker].append(text)
    return found


def report(data):
    found = read_markers(data)
    highest = "DARWINBOOT:" if found["DARWINBOOT:"] else (
        "UNIXNU:" if found["UNIXNU:"] else False)
    return {
        "markers": found,
        "unixnu_marker": bool(found["UNIXNU:"]),
        "darwinboot_marker": bool(found["DARWINBOOT:"]),
        "both_markers": all(found[m] for m in MARKERS),
        "stage": highest,
        "next_action": NEXT_ACTIONS[highest],
    }


def selftest():
    blob = (b"\x00" * 16 + b"noise UNIXNU: menu ready\x00\x00" +
            b"stale DARWINBOOT: entry ios\x00" + b"\xff" * 8)
    result = report(blob)
    assert result["unixnu_marker"], result
    assert result["darwinboot_marker"], result
    assert result["both_markers"], result
    assert result["stage"] == "DARWINBOOT:", result
    empty = report(b"\x00" * 64 + b"no markers here")
    assert not empty["both_markers"], empty
    assert empty["stage"] is False, empty
    only_menu = report(b"UNIXNU: menu only")
    assert only_menu["unixnu_marker"] and not only_menu["darwinboot_marker"]
    assert only_menu["stage"] == "UNIXNU:", only_menu
    print("selftest OK")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("dump", nargs="?", help="raw log or ramoops dump")
    ap.add_argument("--json", action="store_true", help="print machine-readable JSON")
    ap.add_argument("--strict", action="store_true", help="exit 1 unless both markers exist")
    ap.add_argument("--selftest", action="store_true", help="run built-in regression test")
    args = ap.parse_args()

    if args.selftest:
        selftest()
        return 0
    if not args.dump:
        ap.error("DUMP is required unless --selftest is given")
    with open(args.dump, "rb") as stream:
        result = report(stream.read())
    if args.json:
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        for marker in MARKERS:
            for text in result["markers"][marker]:
                print(text)
        print(f"stage: {result['stage']}")
        print(result["next_action"])
    return 0 if not args.strict or result["both_markers"] else 1


if __name__ == "__main__":
    sys.exit(main())
