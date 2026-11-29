# Dontpad checklist — hawaii-unixnu (Moto E32 apenas)

Source: `https://api.dontpad.com/hawaii-unixnu.zip` → `hawaii-unixnu.txt`
(read 2026-11-29). Status crossed with the session history and with
`REGRESSION-20261129-025339.md`. Scope: **Moto E32 / `hawaii` / UMS9230**.
The Moto G8 Play (`lima_32`, MT6771) is explicitly out of scope.

Legend: `[x]` done · `[~]` partial · `[ ]` open · `[!]` blocking hardware gate.

## 1. Architecture / flow (note section 1)

- [x] Expected chain understood: stock U-Boot → UEFI shim (edk2/Mu-Silicium)
      → `UniXNU.efi` → `DarwinBoot.efi` → `kernel.macho` + ADT.
- [~] Repository split: device repo (`board.toml`, defconfig, drivers as
      submodules) exists; shared `ums9230-common` SoC support not published.
- [x] Reference ports identified and consulted: `UniXNU-judyln`,
      `UniXNU-negroni`, `UniXNU-droidvm`. The judyln boot-progress probe
      pattern was applied to the hawaii kernel in QEMU.

## 2. QEMU/ADT first, hardware later (note tip 1)

Infra already done (session history):

- [x] qemu-system-arm / qemu-efi-aarch64 installed; QEMU 10.2.1.
- [x] Upstream package built with `UNIXNU_EDK2=.../mu_basecore-8f10084c`;
      `UniXNU.efi` used from the upstream package. The hawaii-built EFI gave
      `Synchronous Exception at 0x7E6C5354` on `virt`, as expected.
- [x] `DarwinBoot.efi` built separately with `CLANG_BIN=/usr/bin/`.
- [x] Upstream `package/Scripts/smoke.sh` PASS (smoke 1 and 2).
- [x] Temporary ESP with the **real** hawaii kernel
      (`efab719ac00bf17f042be4efb32971d34468b389b41f3aa77aba22fbc6ca177e`)
      and the regenerated ADT (`88789cb89b1d3522…`) sidecar. The earlier
      `7598840e…` ADT was the pre-`intc`/`wdt` version.
- [x] Markers observed in QEMU: `UNIXNU:` and `DARWINBOOT:`,
      `DARWINBOOT: loader v2 installed EL1`, `ARM64 va/pa/args/entry/owned`,
      `inputs validated; exiting boot services`, `hand-off to the kernel`;
      no `boot refused`.
- [x] Kernel entry and pre-MMU execution proven by pixel probes in an
      800×600 screenshot: green rows 0–36, blue 38–74, magenta 75–111,
      800 px each. Serial kernel logs are absent because hawaii uses UART
      `0x200b0000` while QEMU virt has PL011 at `0x9000000`.
- [x] Probe patcher versioned at `validation/qemu/patch-xnu-entry-probe.py`;
      negative control (entry word zeroed at `0x410488`) fails with
      `not the kernel these probes are for`.
- [x] Gate 10 automated: 17 checks, PASS, `SKIP` when artifacts are missing,
      wired into `validate.py` and `run_regression.py`; clean repro in
      `REGRESSION-20261129-025339.md`.
- [x] Local paths and `/opt/homebrew` fallbacks removed from the versioned
      scripts; commit `86999be` published.

Still open before hardware:

- [~] CPU registration in QEMU: entry/pre-MMU proven; full registration not.
- [~] GICv3 node now exported as `/arm-io/intc` (gate 9), so the kernel can
      match its driver. Actual timer interrupt delivery still not proven in
      QEMU; the kernel binary does not look up a separate timer node.
- [ ] Kernel RAM allocation windows and Darwin `boot_args` validated.
- [!] **Note's precondition still unmet.** Stage-4 probe retried after adding
      `intc`/`wdt`: `_printf` in `_bsd_init` still did not fire, QEMU hit its
      35 s timeout and `qemu-run.py` reported only one `UNIXNU: menu: shown`.
      Do not flash until `bsd_init` is reached in emulation.

## 3. DTB → ADT conversion (note tip 2)

- [x] Exact RAM mapping (`dram-base`, `dram-size`) — gate 9 PASS.
- [x] Exact CPU mapping and `timebase-frequency` (19.2 MHz) — gate 9 PASS.
- [x] PSCI `smc` — gate 9 PASS.
- [x] Conversion reproduced deterministically from the sacred `boot_b`
      (`regen_adt.py`, random-seed normalized) — gate 9 PASS.
- [x] Node names required by the **actual kernel binary** identified via
      `strings kernel.macho`: `/arm-io/intc` and `/arm-io/wdt`, plus
      `arm,gic-v3`. No separate timer node is looked up by the kernel.
- [x] Export `/arm-io/intc` from the stock GIC node
      (`interrupt-controller@10000000`, compatible `arm,gic-v3`,
      GICD `0x10000000`, GICR `0x10040000`), with `#interrupt-cells = 3`.
- [x] Export `/arm-io/wdt` from the stock watchdog node
      (`watchdog@644e0000`, `sprd,wdt-r2p0-fiq`), SPI 79 and
      `interrupt-parent = 1` pointing at the exported GIC.
- [~] Watchdog is now declared, but the board symptom
      `reset_mode: (8)-(cm4_watchdog_timeout)` can only be closed by a hardware
      cycle; no driver/userland work on hardware before gate 8.
- [x] Repo rule respected: nodes have `unixnu,adt-name` and `status = "okay"`;
      **no** `unixnu,cluster-type` or `virtual-timer-intid` anywhere in the ADT.
- [x] Regression coverage integrated in gate 9: 8 new checks (GIC compatible,
      registers, wdt compatible/register/parent, arm-io window, forbidden
      properties, generator source). Gate 9 PASS with 36 checks; gate 10 PASS
      with 17 checks on the regenerated ADT.

## 4. Minimal shim + external payload (note tip 3)

- [~] Lean `boot.img` exists (`kernel_size=4198400`, DTB at stock
      `0x2125800`, gate 6/9 PASS) but still embeds the kernel — not yet
      **only** the UEFI stub.
- [~] FAT payload exists (`payload_gate6.img`) with `kernel.macho` and
      `unixnu.toml` (`default = "ios"`), but is still packed inside the
      boot image, not external.
- [ ] `boot.img` carrying only the UEFI stub (edk2/Mu).
- [ ] Heavy payload (`UniXNU.efi`, `DarwinBoot.efi`, `kernel.macho`, `.adt`)
      on external FAT32/ESP in `userdata` or SD card.
- [ ] Image size stays inside the U-Boot parser's expected size.
- [ ] Kernel iterations no longer require reflashing `boot_a`.
- [!] `cert_key` / `rpmb_read` bottleneck removed (hardware gate 8).

## 5. Validation discipline (enforced — keep it)

- [x] One change per cycle; backup, SHA-256 before/after, one-try `misc`
      marker, `boot_b` byte-identical to the sacred reference.
- [x] `UNIXNU:` / `DARWINBOOT:` required as proof — PASS in QEMU, FAIL on
      hardware.
- [x] No driver/kernel/userland work on hardware before gate 8 closes.
- [x] Forks under `lu4nn3ry` hold `backup/20261129` for all three repos.
- [x] Device re-checked 2026-11-29: slot `_b`, `boot_completed=1`,
      `fallback_ok=true`, `boot_b=9af73f3d…` unchanged; no new writes.

## Current order of work

1. ~~Section 3: export `intc` + `wdt`, add regression checks, regenerate.~~
   Done: gate 9 PASS (36 checks), ADT `88789cb89b1d3522…`.
2. ~~Section 2: re-run gate 10 with the new ADT; retry `bsd_init`.~~ Gate 10
   PASS (17 checks); `bsd_init` still does not fire in emulation — blocker.
3. Section 4: stub-only `boot.img` + external ESP — **current item**.
4. Section 5: retry hardware gate 8, one cycle at a time, only after item 2
   closes.
