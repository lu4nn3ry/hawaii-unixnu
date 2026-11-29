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
| 6 | Kernel, payload, bootimg | toolchain instalado, `kernel.macho` buildado, payload com ADT, `boot.img` assinado com AVB; self-test de pack (kernel/ramdisk byte-idênticos, DTB em `0x2125800`). | **EM EXECUÇÃO** — self-test, AVB, toolchain e `lzfse` PASS; `kernel.macho` em build |
| 7 | Bring-up estágio UEFI | 1 ciclo verificado por mudança: backup, `dd`, marker one-try, `uboot_log`, classificador. Classificação mínima: `sec_fv` ou melhor. | **PASS** — ciclo `20261128-204554`, `sec_fv`, fallback intacto (imagem hold0; FD atual ainda sem ciclo) |
| 8 | Menu UniXNU → DarwinBoot → kernel | markers `UNIXNU:` e `DARWINBOOT:` obrigatórios antes de mexer em driver/kernel. | **FAIL** — geração 1806 entregou ao kernel sem banner; nenhum marker real |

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

### Gate 9 — regressao da missao dontpad (29/11)
Nota lida via `api.dontpad.com/hawaii-unixnu.zip`. Gate 9 com 28 checks: DTB
extraido do `boot_b`, ADT (RAM/8 CPUs/PSCI/timebase/chips), patch versionado
do gerador, regeneracao deterministica e layout shim+payload enxuto.
Controle negativo com timebase corrompido falha como esperado.

### Gate 10 — XNU/ADT reais em QEMU (29/11)
`qemu-system-arm` + `qemu-efi-aarch64` instalados (QEMU 10.2.1). O EFI hawaii
da `Synchronous Exception` no QEMU virt; o teste usa o EFI upstream buildado
com `UNIXNU_EDK2=.../mu_basecore-8f10084c` e o `DarwinBoot.efi` buildado a
parte. Smoke test upstream PASS. O ESP temporario leva o kernel real
(`efab719a…`) e o ADT hawaii regenerado (`88789cb8…`, com `intc`/`wdt`);
markers `UNIXNU:`/`DARWINBOOT:` aparecem e o DarwinBoot entrega o kernel.
Sondas no entry e pre-MMU desenham azul/magenta no framebuffer (37 linhas cada,
verificadas por pixel), provando execucao do XNU sem UART hawaii. 17 checks
PASS. Limite: sonda em `_bsd_init` nao disparou em 35 s, mesmo apos exportar
`intc`/`wdt`; nao reivindicar userland. Ver `QEMU-REGRESSION.md`.

Gate 9 agora cobre os nos exportados (36 checks PASS). Checklist completo da
nota em `validation/DONTPAD-CHECKLIST.md`.

Gate 11 (dica 3 da nota): `boot.img` so com o stub UEFI, FAT interno vazio e
payload pesado em ESP externo de 64 MiB. Gerado por
`build_stub_external.py`, verificado por `test_external_payload.py` (17 checks
PASS: geometria/AVB identicas ao gate 6, DTB bite-a-bite, config/EFIs/kernel/ADT
no ESP). Nao e gravado no aparelho e nao prova montagem da particao externa;
ver `EXTERNAL-PAYLOAD-REGRESSION.md`.

Gate 12 (snapshot read-only): 12 checks PASS. Confirma no aparelho slot `_b`,
Android pronto, root, `boot_b=9af73f3d…` intacto, `boot_a` igual ao imagem
canonica do gate 6 e nenhum ciclo novo desde `20261129-020842`; cruza com os
hashes da nota (ADT, kernel QEMU, manifesto do payload externo). Nao grava
nada; ver `STATUS-SNAPSHOT-REGRESSION.md`.

Estado: gates 1-7, 9-20 PASS; gate 8 FAIL (sem markers no aparelho).

## Método de seleção — revisão 29/11 (one-try morto)

O runner one-try (`0x001f`, `successful_boot=0`) **não é mais usado**: o gate 18
provou que 26/27 boots A recentes param em `cert_key` sem `img_ver[]`, antes do
AVB e do shim. O caminho válido é `fastboot set_active a`
(`successful_boot=1`), que na geração 1806 do ciclo
`20261129-140421-SHIM-ADR-FIX` passou por `cert_key` → `img_ver[]` → AVB →
`set_root_of_trust` → `uboot postload` → `enter mode normal` **sem** o abort
do ADR corrigido no gate 19. A geração 1807 seguinte é só o fastboot
(`bootonce-bootloader` de `adb reboot bootloader`), não a execução da imagem.

Seguindo o guia de porting do Open Mapple (passo 1), o que falta é ler o log
do loader em `console-ramoops-0` após o reboot — nunca coletamos o pstore
desses ciclos. O próximo ciclo usa `set_active a` + ramoops e restaura B.
Ver `scripts/README-cycling.md` e `EXTERNAL-PORT-METHODS.md`.
