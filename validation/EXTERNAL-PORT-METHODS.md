# Métodos de bring-up de outros ports XNU — aplicados ao hawaii (gate 20)

Pesquisa feita em 2026-11-29 depois do ciclo `20261129-140421-SHIM-ADR-FIX`.
O objetivo não é copiar código de outro SoC, mas transformar os **métodos de
prova** usados por outros ports em checks locais e repetíveis aqui.

## Fontes consultadas

| Fonte | O que ensinou |
|---|---|
| `hrihq/hakios-device-cupid#1` (waipio/SM8450) | BootShim.S "raw" do Project-Silicium não tinha o *copy loop* do payload: shim de 112 bytes, `0xB0000000` vazio, boot parava no `Start EBS`. Correção: aplicar o hunk `XNUP`, e checar as **cinco cópias** do endereço (shim, `XnuLoader.h`, DSC, CFLAGS do loader, `MemoryMapLib`). Eles criaram `tools/payload-base-check.py` exatamente para evitar divergência. |
| `UniXNU/UniXNU#329` (iQOO PD2301/SM8475) | FD nu trava no logo; kernel grande (24/56 MiB) não entra, 3 MiB entra. Portas bem-sucedidos (pong/sheng/t970) entregam o payload pelo **ramdisk do boot.img**. Comentário cruza com `DrrrrrrZM/UniXNU-pd1936` (SM8150): `ramdisk_size` precisa ser 0, kernel field só aceita 3–4 MiB, e `bootonce-bootloader` demonstra que o estado do `misc` decide se a imagem roda ou cai no fastboot. |
| `UniXNU/UniXNU-sheng#143` (sheng 12 GiB) | `fastboot ... Booting OKAY` **não prova** que o aparelho saiu do fastboot: 29 ms depois o `getvar product` ainda respondia. Medir o estado do USB após o reboot, não o texto do fastboot. O mesmo issue mostra que o boot vem em pedaços (header/flags/DTBs), e que só a combinação completa tirou o tablet do fastboot. |
| `mouseos/xnu_bootshim_benesse_a04br3` (MT8167) | Shim LK→XNU com diagnóstico por cor, watchdog ainda armado, "kernel entry observado ≠ OS funcionando". Separa claramente entry do kernel de memória/IRQ/storage funcionando. |
| `Project-Silicium/Mu-Silicium#2182` e `oosexgang/hakios-xnu-kernel#59` (onyx/SM8735) | Firmware e loader sobem, mas a plataforma não traz clocks/RPMh sem PEI; XNU funciona em QEMU e trava no hardware. Reforça: QEMU PASS não é boot PASS. |
| `UniXNU/UniXNU#316` (citado por #143) | verified-root/assinatura de política impede o primeiro boot mesmo com a imagem correta. |
| `open-mapple.pages.dev` (2026-11-29; realme 8i/`spaced`, MT6781, MediaTek) | Projeto separado, **não aplicável ao UMS9230**: não existe port Unisoc e o `mtkloader`/LK não são o nosso cboot. Ainda assim o guia formaliza métodos que podemos copiar: (1) um argumento de boot por passo de hardware, vários empilhados numa única run, com halving no failure; (2) boot-args record de 1 bloco no fim da root, escrito de dentro do iOS, para trocar argumentos sem regravar `boot`; (3) safe boot que ignora o record e desliga GPU/Wi-Fi/BT; (4) `SplitBoot` com menu volume+power e fallback Android, em vez de depender de `fastboot set_active`; (5) log persistente em ramoops lido após o reboot; (6) backing up de `boot`/`lk`/GPT antes de qualquer escrita e recusa de largar firmwares ou dados pessoais no repo. O guia também registra a mesma armadilha nossa: segurar Volume Down durante `adb reboot` entra no fastboot quando o boot de XNU era esperado. |

## O que o nosso ciclo `20261129-140421-SHIM-ADR-FIX` mostrou

A imagem corrigida foi gravada em `boot_a` e o sha confere (`77bc1857…`).
O log circular mostra **duas** sessões A relevantes, e confundi-las leva a
diagnóstico errado:

- geração **1806**, `2026.11.29_22:05:44`, `enter boot mode 2`:
  `cert_key` → `ab_slot_flag is 0` → `img_ver[]` → `avb slot verify OK!` →
  `set_root_of_trust succeeded.` → `merge_dtbo` → `uboot postload` →
  `enter mode normal`. Não há `Synchronous Abort`, nem `ELR: 800800c0`.
  Essa é a execução real da imagem corrigida: o relink das seis ADRs removeu
  o alignment fault da geração 1805. O cboot entregou ao kernel;
- geração **1807**, `2026.11.29_22:07:27`, `enter boot mode 4`: só
  `ANDROID: Booting slot_a`, LCD/logo e `bootup init log success`. É a
  tentativa de recuperação que caiu no fastboot (`bootonce-bootloader`).
  Não é evidência sobre o shim.

O gate 8 continua **FAIL**: nenhuma geração recente mostrou os banners
persistentes `UNIXNU:`/`DARWINBOOT:`; o handoff da geração 1806 prova que o
bootloader terminou, mas o primeiro marcador do firmware/payload nunca apareceu.
A tela vermelha não é usada como evidência: não se pode ler nela o `FBPAINT`
do shim sem prova de que o shim escreveu. O classificador agora ignora sessões
A que só entraram em `boot mode 4` quando existe uma sessão A com vboot na
mesma janela; se não existe, classifica como **`fastboot_stall`** em vez de
`rpmb_read`.

O `getvar current-slot` e o `fastboot reboot` devolveram `reap_urb(0) failed`
como em vários ciclos históricos; o erro de protocolo do host não impediu o
boot da geração 1806. O `misc.before` com `bootonce-bootloader` explica a
sessão 1807, não a 1806.

## Mapeamento para o hawaii

| Método externo | Equivalente aqui | Check no gate 20 |
|---|---|---|
| payload base consistente em todas as camadas | `FD_BASE=0x80800000`, `FD_SIZE=0x400000`, shim de 480 bytes, `bootshim_fd.bin`, kernel slot do bootimg, FAT no ramdisk | `payload_base_consistent`, `kernel_slot_layout_preserved`, `dtb_bytes_preserved` |
| shim sem copy loop / ADRs não linkados | gate 19 + `adr x4/7/8`, `ldp/stp`, `br x5`, `_FdBase=0x80800000` | `shim_copy_loop_present`, `gate19_still_pass`, `fixed_image_sha256` |
| `bootonce-bootloader` / slot retry | `misc` com comando ASCII em `0x00`, A/B em `0x80c/0x80e`, CRC em `0x81c` | `bootonce_trap_detected`, `clean_misc_generated` |
| `getvar OKAY`/`boot mode 4` não prova boot | geração 1806 é o boot real; geração 1807 é a armadilha do fastboot | `late_a_is_fastboot_stall`, `cycle_vboot_reached_no_abort`, `fastboot_okay_is_not_boot` |
| payload pelo ramdisk | `unixnu.toml` + `Payloads/kernel.macho` no FAT do ramdisk | `ramdisk_payload_present`, `payload_args_gate13_batched`, `toml_matches_gate6_copy` |
| FD grande trava | FD de 4 MiB no limite empírico (3 MiB passa, 24 MiB trava em outros ports) | `fd_size_at_empirical_limit` |
| beacon por cor | `FBPAINT` azul/verde/branco; RGB565 pode enganar, então a cor não fecha gate | `screen_colour_not_used_as_proof` |
| QEMU não é hardware | gate 13 prova `bsd_init` em QEMU; gate 8 exige markers reais | `gate8_not_claimed_closed`, `kernel_matches_gate13` |
| Open Mapple: um argumento por passo, vários empilhados | `cpus=1` (topologia), `kt_fixed_zones=120` (kalloc), `fips_mode=320` (corecrypto) já viajam juntos no `unixnu.toml` | `payload_args_gate13_batched` |
| Open Mapple: boot-args sem reflash | aqui o equivalente é o `unixnu.toml` dentro do FAT do ramdisk; trocar argumentos não regrava o kernel | `ramdisk_payload_present`, `toml_matches_gate6_copy` |
| Open Mapple: safe boot / volta garantida | aqui é o par A (`0x009f`, successful_boot=1) + B íntegro; não é `fastboot set_active` | `clean_misc_generated`, `fallback_frozen`, `splitboot_not_applicable` |
| Open Mapple: ramoops após reboot | `uboot_log.bin` de 4 MiB é o nosso anel de 16 slots, capturado depois do reboot | `ramoops_ring_captured`, `cycle_vboot_reached_no_abort` |

## Próximo ciclo (quando autorizado)

O gate 20 **gera** `misc.slot-a-clean.bin` a partir do `misc` atual, sem tocar
no aparelho: comando vazio, `A=0x009f` (`successful_boot=1`), `B=0x009e`
(fallback com uma tentativa), slot `_a` e CRC recalculado. A sequência correta
será: gravar esse `misc` por `dd` com root, `adb reboot` (não `reboot bootloader`),
capturar o log, classificar pela geração mais nova e restaurar B imediatamente.
Nenhuma imagem nova foi gravada neste gate.

O teste `validation/test_external_port_methods.py` (gate 20) transforma cada
linha da tabela acima em check local. Ele também corrige o
`scripts/hawaii-cycle.py` para ignorar sessões A `fastboot-only` quando existe
uma sessão A com vboot na mesma janela: o ciclo
`20261129-140421-SHIM-ADR-FIX` passa a selecionar a geração 1806
(`kernel`, handoff sem abort) e registra a geração 1807 separadamente como
`fastboot_stall`. Antes o classificador escolhia a 1807 e a chamava de
`rpmb_read`, sugerindo repetir a leitura RPMB. O `cycle.json` registra que a
imagem corrigida **foi executada** em A, mas gate 8 permanece FAIL por falta
de banners persistentes.
