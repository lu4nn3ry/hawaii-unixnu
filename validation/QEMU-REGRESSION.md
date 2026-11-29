# QEMU regression — real hawaii kernel and ADT (29/11)

## Purpose

Gate 8 is still closed on hardware: no `UNIXNU:` or `DARWINBOOT:` marker has
ever appeared in a `uboot_log`. Gate 10 separates that board-specific storage
stop from the software payload: it boots the **same real Mach-O kernel and the
same ADT** in AArch64 QEMU, before any hardware driver is touched.

This is not board-driver validation. Per the UniXNU bring-up guide, peripheral
results belong to the target device; QEMU only proves firmware, loader, ADT
hand-off and early kernel execution.

## What is checked

`test_qemu_boot.py` stages a temporary ESP with:

- `UniXNU.efi` from the upstream package build (AAVMF QEMU target);
- `DarwinBoot.efi` from the upstream driver build;
- the unmodified hawaii `kernel.macho` (sha `efab719a…`), patched **in a copy**
  with `qemu/patch-xnu-entry-probe.py`;
- the validated `adt/hawaii.adt` (sha `88789cb8…`, with exported `/arm-io/intc`
  and `/arm-io/wdt`) as the `.adt` sidecar.

It then runs `package/Scripts/qemu-run.py` with bounded timeout and requires:

1. `UNIXNU: config: loaded …`, `UNIXNU: menu: shown`;
2. `DARWINBOOT: loader v2 installed EL1`, `DARWINBOOT: ARM64 va=0x…`,
   `DARWINBOOT: inputs validated; exiting boot services`,
   `DARWINBOOT: hand-off to the kernel`;
3. no `DARWINBOOT: boot refused`;
4. a screenshot at hand-off whose framebuffer contains three full-width bars
   in order: green (loader handoff, rows 0–36), blue (kernel entry, MMU off,
   rows 38–74), magenta (immediately before MMU enable, rows 75–111).

The bar geometry and colours come from the probe's documented layout: each
stage paints a 1/16 band below the green bar painted by DarwinBoot. Seeing
blue and magenta means the real XNU entry code executed; it is the only
observable kernel signal because the hawaii UART is not the QEMU PL011.

## Run

```sh
UNIXNU_ROOT=/path/to/UniXNU python3 validation/test_qemu_boot.py
python3 validation/validate.py 10
python3 validation/run_regression.py
```

Optional inputs: `UNIXNU_KERNEL`, `QEMU_FIRMWARE`. Missing QEMU, firmware
binaries or artifacts return `SKIP` (visible in the report), not a false PASS.
A present-but-broken environment returns FAIL.

Current result: **PASS, 17 checks** — QEMU 10.2.1, AAVMF 2025.11. Gate 8 on
hardware remains FAIL; this gate closes only the pre-hardware XNU/ADT path.

## Negative control

Point `UNIXNU_KERNEL` at a kernel with a modified entry word (file offset
`0x410488` of the baseline kernel) and the probe refuses to patch it:
`probe_applied` fails and the gate returns FAIL. This guarantees the test is
not just replaying a stored screenshot.

Observed limit: a stage-4 reset probe placed before the first `_printf` call in
`_bsd_init` did not fire within 35 s in QEMU virt. It was retried after the ADT
gained `/arm-io/intc` and `/arm-io/wdt`: still a timeout, with one
`UNIXNU: menu: shown` and no second boot. The kernel reaches entry and pre-MMU,
but later boot stages still require the real board. Do not report `bsd_init` as
validated; this is the note's explicit blocker for another hardware flash.
