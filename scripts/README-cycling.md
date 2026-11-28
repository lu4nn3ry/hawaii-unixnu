# Verified boot cycle (`hawaii-cycle.py`)

One command per bring-up change. The runner performs backup, write, one-try
slot marker, reboot, log capture and stage classification, then writes
`cycle.json` under a unique boot id. It never asks the operator to report a
screen colour.

```bash
python3 scripts/hawaii-cycle.py \
  --config "$HAWAII_CYCLE_CONFIG" \
  --image /path/to/boot.img \
  --change "disable HOLD"
```

Use `--no-flash` to classify the current state without writing or rebooting.
Use `--timeout SECONDS` to override the configured ADB wait.

## Configuration (outside this repository)

`--config` or `HAWAII_CYCLE_CONFIG` must point to a JSON file with:

| Key | Meaning |
|---|---|
| `adb` | host path to the adb binary |
| `device` | device serial |
| `root_bin` | on-device path to the rooted helper binary |
| `remote_dir` | on-device scratch directory |
| `artifacts` | host directory for evidence |
| `boot_part`, `fallback_part` | test and Android fallback block devices |
| `misc_part`, `uboot_log_part` | slot selector and circular log devices |
| `fallback_sha256` | reference hash of the fallback, checked before/after |
| `misc_base` | host copy of the current `misc` partition |
| `timeout` | ADB wait timeout in seconds (optional, default 90) |

No serial, host path, account or reference hash is committed here.

## Evidence

`<artifacts>/cycles/<boot-id>-<change>/` contains:

- `cycle.json`: hashes, steps, classification, next action;
- `boot_a.before.img`: full backup of the test partition;
- `misc.one-try-a.bin`: exact selector written;
- `uboot_log.bin` and `uboot_log.strings.txt`: raw and decoded log;
- `transcript.txt`: every command and result from the cycle.

`uboot_log` is 4 MiB split into sixteen 256 KiB slots, one boot per slot.
Physical order and the RTC are unreliable; the runner selects the A slot in
the newest generation window with the richest marker set (AVB, root of trust,
abort), because a retried A slot is often truncated. The monotonic value
`bootup init log success on N times` breaks ties. The screen paint is only a
cross-check.

## Stages

| Stage | Evidence | Next action |
|---|---|---|
| `selector` | no `Booting slot_a` | rebuild one-try `misc` and CRC |
| `avb_reject` | `Android boot failed, error -22` before the shim | check unlock state/signature |
| `key_setup` | `sprd_get_vboot_key()` / `cert_key`, no AVB result | inspect security-header read and `sechdr_offset` |
| `rpmb_scsi` | `cert_key` → SCSI errors, no `img_ver[]` | check image metadata and storage/RPMB path; do not retest header/sechdr |
| `rpmb_imgversion` | `sprd_get_all_imgversion()` + `img_ver[]`, no AVB result | check vbmeta/footer before suspecting SEC |
| `avb_metadata` | `uboot_vboot_verify_img() return error:param->a0=6` | sign boot with throwaway RSA-4096, rollback 2, stock salt |
| `avb` | key setup reached, no `avb slot verify OK!` | inspect key flow; unlocked bootloader is not a rejection |
| `dtb` | `image is not a fdt` / `load dt error` after root of trust | keep the DTB at the stock offset; pad kernel/ramdisk, do not blame SEC |
| `sec_fv` | `Synchronous Abort` / `ELR: 8080xxxx` without a DTB error | fix SEC/FV handoff, not AVB |
| `watchdog` | `cm4_watchdog_timeout` | disarm `watchdog@644e0000` before paint |
| `firmware` | `avb slot verify OK!` / root of trust, no handoff yet | instrument SEC/DXE markers |
| `kernel` | `uboot postload` / `enter mode normal`, no ADB or `UNIXNU:` | bootloader handed off; debug kernel/DTB/initramfs and pstore |
| `payload` | `UNIXNU:` | check menu and boot entry |
| `darwinboot` | `DARWINBOOT:` | proceed to boot arguments/kernel |
| `early` | slot A selected, no marker | check ARM64 header and `.ltorg` |
| `no_log` | log not captured | check connection and capture manually |

A key mismatch together with `avb slot verify OK!` and
`allow_verification_error is 1` is expected on this unlocked device.
