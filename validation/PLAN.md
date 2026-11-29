# Restart do port UniXNU hawaii — gates e regressão

Origem: https://unixnu.com/porting/steps (8 etapas). Executar sempre do core
`/home/luan/unixnu/UniXNU` com `-D <device tree>`. Working tree limpo usado:
`.local/work/restart-hawaii` (worktree detached em `bdb0e1e`).
Nada aqui grava no aparelho; só o stage 7+ usa `run_cycle` com confirmação.

Entradas consolidadas (não refazer investigação): `HISTORY-FINDINGS.md` e
`history-today.txt`. Decisão de perfil: `PROFILE-DECISION.md` — manter
`ipados-17.7.11-21H461` como baseline até a gate 4; alvo real
`ios-16.7.16-20H392` (iPhone X, melhor match de RAM/CPU); objetivo futuro
`macos-27.3-26C5035r` arm64 no mesmo device via `os_overrides`.

| Etapa | Tutorial | Gate (teste de regressão) | Estado |
|---|---|---|---|
| 1 | Coletar entradas de hardware | `python3 validation/validate.py 1 --live` — inventário com fontes, props do Android, `/proc/iomem`, tabela de partições, header do `boot_b`, hash do fallback. FALA se faltar campo obrigatório. | **PASS** — 3 warnings conhecidos (UART1, RAM, os_version) |
| 2 | Escolher suporte compartilhado | `python3 validation/validate.py 2` (roda `fetch`/`status`/`tree`/`porting-record check`). | **PASS** — `hawaii: 14 structured areas checked` |
| 3 | Completar repo do device | `python3 validation/validate.py 3` — checklist de arquivos obrigatórios, `board.example` ausente, `board.toml` coerente. | **PASS** |
| 4 | Resolver build | `defconfig` + `fetch` + `status` + `tree` com saídas idênticas ao baseline (lockfile pinned). | **PASS** — lock `0bbf113d…`, status `8aa2e2d1…` repetível |
| 5 | Hardware + firmware | `dtc` do DTS, FD compila com `CLANGDWARF`, tamanho `0x400000`, módulos `UniXNUDxe`/`DarwinBoot`/`UniXNURamDiskDxe`/`DiskIoDxe`/`Fat`/`SimpleFbDxe` no FVMAIN. | **PASS** — FD `e7ef52e2…` (LZMA; strings validadas via `.efi`/FVMAIN.inf, não no binário bruto) |
| 6 | Kernel, payload, bootimg | toolchain instalado, `kernel.macho` buildado, payload com ADT, `boot.img` assinado com AVB; self-test de pack (kernel/ramdisk byte-idênticos, DTB em `0x2125800`). | **PASS** — kernel real `efab719a…`, payload FAT 30 MiB, imagem assinada `a00b0258…`, DTB stock preservado; ver `STEP-06.md` |
| 7 | Bring-up estágio UEFI | 1 ciclo verificado por mudança: backup, `dd`, marker one-try, `uboot_log`, classificador. Classificação mínima: `sec_fv` ou melhor. | **PASS** — ciclo `20261128-204554`, `sec_fv`, fallback intacto (imagem hold0; FD atual ainda sem ciclo) |
| 8 | Menu UniXNU → DarwinBoot → kernel | markers `UNIXNU:` e `DARWINBOOT:` obrigatórios antes de mexer em driver/kernel. | **FECHADA** — nenhum marker em nenhum log |
| 9 | Conversão DTB→ADT e payload enxuto (nota dontpad) | `test_adt_payload.py`, 28 checks + controle negativo. | **PASS** — `91f33e2`, ADT 13356 B, DTB byte-idêntico ao `boot_b` |
| 10 | XNU/ADT reais em QEMU (antes do hardware) | `test_qemu_boot.py`, 17 checks: markers, handoff, sondas azul/magenta. | **PASS** — QEMU 10.2.1, kernel `efab719a…`, ADT `7598840e…`; ver `QEMU-REGRESSION.md` |

Regras de regressão entre etapas:
1. Uma mudança por ciclo; guardar imagem e log anterior antes de mudar.
2. `boot_b` tem hash sagrado `9af73f3d...`; checar antes e depois de qualquer gravação.
3. `fastboot flash`/`erase`/`boot` proibidos no E32; só `dd` a partir do Android.
4. Nenhum marker `UNIXNU:`/`DARWINBOOT:` = não avançar para kernel/userland.
5. Todo resultado vai para `validation/results/<step>.json` com hash das entradas.

## Regressão de hardware observada em 29/11 (no revision do repo)

- `20261129-011445-FD_CLANGDWARF` e o controle `20261129-012009-FD_CLANGDWARF_CTRL`
  (mesma imagem, sha `6bdcb803…`) pararam em `rpmb_read`: `cert_key` sem
  `img_ver[]`/AVB, nenhum `Synchronous Abort`/`ELR`, sem markers. `boot_b`
  intacto nos dois ciclos.
- O melhor ciclo histórico (`20261128-204554`, imagem `hold0`, sha `02fe09cf…`)
  terminou com `ELR: 8080201c` sem `load_fixup_dt` imediatamente anterior:
  salto real para o FD. Não foi o `load_fixup_dt` das sessões anteriores.
- Diferenças conhecidas entre as duas imagens: BootShim 464 → 480 bytes
  (estágios de cor adicionais) e FD trocado; o layout novo mantém o DTB stock
  em `0x2125800`, o antigo punha o DTB após o ramdisk.
- Candidato preparado para isolar uma mudança: `boot_oldshim_newfd_avb.img`
  (sha `66898807…`) = BootShim conhecido + FD `CLANGDWARF`. Ainda não gravado.
- Controle puro `20261129-013052-HOLD0-CTRL` (mesma imagem `02fe09cf…` do
  melhor ciclo histórico) também parou em `rpmb_read`, sem `img_ver[]`/AVB,
  sem abort/ELR e sem markers. `boot_b` intacto. Isso reforça que a parada
  não é causada apenas pelo FD novo; ver `CYCLE-REGRESSION-ANALYSIS.md`.

### Hipótese do reboot (29/11, via adb direto)
Todos os boots A que passaram de `rpmb_read` tiveram `enter boot mode 12`
(`reset_mode (c)-(kernel_crash)`); os ciclos atuais usam `sysrq b` → modo 2
e param em `cert_key` sem `img_ver[]`. A imagem histórica “boa” também falha
quando rebootada com `sysrq b`, então a causa não é a imagem da gate 6.
`SYSRQ-C-REBOOT` (01:53) confirmou `boot mode 12`, e `HOLD0-SYSRQ-C`
(01:55) repetiu a imagem histórica `02fe09cf…` com o mesmo `sysrq c`:
ambos pararam em `rpmb_read`. Imagem e reboot descartados; bloqueio é
estado de RPMB/rollback do aparelho. Gate 8 permanece FECHADA e o port
veta avançar para drivers sem markers. Ver
`CYCLE-REGRESSION-ANALYSIS.md` §7.

### Correção de metadados AVB (29/11)
O footer proprietário de `scripts/avb_sign.py` é inválido para o parser stock:
`a00b0258…` falha `avbtool info_image` embora o DTB esteja correto. Reassinei o
mesmo unsigned com `halium/avbtool.py`: `boot_gate6_avbtool.img` sha
`003fc9b3…`, footer 1.0, vbmeta 0x2151000/0x840. Novo teste de regressão
`validation/test_avb_layout.py` integrado à gate 6 (controle negativo: imagem
antiga falha 12 checks). Detalhes em `AVB-FOOTER-REGRESSION.md`.

Resultado `AVBTOOL-FOOTER` (02:08): imagem `003fc9b3…` com footer correto
voltou ao Android, `boot_b` intacto, mas classificou `rpmb_read` sem markers.
Metadados AVB corretos não bastam; gate 8 segue fechada.

### Gate 9 — regressao da missao dontpad (29/11)
Nota lida via `api.dontpad.com/hawaii-unixnu.zip` (endpoint `.body.json` 429).
Adicionada gate 9 com 28 checks cobrindo conversao DTB->ADT (RAM/8 CPUs/PSCI/
timebase/chips), patch versionado do gerador (upstream e re-materializado pelas
gates 2/4), regeneracao deterministica e layout shim+payload enxuto. Controle
negativo com timebase corrompido falha como esperado. Commit `91f33e2`.
Regressao atual: gates 1-7, 9 e 10 PASS; gate 8 FAIL (sem markers).

### Gate 10 — QEMU com kernel/ADT reais (29/11)
`qemu-system-arm`/`qemu-efi-aarch64` instalados (QEMU 10.2.1). O FE hawaii
deu `Synchronous Exception` no QEMU virt; por isso o teste usa o EFI upstream
buildado com `UNIXNU_EDK2=.../mu_basecore-8f10084c` e o `DarwinBoot.efi`
buildado à parte. Smoke test upstream PASS. O ESP temporário leva o kernel
real e o ADT hawaii; o `UnixNU.efi` imprime os markers e o DarwinBoot entrega
o kernel. Sondas no entry e pré-MMU desenham azul/magenta no framebuffer
(verificado por pixel, 37 linhas cada), provando execução do XNU sem UART
hawaii. Limite observado: sonda em `_bsd_init` não disparou em 35 s; estágio
de userland/kernel tardio não é reivindicado. Ver `QEMU-REGRESSION.md`.
