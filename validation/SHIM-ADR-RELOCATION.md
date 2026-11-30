# BootShim: ADRs não linkados (gate 19)

## 1. O que o hardware mostrou

Ciclo `20261129-134800-SETCACTIVE-A`, geração 1805, slot A, com a imagem que
estava em `boot_a` (`b122a30f…`) bootada por `fastboot set_active a`:

```
cert_key
sprd_get_all_imgversion: ab_slot_flag is 0
sprd_get_all_imgversion: rpmb read blk 65534 successful
vboot_ver_info->img_ver[0] = 0x2
avb slot verify OK!
set_root_of_trust succeeded.
enter mode normal, consume time: 5367ms
"Synchronous Abort" handler, esr 0x96000021
ELR:    800800c0
```

Nas gerações seguintes o mesmo boot A termina em
`reset_mode: (8)-(cm4_watchdog_timeout)` — o bootloop relatado. Não há
`UNIXNU:` nem `DARWINBOOT:` em nenhuma delas. O boot historical com a mesma
imagem, mas com `misc` one-try (`successful_boot=0`), parou em `cert_key` e
não é evidência sobre o shim (gate 18).

## 2. Causa raiz

`llvm-readobj -r build/bootshim.o` mostra seis relocações não aplicadas:

```
0x0   R_AARCH64_ADR_PREL_LO21 _Payload
0x9C  R_AARCH64_ADR_PREL_LO21 _Payload
0xB0  R_AARCH64_ADR_PREL_LO21 _Payload
0xB4  R_AARCH64_ADR_PREL_LO21 _Head
0x108 R_AARCH64_ADR_PREL_LO21 _Payload
0x10C R_AARCH64_ADR_PREL_LO21 _Head
```

O build fazia `llvm-objcopy -O binary bootshim.o bootshim.bin` direto do
objeto relocável. `objcopy` não aplica relocações: as seis instruções ficam
como `adr xN, #0`, isto é, apontando para o próprio PC. Em hardware,
`adr x4, _Payload` em `0x8008009c` produz `x4 = 0x8008009c`, que não é
alinhado a 8 bytes. O primeiro `ldp x2, x3, [x4], #0x10` do copiador da
firmware, em `0x800800c0`, gera exatamente o alignment fault
`esr 0x96000021` com `ELR: 800800c0`. O shim nunca copiou a UEFI FD.

Isso explica por que AVB/root-of-trust passaram e nada depois apareceu: a
falha está no primeiro código do shim, não no kernel, no FD, no footer ou no
DTB.

## 3. Correção

`scripts/relink_bootshim.py` linka o objeto com `ld.lld -Ttext=0x80080000`
antes do `llvm-objcopy`. O tamanho da seção continua 0x1e0 bytes e só as seis
palavras mudam:

| offset | antes | depois | alvo |
|---|---|---|---|
| 0x000 | `0x10000001` | `0x10000f01` | `_Payload` = 0x1e0 |
| 0x09c | `0x10000004` | `0x10000a24` | `_Payload` = 0x1e0 |
| 0x0b0 | `0x10000007` | `0x10000987` | `_Payload` = 0x1e0 |
| 0x0b4 | `0x10000008` | `0x10fffa68` | `_Head` = 0x0 |
| 0x108 | `0x10000007` | `0x100006c7` | `_Payload` = 0x1e0 |
| 0x10c | `0x10000008` | `0x10fff7a8` | `_Head` = 0x0 |

A imagem corrigida é
`xnu-build/boot_kernel_payload_shimfix_avb.img` (sha
`77bc18573171fc4aaeb678d668c230f9325f03f29b3b5be6f0a74736afc8aaf8`). Ela é
byte-a-byte igual à imagem anterior em `boot_a` exceto nessas seis palavras;
`kslot`, `ramdisk slot`, DTB, FAT e kernel não mudaram. Footer
`avbtool add_hash_footer`, `SHA256_RSA4096`, rollback 2, salt stock, chave
`avb-test-key.pem`.

## 4. Regra para o próximo ciclo

- Não usar o one-try do runner: ele escreve `successful_boot=0` e nem chega ao
  AVB (gate 18). O próximo boot de A precisa do caminho `set_active a`.
- Antes de gravar: `device_status` + `verify_fallback`, backup de `boot_a`,
  hash antes/depois e confirmação explícita. `boot_b` nunca é escrito.
- Depois do boot: recuperar B imediatamente (`set_active b` + reboot), puxar o
  `uboot_log` e classificar pela **geração mais nova**. Gate 8 fecha somente
  com `UNIXNU:` e `DARWINBOOT:` reais nessa geração.
- Se o abort mudar de endereço, a próxima causa é o firmware FD/SEC; se o
  watchdog disparar sem abort, o shim chegou ao SEC e não desarmou o watchdog.
- Nada neste gate autoriza flash: ele é somente leitura e o gate 8 continua
  FAIL.
