# Persistent stage marker reader

**State: tool landed; gate 8 remains closed.**

## What changed

`scripts/read_stage_markers.py` reads a raw boot log or ramoops dump and
extracts the two persistent handoff markers:

- `UNIXNU:` — UniXNUDxe registered and started the boot menu.
- `DARWINBOOT:` — DarwinBoot selected the XNU entry and called ExitBootServices.

The parser is binary-safe (the circular log contains stale slots and NUL
padding), reports unique marker payloads in first-appearance order, and
exposes `--json`, `--strict` and `--selftest`. `--strict` exits non-zero unless
both markers are present, so it can gate a boot cycle without a human reading
a screen colour.

## Regression evidence

| Check | Result |
|---|---|
| `python3 scripts/read_stage_markers.py --selftest` | PASS |
| Best historical cycle (`sec_fv`, image `02fe09cf…`) | stage `False` — no markers |
| Newest `CLANGDWARF` cycle (`rpmb_read`, image `6bdcb803…`) | stage `False` — no markers |

The gate 8 validator now runs the tool's selftest as an additional check, so a
broken parser fails the gate independently of the device evidence.

## Interpretation

No boot has reached BDS with a persistent marker yet. The tool does not change
that: gate 8 stays closed until a cycle produces both markers. It removes the
manual log-grepping step and gives the classifier a machine-readable stage and
next action.
