# Verified boot cycle (`hawaii-cycle.py`)

**LEIA ANTES:** o caminho one-try (`SLOT_A_ONETRY=0x001f`, `successful_boot=0`)
está **desativado para bring-up**. O gate 18 provou que o cboot não chama
`sprd_get_all_imgversion()` nesses boots: para em `cert_key`, antes do AVB e
do BootShim. Trocar kernel, FD, footer ou sechdr não move esse estágio. O
runner ainda aceita one-try por história, mas o fluxo atual é:

1. imagem AVB-assinada já em `boot_a` (`dd` por root, nunca `fastboot flash`);
2. `fastboot set_active a` — escreve `successful_boot=1` e chega ao AVB/
   `img_ver[]`/root-of-trust/handoff (geração 1806 do ciclo
   `20261129-140421-SHIM-ADR-FIX`);
3. `fastboot reboot` (ou `adb reboot`, sem segurar Volume Down);
4. puxar `uboot_log.bin` **e** `/sys/fs/pstore/console-ramoops-0` após o reboot;
5. classificar pela geração mais nova, ignorando sessões A que só entraram em
   `boot mode 4` quando existe uma sessão A com vboot na mesma janela;
6. restaurar B imediatamente (`fastboot set_active b`), com `boot_b` intacto.

`adb reboot bootloader` deixa `bootonce-bootloader` no `misc`. Isso explica a
geração 1807 (fastboot), **não** a 1806. Não usar `fastboot boot`: reporta
OKAY e não executa a imagem.

## Uso

```bash
python3 scripts/hawaii-cycle.py --config "$HAWAII_CYCLE_CONFIG" --no-flash \
  --change "classify current state"
```

O runner legado com `--image` ainda existe para registro histórico, mas não
é o caminho de validação do gate 8. Use `scripts/hawaii-setactive-cycle.py`
para o ciclo com `set_active a` + ramoops.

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
- `misc.before.bin` / `misc.slot-a-clean.bin`: selector before and the clean
  candidate (`command=""`, `A=0x009f`, `B=0x009e`, CRC válido);
- `uboot_log.bin` and `uboot_log.strings.txt`: raw and decoded cboot log;
- `pstore/`: `console-ramoops-0`, `dmesg-ramoops-0` (log do loader/SEC/DXE,
  método Open Mapple passo 1);
- `transcript.txt`: every command and result from the cycle.

`uboot_log` is 4 MiB split into sixteen 256 KiB slots, one boot per slot.
Physical order and the RTC are unreliable. Select by the highest
`bootup init log success on N times` generation first, then the newest
timestamp; rank by marker richness only to break ties **within the same
generation**. An old boot with AVB OK is not evidence for the current cycle.
The screen paint is only a cross-check, never proof: RGB565 can mislead and
the red screen of the last cycle was fastboot, not the shim's `FBPAINT`.

## Stages

| Stage | Evidence | Next action |
|---|---|---|
| `selector` | no `Booting slot_a` | use `set_active a` + `adb reboot`, not one-try |
| `fastboot_stall` | `enter boot mode 4`, no vboot marker | `bootonce-bootloader` in misc: clean command, `adb reboot` |
| `avb_reject` | `Android boot failed, error -22` before the shim | check unlock state/signature |
| `key_setup` | `sprd_get_vboot_key()` / `cert_key`, no AVB result | inspect security-header read and `sechdr_offset` |
| `rpmb_read` | `cert_key` → no `img_ver[]`, no mode 4 | storage/RPMB path; do not retest header/sechdr |
| `rpmb_imgversion` | `sprd_get_all_imgversion()` + `img_ver[]`, no AVB result | check vbmeta/footer before suspecting SEC |
| `avb_metadata` | `uboot_vboot_verify_img() return error:param->a0=6` | sign boot with throwaway RSA-4096, rollback 2, stock salt |
| `dtb` | `image is not a fdt` / `load dt error` after root of trust | keep the DTB at the stock offset; pad kernel/ramdisk, do not blame SEC |
| `sec_fv` | `Synchronous Abort` / `ELR: 8080xxxx` without a DTB error | fix SEC/FV handoff, not AVB |
| `watchdog` | `cm4_watchdog_timeout` | disarm `watchdog@644e0000` before paint |
| `firmware` | `avb slot verify OK!` / root of trust, no handoff yet | instrument SEC/DXE markers in ramoops |
| `kernel` | `uboot postload` / `enter mode normal`, no ADB or `UNIXNU:` | bootloader handed off; debug kernel/DTB/initramfs and **pstore** |
| `payload` | `UNIXNU:` | check menu and boot entry |
| `darwinboot` | `DARWINBOOT:` | proceed to boot arguments/kernel |
| `early` | slot A selected, no marker | check ARM64 header and `.ltorg` |
| `no_log` | log not captured | check connection and capture manually |

A key mismatch together with `avb slot verify OK!` and
`allow_verification_error is 1` is expected on this unlocked device.
`UNIXNU:` / `DARWINBOOT:` are required to close gate 8; AVB OK alone is not
enough.
