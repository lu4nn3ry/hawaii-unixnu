# Registro de decisões (ADR log)

Índice e histórico das decisões do port Moto E32 (`hawaii` / UMS9230).

| ADR | Título | Estado |
|---|---|---|
| [0023](0023-boot-unixnu-hawaii-e-app-bootlab.md) | Boot do UniXNU no hawaii e app BootLab | ativo |

## Histórico

### 2026-11-28 — ADR 0023 criado
- `boot_a` reservado para testes do UniXNU; `boot_b` mantido como fallback Android, verificado antes e depois de cada gravação.
- Root universal embutido no APK: patch de `mali_kroot` em `0x1b1e4`, `c1 0b 00 54` → `1f 20 03 d5`.
- App `HawaiiBootLab` (`com.local.hawaii.bootlab`) opera sem ADB/Termux.
- Watchdog real do hawaii identificado: `watchdog@644e0000`, `sprd,wdt-r2p0-fiq`, `WDT_CTRL=0x08`, `WDT_LOCK=0x20`, chave `0xe551`. BootShim desarma antes do primeiro paint, sem tocar no gate AON.

### 2026-11-28 — descarte de `fastboot boot`
- O aparelho responde `OKAY` ao `fastboot boot`, mas não executa a imagem. Descartado como método de teste; gravação final permanece via `adb push` + root runtime + `dd` em `boot_a`.

### 2026-11-28 — build do firmware
- Cinco fontes do feed `mu_basecore` estavam corrompidos com bytes NUL no lugar de milhares de linhas. O erro `source file is not valid UTF-8` em `UefiShellCommandLib.c` era um falso bloqueio.
- Restaurados via `git checkout --`; `./unixnu build firmware --uefi ../uefi-hawaii` passou. FD instrumentado gerado.

### 2026-11-28 — seleção de slot corrigida
- O arquivo antes chamado de "one-try A" continha `bootonce-bootloader`, que envia o cboot ao fastboot.
- Comando correto: `bootonce-a` em `0x00` (32 bytes) → boot único em `slot_a`, confirmado no `uboot_log`.
- Campo em `0x800` (`_a`/`_b`) isolado não troca o slot; CRC32 little-endian em `0x81c` cobre `0x800..0x81b`.
- `fastboot set_active a` continua proibido (já causou loop fastboot/BROM).

### 2026-11-28 — scripts validados consolidados
- Scripts operacionais salvos fora do repositório para manter paths e IDs de USB fora do controle de versão.
- Inclui build/pack, gravação com verificações, geração de `misc`, leitura de log e checagem de estado.

### 2026-11-28 — runner de ciclo verificado (ADR 0023, ADR log e `AGENTS.md`)
- Seguindo "Capture logs and automate boot tests" do guia oficial, `scripts/hawaii-cycle.py` automatiza backup, validação do fallback, gravação em A, `misc` one-try, reboot, captura do `uboot_log` circular e classificação do estágio.
- Configuração sensível (serial, paths, hashes) fica fora do repositório; evidências em `artifacts/cycles/<boot-id>-<change>/` com `cycle.json`.
- Regra adotada: uma mudança por ciclo; manter imagem e último log antes de qualquer alteração.
- `AGENTS.md` passou a listar bring-up, log capture, debugging, CLI e build como leitura obrigatória e a marcar o procedimento antigo com `fastboot set_active` como histórico/superado.

### 2026-11-28 — diagnóstico do abort e do reset silencioso
- Bootloader desbloqueado: `allow_verification_error is 1`; key mismatch seguido de `avb slot verify OK!` não é rejeição.
- Sessão hold4 entrou em A mas caiu para B sem `Synchronous Abort`/`ELR:`; boots seguintes mostraram `reset_mode: (8)-(cm4_watchdog_timeout)`.
- Abort anterior: `ELR: 8080201c`, `x0=0x9e000002` — SEC iterando FV sobre a região do framebuffer. Prioridade: corrigir FV/HOB e unificar `0x9D000000`/`0x9E000000` antes de mexer em assinatura AVB.

### 2026-11-28 — ciclos reais com `hawaii-cycle.py`
- Runner implementado, testado e commitado localmente; config sensível fica em `hawaii-cycle.conf.json` fora do repo, evidências em `artifacts/cycles/`.
- `uboot_log` decipherado como 16 slots de 256 KiB: o runner escolhe o slot A mais novo por `bootup init log success on N times`, não por ordem física ou RTC.
- Imagens `boot_hold0.img` e `boot_sec_stages.img` param em `sprd_get_vboot_key()`/`cert_key`, antes do AVB e do shim; `bootonce-a` não altera o resultado.
- `boot_b` permaneceu `9af73f3d...` em todos os ciclos; `boot_a` gravado sempre conferido por bloco antes do reboot.

### 2026-11-28 — assinatura AVB separa bootloop de handoff ao kernel
- Imagem sem vbmeta/footer (`boot_halium_diag.img`, 29.646.848 bytes, zero `AVB0`/`AVBf`) provoca `uboot_vboot_verify_img() return error:param->a0=6` (ERROR_INVALID_METADATA) e reboot em loop. Não é falha do kernel Linux nem do shim.
- Seguindo `motorola-moto-e32-root/docs/11-flash-gate.md`: assinar com `avbtool add_hash_footer`, `--partition_name boot`, `--partition_size 67108864`, `SHA256_RSA4096`, rollback index 2 e salt stock `f83b9936...`, com chave RSA-4096 descartável. `boot_halium_avb.img` (64 MiB, `55f9405e...`) tem vbmeta em `0x1c46000` e footer em `0x3ffffc0`.
- Com `fastboot set_active a` (o caminho que reproduz o tutorial) a imagem assinada passou: `avb slot verify OK!`, `set_root_of_trust succeeded.`, `merge_dtbo`, `uboot postload`, `enter mode normal`, sem `a0=6`. O logo estático passou a significar handoff ao kernel, não rejeição.
- O `misc` one-try A do runner parou em `cert_key` + SCSI errors, sem `sprd_get_all_imgversion`; o seletor `fastboot set_active a` produz `ab_slot_flag is 0` e segue para o AVB. Não são caminhos idênticos neste cboot.
- Classificador atualizado: `rpmb_scsi`, `rpmb_imgversion`, `avb_metadata` (a0=6) e `kernel` (`uboot postload`/`enter mode normal`). A seleção do slot do `uboot_log` agora prioriza o bloco com marcadores avançados, não só a geração mais nova.
- Após o handoff, `/sys/fs/pstore` está vazio: sem console do kernel. Próximo estágio é kernel/DTB/initramfs, sem culpar AVB/SEC.

### 2026-11-28 — shim assinado alcança o carregador de DTB do cboot
- `boot_hold0.img` (12.763.136 bytes) assinado com a mesma chave descartável virou `boot_hold0_avb.img` (`02fe09cf...`), com payload idêntico e vbmeta em `0xc2a000`. Boot A com `fastboot set_active a` entrou em bootloop, mas o `uboot_log` (gen 1743, slot 1) mostrou avanço real: `avb slot verify OK!`, `set_root_of_trust succeeded.`, depois `Error!load_fixup_dt_img(): image is not a fdt` e `Error!_boot_load_kernel_ramdisk_image(): load dt error!`, seguidos de `Synchronous Abort`.
- O abort é consequência da falha de DTB, não SEC/FV. O classificador antes reportava `sec_fv` só pelo `Synchronous Abort`; agora tem os marcadores `dtb_error`/`dtb_load` e o estágio `dtb`, priorizado antes do abort.
- O DTB do shim é um FDT válido (magic `d00dfeed`, wrapper Unisoc `d7b7ab1e`, sizes coerentes), mas fica em `0xc01000` porque o kernel encolheu de `0x182f010` para `0x4001d0`. No stock B a DTB está em `0x2125800`. Hipótese: o cboot espera o DTB no offset do layout stock.
- Preparado `boot_hold0_stocklayout_signed.img` (`73b44e86...`): mesmo shim e payload FAT do hold0, mas com o layout exato do stock B (kernel e ramdisk preenchidos até os tamanhos originais, DTB intacta em `0x2125800`) e assinado com a mesma chave. Próximo ciclo testa só essa variável.
