# ADR 0023 — Boot do UniXNU no Moto E32 (`hawaii`) e automação via app no aparelho

## Status

Aceito (em execução; bring-up em andamento)

## Data

2026-11-28

## Contexto

O objetivo é fazer o UniXNU (XNU + UEFI Silicium) iniciar no **Moto E32 / `hawaii` / UMS9230 (T606), UFS**, sem perder o Android como fallback. O dispositivo já havia passado por uma recuperação via BROM (`1782:4d00`, apenas FDL/firmware UMS9230-UFS) e o Android voltou a subir no **slot B**.

O boot do slot A falhava há várias rodadas. A análise do `uboot_log` mostrava dois regimes distintos:

1. Com AVB ativo: `avb_slot_verify.c:812: ERROR: boot_a: Public key used to sign data does not match key in chain partition descriptor` e `Error!do_selcet_ab(): Android boot failed, error -22`.
2. Após zerar vbmeta/footer AVB: a sessão A chegava até `sprd_get_vboot_key(): sechdr_offset is 0x11e860` e parava — sem AVB, sem `merge_dtbo`, sem `uboot postload`. A sessão B, em contraste, seguiria normalmente até `avb slot verify OK!`.

Ao mesmo tempo, o usuário pediu um **app Android no próprio aparelho** para automatizar backup, gravação, limpeza AVB, escrita do `misc`, reboot e leitura do `uboot_log`, sem depender do PC.

Foi usado como referência o gist do próprio usuário
`b2cb310ecf3530caa3537133bdc647f6` (*Processo de Root, Engenharia Reversa e Persistencia 24/7 no Motorola Moto E32 (hawaii)*), que documenta o exploit Mali UAF `mali-kroot` e o patch de UID descrito abaixo.

## Decisão

### 1. Isolamento de slots

- **`boot_a` = área de teste UniXNU; `boot_b` = Android intacto, nunca tocado.**
- **Não usar `fastboot set_active a`**: uma tentativa anterior zerou a prioridade do B e causou loop fastboot/BROM. O direcionamento de boot é feito pelos campos de prioridade/tries em `misc` (corrigido em 2026-11-28, ver § "Seleção de slot").
- Antes de qualquer gravação em A: copiar `boot_a` atual, registrar SHA-256 e manter o stock disponível no aparelho.

### 2. Root dentro do app, sem ADB e sem `/data/local/tmp`

O binário `mali_kroot` original aborta em UID diferente de `2000` (shell do ADB). O gist do usuário aponta a checagem:

```asm
21c1dc: cbz   w20, ...        ; uid == 0
21c1e0: cmp   w20, #0x7d0     ; uid == 2000 (shell)
21c1e4: b.ne  ...             ; abort -> trocar por nop
```

Patch aplicado em `0x1b1e4`: `c1 0b 00 54` → `1f 20 03 d5` (`nop`). Validado no aparelho via `run-as`: UID `10242` virou `uid=0(root)` com SELinux `Permissive`. O binário patchado está **embutido como resource no APK**, extraído para o `filesDir` do app — não depende de ADB, Termux:Boot nem de arquivos em `/data/local/tmp`.

### 3. App `HawaiiBootLab`

Pacote `com.local.hawaii.bootlab`, instalado e assinado (v3). Arquivos:
- `android-app/src/com/local/hawaii/bootlab/MainActivity.java`
- `android-app/res/layout/activity_main.xml`
- `android-app/res/raw/mali_kroot_app.bin`, `misc_slot_a_one_try.bin`
- `android-app/build.sh` (build sem Gradle)
- `android-app/out/HawaiiBootLab.apk`

Botões: `Status`, `Backup A`, `Hold1`, `Flash img`, `Restaurar A`, `Misc one-try`, `Reboot`, `uboot_log`, `Limpar log`. O script interno usa `dd ... conv=notrunc,fsync`, zera vbmeta em `0xc2c000` (2112 bytes) e footer AVB em `0x3ffffc0` (64 bytes), e filtra o log binário antes de exibi-lo (evitando NULs na `TextView`).

### 4. Pipeline de boot

- Toolchain: `/home/luan/unixnu/clang-bin` (LLVM 21), sem toolchain XNU custom.
- Firmware: `CLANGPDB`, FD em `Build/hawaiiPkg/DEBUG_CLANGPDB/FV/SILICIUM_UEFI.fd`.
- Boot chain: campo `kernel` = BootShim + FD raw; DTB nos campos v2; ramdisk = FAT16 `UNIXNU`.
- Framebuffer corrigido de `0x9E000000` (valor do DTS) para `0x9D000000` (valor real do log do cboot).
- Bring-up em estágios: firmware/menu → payload → DarwinBoot → kernel → storage → userland.

### 5. Diagnóstico do azul rápido

`fastboot boot boot_hold1.img` reportou `OKAY` e a tela **piscou azul muito rápido** antes de voltar ao Android. Isso prova que o **BootShim executou** (`FBPAINT 0x00001f` azul em `_Start`) e que o `HAWAII_HOLD == 1` entrou no loop `b .`. A queda imediata é, portanto, um **reset por watchdog do cboot**, não uma falha de integridade/root-of-trust.

A DTB do aparelho (`artifacts/dtb_patch/hawaii.dts`) declara:

```
watchdog@644e0000 {
    compatible = "sprd,wdt-r2p0-fiq";
    reg = <0x00 0x644e0000 0x00 0x10000>;
    timeout-sec = <0x0c>;
};
```

Ou seja, neste SoC o watchdog AP está em **`0x644e0000`**, e não em `0x322f0000` (valor do UMS512). O driver `sprd_wdt.c` define `WDT_CTRL = 0x08`, `WDT_LOCK = 0x20`, chave de unlock `0xe551` e desarme com `CTRL = 0`. Decisão: desarmar o watchdog no início do `_Start`, antes do primeiro paint, usando apenas registradores already-clock-enabled pelo cboot (sem mexer no gate AON `0x64000000`, cujos bits não foram validados para T606).

## Estado atual (evidências)

| Artefato | SHA-256 / valor |
|---|---|
| `boot_a` stock | `16f70b15c59914b1649aafb7dd26b395d958009e955fce3c2b224192aaa152ac` |
| `boot_b` (intacto) | `9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce` |
| `boot_a` atual (hold1/AVB-zero) | `9a596f2d97653e3955f424536270a7cb60c97501ed07248bf25da6c5381c5ec9` |
| `boot_hold1.img` | `88e1e0f141d57b0f94d0c831b3934edcae4b264541379f6ef1ed5fe2444e3af9` |
| `boot_unixnu_diag.img` | `d9ff62491e7c3de5a6a8a1dc7bf5407ab1acb5d542645520ad5427aa8841b006` |
| `boot_unixnu_fixed.img` | `bc68cb2875ced87a18e3480414a57f21a648f51ae28b0123ba01fa4a10e2af87` |
| `misc` atual (pós-tentativa) | `250169d7bcd531259c5732531827433ca623d49207fc9dbc0f75b21a73884131` |
| `misc` one-try A | `d6af724e38efb30a244b92d9554671c95bbc72877f0ab3742fbf2b369a07cdb6` |
| `misc` bootonce-a válido | `a9d0c915cdfef500fc85892b4d6e29713b57f3a12b7247e8300d2a33232cf8e5` |
| `boot_a` com FD instrumentado | `377b38804d044b9fd21c3d5309517be0adad1bf2c2b77d50bd176f9a1e36d403` |
| `boot_hold_wdt.img` | `c9d7820c15e14e7b94ae1a723c1cb33baf477965dfb101a95d15802a18fa56db` |
| `boot_sec_stages.img` | `4ee3aba4250bc6179c9602787a9219c56744913252830cc3c9c0c28dca74547d` |
| DTB patched | `48bf399646b59977bbd3d75ed148ae15138c55c280305d7c39f9d01dac7e45a3` |
| FD SILICIUM_UEFI (antigo) | `81d743c7c8c44d16a1e88bbe00d3398320323119c268572f7b65a6bbfaa16d22` |
| FD SILICIUM_UEFI (instrumentado) | `8677e40f46dfcbdba41155ff401c7d5fb5cea1a8bfea5056e6e36ceaa5c12f48` |

### Seleção de slot (correção de 2026-11-28)

O arquivo antes chamado de "one-try A" continha `bootonce-bootloader`, que
leva o cboot ao **fastboot**, não ao slot A. A seleção real neste cboot é:

- dois uint16 little-endian em `0x80c` (A) e `0x80e` (B), codificados como
  `prioridade | (tries_remaining << 4) | (successful_boot << 7)`;
- one-try A correto: `A=0x001f` (prio 15/tries 1), `B=0x009e` (prio 14),
  string `_a` em `0x800`, comando ASCII vazio em `0x00`;
- CRC32 little-endian em `0x81c` cobre `0x800..0x81b` (28 bytes);
- hash resultante: `6bc83a1e356034fd84479f6649b713d8a692bf321f4e0a34e75a2c1cb66de5e9`.

`bootonce-a` isolado não seleciona o slot neste cboot; `bootonce-bootloader`
vai para fastboot. O `misc` one-try correto passou a registrar
`ANDROID: Booting slot_a` no `uboot_log`. O bootloader está desbloqueado:
`allow_verification_error is 1` e um key mismatch seguido de
`avb slot verify OK!` não é rejeição.

### Build (correção de 2026-11-28)

Cinco fontes do feed `mu_basecore` estavam corrompidos com bytes NUL no lugar
de milhares de linhas; o erro "source file is not valid UTF-8" era um falso
bloqueio. Restaurados via `git checkout --`, e o build oficial passou. O FD
resultante contém o helper RGB565 32bpp alinhado e `SecStagePaint()`.

## Atualização 2026-11-28 — runner de ciclo e diagnóstico do abort

Seguindo o guia oficial ("Capture logs and automate boot tests"), o fluxo
passou a ser um **ciclo verificado** por mudança: `scripts/hawaii-cycle.py`
gera backup, valida o fallback, grava A com `dd`, escreve o `misc` one-try,
reinicia, puxa o `uboot_log`, classifica o estágio e salva `cycle.json` com a
próxima ação. Configuração com serial/paths/hashes fica fora do repositório.
A tela deixa de ser a fonte primária de diagnóstico; paints servem apenas como
cross-check.

Evidências adicionais:

| Artefato | SHA-256 / valor |
|---|---|
| `boot_a` atual | `84c5385612de26918ca5750646f693f2530ed1dcb7ac870bf7de9b00d6f36151` |
| `boot_sec_stages.img` | `4ee3aba4250bc6179c9602787a9219c56744913252830cc3c9c0c28dca74547d` |
| `boot_hold4_newfd.img` | `8e5a2491f991ae8816596122ebf12743a392a7b89a947c6f4d8de841b0951c05` |
| `misc` one-try A correto | `6bc83a1e356034fd84479f6649b713d8a692bf321f4e0a34e75a2c1cb66de5e9` |

A sessão hold4 entrou em A, não mostrou `img_ver[]`, `avb_slot_verify OK!`,
`Synchronous Abort` nem `ELR:`, e caiu silenciosamente para B; boots seguintes
mostraram `reset_mode: (8)-(cm4_watchdog_timeout)` e, depois, `(2)-(normal)`.
A sessão anterior abortou em `ELR: 8080201c` com `x0=0x9e000002`:
`ldrh w8, [x0, #0x2]` no loop de iteração de FV do SEC. O endereço runtime é
`0x80800000 + offset bruto do FD`. Isso aponta para o SEC tentando tratar a
região do framebuffer/logobuffer como FV — não para AVB. A divergência entre
`0x9D000000` no BootShim/cboot e `0x9E000000` em `Sec.c`/
`HawaiiPlatformSec.c` precisa ser reconciliada antes de seguir para DXE.

Ciclos executados em 2026-11-28 com o runner mostraram que o `uboot_log` são
16 slots de 256 KiB dentro de 4 MiB: a ordem física e o RTC não são confiáveis.
O runner escolhe o slot mais novo que contém `ANDROID: Booting slot_a`,
ranqueado por `bootup init log success on N times`. Com isso, a imagem
`boot_hold0.img` e a imagem antiga `boot_sec_stages.img` são classificadas como
`key_setup`: `sprd_get_vboot_key()` / `cert_key`, sem `allow_verification_error`,
sem `avb slot verify OK!` e sem entrada no shim. A parada é anterior ao SEC.
`misc` comandado por `bootonce-a` não mudou esse resultado.

Decisão operacional: uma mudança por ciclo. Ordem de prioridade: (1) entender
a parada em `sprd_get_vboot_key()`/`cert_key` e o estado real do marcador de
unlock, (2) corrigir FV/HOB do SEC e unificar o framebuffer, (3) só então
avançar para kernel/payload/userland.

## Consequências

- **Positivas:** Android/B preservado; root confiável dentro do próprio app; diagnóstico do `uboot_log` integrado; execução do shim confirmada em hardware via cor de tela; causa do "azul rápido" reduzida a watchdog.
- **Negativas:** ainda sem boot do menu/UEFI Shell; o desarme do watchdog é específico deste SoC e precisa ser validado em hardware; gravações em A continuam exigindo conferência de hash antes do reboot.
- **Neutras:** nenhum commit/push foi feito; todo o trabalho está em `/home/luan/unixnu/`.

## Próximos passos

1. Rodar `scripts/hawaii-cycle.py` com `HOLD=0` e ler `cycle.json`, sem depender da cor da tela.
2. Se classificar `sec_fv`, corrigir a iteração de FV/HOB e unificar o framebuffer entre BootShim, `Sec.c` e `HawaiiPlatformSec.c`.
3. Se classificar `watchdog`, ajustar o desarme no BootShim antes do primeiro paint.
4. Só após marcadores de firmware/DXE: seguir firmware/menu → payload → DarwinBoot → kernel → storage → userland.

A lógica do runner e a documentação do ciclo vivem neste repositório; os
valores locais (serial, paths, hashes de referência) ficam em config fora dele.

## Atualização 2026-11-28 — AVB self-signed e handoff ao kernel

A imagem Halium de diagnóstico foi montada com kernel/DTB/cmdline stock de B e
ramdisk initramfs Halium oficial, mas sem vbmeta/footer: 29.646.848 bytes, zero
ocorrências de `AVB0`/`AVBf`. Isso reproduziu exatamente a falha documentada no
tutorial de root: `uboot_vboot_verify_img() return error:param->a0=6`
(ERROR_INVALID_METADATA) e bootloop. O logo parado não era, portanto, uma
rejeição de assinatura, mas ausência de metadata para o TrustOS verificar.

Após assinar com `avbtool add_hash_footer` (chave RSA-4096 descartável,
`SHA256_RSA4096`, rollback 2, salt stock, `partition_name boot`, partição de
64 MiB), a imagem passou a ter vbmeta em `0x1c46000` e footer em `0x3ffffc0`.
Com `fastboot set_active a`, o `uboot_log` da sessão A mostrou:

```
avb slot verify OK!
set_root_of_trust succeeded.
merge_dtbo : offset = 0x20 size=0xc9d9
uboot postload
enter mode normal, consume time: 5544ms
```

Sem `a0=6`: o bootloader completou o fluxo e entregou ao kernel. O logo
estático passou a significar parada em kernel/DTB/initramfs, estágio seguinte
ao AVB. `/sys/fs/pstore` estava vazio após o boot, sem console do kernel.

O `misc` one-try A do runner não reproduziu esse caminho: parou em `cert_key`
com dois SCSI errors e sem `sprd_get_all_imgversion`. O `set_active a` produz
`ab_slot_flag is 0` e segue para o AVB; o one-try não. O classificador foi
ajustado para não confundir os dois caminhos e para escolher o slot A com mais
marcadores, não apenas a geração mais alta.
