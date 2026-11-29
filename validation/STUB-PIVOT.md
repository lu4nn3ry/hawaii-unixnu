# Pivô para o stub externo — por que parar de repetir o ciclo integrado

Data: 2026-11-29. Este documento é decisão/registro; **não grava nada no aparelho**.

## 1. Evidência do histórico de ciclos

| Ciclo | Imagem | Estágio | Resultado |
|---|---|---|---|
| `20261129-011445-FD_CLANGDWARF` | `6bdcb803…` | `rpmb_read` | `cert_key` → SCSI sense `0x6`, sem `img_ver[]` |
| `20261129-012009-FD_CLANGDWARF_CTRL` | `6bdcb803…` | `rpmb_read` | repetition byte-a-byte, sem informação nova |
| `20261129-013052-HOLD0-CTRL` | `02fe09cf…` (`boot_hold0_avb.img`, imagem histórica boa) | `rpmb_read` | **controle puro falhou** |
| `20261129-013743-GATE6-REAL-KERNEL` | `a00b0258…` | `rpmb_read` | kernel real não mudou o estágio |
| `20261129-015306-SYSRQ-C-REBOOT` | `a00b0258…` | `rpmb_read` | reboot por crash (`sysrq c`) não mudou |
| `20261129-015552-HOLD0-SYSRQ-C` | `02fe09cf…` | `rpmb_read` | controle + crash, sem mudança |
| `20261129-020842-AVBTOOL-FOOTER` | `003fc9b3…` | `rpmb_read` | footer AVB padrão não mudou |
| `20261129-060214-GATE13-FULLBOOT` | `43da732d…` | `rpmb_read` | kernel validado no QEMU não mudou |
| `20261129-131031-GATE15-SECHDR` | `b122a30f…` | `rpmb_read` | `sechdr` stock copiado, **dump idêntico** |

O marcador que falta é sempre o mesmo: `sprd_get_all_imgversion()` →
`rpmb read blk` → `img_ver[]` → `avb slot verify OK!` → `UNIXNU:`/`DARWINBOOT:`.
Todos os ciclos terminam em `cert_key` + dump + `boot count`, e o Android volta
pelo slot B (`boot_b = 9af73f3d…`) em todos eles.

### Lição do `cert_key`

O dump `ab81445eafc8c405cb81d8286247602696cdf0cf0b75db0e5f51c0902b8e6019`
aparece **em todas as sessões do log circular**, inclusive nas que chegam ao
AVB, e não existe em nenhum dos `boot.img` testados. Ele vem do material de
chave da plataforma (OTP), não do conteúdo da nossa imagem. Portanto:

- **Hipótese `sechdr`/cert corrompido está fechada como negativa.** Copiar os
  `0x4000` bytes stock em `0x11f060` produziu o mesmo dump e o mesmo estágio.
- Trocar kernel, FD, footer, geometria ou modo de reboot não moveu o estágio;
  o controle com a imagem histórica boa também falhou. Insistir na mesma
  família de imagem só desgasta o aparelho.

## 2. Decisão

Parar ciclos com `boot_kernel_payload_avb.img` (payload integrado). A próxima
tentativa em hardware deve usar **outro mecanismo**, não outra variação de
conteúdo: a dica 3 da nota Dontpad (stub mínimo + payload em FAT32/ESP externa).

Artefatos já gerados e cobertos pelo gate 11:

- `boot_stub_external_avb.img` — sha
  `7d55d87c9a55a163c515d680e574022541c3b31fa3c96a49e43a8889c159c8a0`;
  FAT interno sem config/kernel/EFI, DTB stock, assinado com
  `avbtool add_hash_footer`.
- `unixnu-external-esp.img` — sha
  `7998f2e253c1e48c289966df71a57a7d71db6f0ce3237997291a950eabaffc7b`;
  ESP FAT32 com `unixnu.toml`, `BOOTAA64.EFI`, `UniXNU.efi`,
  `DarwinBoot.efi`, `kernel.macho` e `.adt`.
- `unixnu-external-esp-autoboot.img` — sha
  `bccadbd935541b5e1174121e90d005155858d6618a23ebd8ba7757c34dc2e176`;
  **mesmo ESP**, só `unixnu.toml` com `timeout = -1` → `timeout = 10`.

### Descoberta do autoboot

O `unixnu.toml` de produção diz `timeout = -1` porque a placa não tem driver
de teclado; o menu fica esperando para sempre. Em QEMU, com a ESP externa
ligada como disco e o `BOOTAA64.EFI` interno, o log mostra
`UNIXNU: config: loaded …`, o driver `DarwinBoot.efi` externo iniciado e
`UNIXNU: menu: shown … timeout -1 ms` — mas **nenhum** `hand-off to the kernel`.
Com o `timeout = 10` o menu faz `menu: timeout, booting default 0`, entra em
`iOS 16.7.16 (payload externo)` e completa o hand-off. Ou seja: mesmo depois de
chegar ao UEFI, o config de produção não inicializa o iOS sem uma fonte de
input. O gate 17 cobre essa prova.

## 3. Pré-requisitos antes de qualquer novo flash

1. O ESP externo precisa ser estagiado (userdata/SD) e o FD precisa provar que
   **monta a ESP externa em QEMU antes do hardware**, porque o gate 11 só prova
   a estrutura dos artefatos, não o acesso ao payload pelo firmware. A prova do
   gate 17 usa `unixnu-external-esp-autoboot.img`; o hardware deve usar a mesma
   config de autoboot (com `timeout` positivo), não a de `timeout = -1`.
2. O ciclo seguinte deve ser explicitamente `change=STUB-EXTERNAL` e usar
   **somente** `boot_stub_external_avb.img`. Nunca regravar
   `boot_kernel_payload_avb.img` enquanto o gargalo RPMB não mudar de estágio.
3. Verificar `boot_b = 9af73f3d…` e `fallback_ok` antes e depois; `boot_a` é o
   único slot de teste; nunca `fastboot`.
4. O gate 8 fecha somente com `UNIXNU:` e `DARWINBOOT:` reais na geração mais
   nova do `uboot_log`, nunca com `avb slot verify OK!`.
5. O gate 16 (`test_no_repeat_cycle.py`) tem que estar PASS; se um novo ciclo
   integrado aparecer no histórico, ele FAIL e o ciclo é considerado inválido.
   A única exceção é o ciclo de controle `20261129-134800-SETCACTIVE-A`, feito
   a pedido para validar o caminho com `successful_boot=1`. Ele **não** gravou
   imagem (a mesma `b122a30f…` já estava em `boot_a`), provou que `set_active a`
   chega a `ab_slot_flag is 0` → `img_ver[]` → AVB → `set_root_of_trust`, e
   terminou no abort do BootShim (`ELR 800800c0`, `esr 0x96000021`, gate 19).
   Foi recuperado para B no mesmo ciclo. Não é uma nova tentativa de conteúdo e
   não autoriza repetir o mesmo caminho com a imagem antiga.

## 4. Tentativas encerradas — não repetir

- `HOLD0-CTRL` / `HOLD0-SYSRQ-C`: controle com imagem boa e reboot por crash.
- `GATE13-FULLBOOT`: kernel com `bsd_init` provado em QEMU.
- `GATE15-SECHDR`: `sechdr` stock preservado; dump inalterado.
- Qualquer nova troca de FD/footer/geometria **antes** de provar a montagem da
  ESP externa: não há variável nova sendo testada.
