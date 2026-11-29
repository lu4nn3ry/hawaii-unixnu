# Análise de regressão de ciclo — `boot_clangdwarf_avb.img` (hawaii / UMS9230)

Data: 2026-11-29. Escopo: **somente leitura**. Nenhum acesso a `adb`/`fastboot`/telefone, nenhuma gravação fora de `.local/work/validation/`, nenhum commit.

## 0. Conclusão executiva

A parada reportada acontece **antes da execução do BootShim**. O último marcador de progresso é `cert_key` + o dump de 32 bytes da chave; em seguida vêm dois `Error!handle_scsi_completion(): SCSI Command error, sense data=0x6` e o `boot count`. Não há `sprd_get_all_imgversion()`, `ab_slot_flag`, `rpmb read blk`, `img_ver[]`, `avb slot verify OK!`, `load_fixup_dt_img()`, `Synchronous Abort` ou `ELR:` nesses ciclos. Portanto **nem o shim de 464/480 bytes, nem o FD (antigo ou clangdwarf) chegaram a rodar** — o conteúdo executável do `kernel` field não pode ser a causa direta dessa parada específica.

O diff 464 → 480 bytes é **semanticamente neutro**: quatro `mov #imm` foram trocados por `ldr` de literal pool e dois literais foram acrescentados (+16 bytes). As três pinturas de framebuffer (`HAWAII_STAGE_COLORS`, base `0x9d000000`) já existiam **nas duas versões**, com o mesmo endereço, tamanho e sequência.

A mudança material no `boot.img` é outra: o empacotador preservou o **cabeçalho e a geometria stock** (kernel de ~25,36 MiB, DTB em `0x2125800`), enquanto a imagem conhecida-bom usava kernel de 4 MiB + DTB em `0xc01000`. Há ainda o FD novo (`e7ef52e2…`) e o footer/vbmeta gerado por `scripts/avb_sign.py` em vez do footer AVB padrão.

Padrão de A/B nos logs: **o slot_a falha; o slot_b imediatamente seguinte chega a `avb slot verify OK!`**. Isso é consistente com `boot_b` intacto como fallback.

---

## 1. Diff exato dos 464 vs 480 bytes do BootShim

Arquivos:

| Arquivo | shim | sha256 (shim) | FD | sha256 (FD) |
|---|---|---|---|---|
| `.local/work/xnu-prep/bootshim_fd.bin` | 464 B (`0x1d0`) | `571091adec23a02e…` | 4 MiB | `e1881e0fbc7d5e09…` (embutido na imagem boa) |
| `.local/work/build/bootshim_fd.bin` | 480 B (`0x1e0`) | `46ef4f2a6f2438b9…` | 4 MiB | `e7ef52e2fa2a293e448c6c6b281064544e1d88db9fab070f60f6e76269e4f119` |

Desmontagem: `aarch64-linux-gnu-objdump -D -b binary -m aarch64`. As instruções executáveis ocupam **exatamente os mesmos endereços** (`0x00`–`0x1bc`) nas duas versões. Diferenças byte a byte:

| Endereço | 464 bytes (bom) | 480 bytes (novo) | Efeito |
|---|---|---|---|
| `0x010` | `.quad 0x004001d0` | `.quad 0x004001e0` | ARM64 `image_size` = FD_SIZE + tamanho do shim |
| `0x058` | `.quad 0x004001d0` | `.quad 0x004001e0` | `_CopySize`, usado pelo loop de cópia |
| `0x080` | `mov x0, #0x9d000000` (`d2b3a000`) | `ldr x0, 0x1c0` (`58000a00`) | azul: base do FB via literal |
| `0x088` | `ldr x2, 0x1c0` | `ldr x2, 0x1c8` | azul: contador de pixels mudou de literal |
| `0x0d0` | `mov x0, #0x9d000000` | `ldr x0, 0x1c0` | verde: base do FB via literal |
| `0x0d8` | `ldr x2, 0x1c0` | `ldr x2, 0x1c8` | verde: contador de pixels mudou de literal |
| `0x150` | `mov x10, #0x80000000` (`d2b0000a`) | `ldr x10, 0x1d0` (`5800040a`) | bit 31 do `HCR_EL2` via literal |
| `0x180` | `mov x0, #0x9d000000` | `ldr x0, 0x1c0` | branco: base do FB via literal |
| `0x188` | `ldr x2, 0x1c0` | `ldr x2, 0x1c8` | branco: contador de pixels mudou de literal |
| `0x1c0` | `00119400` (pixels) | `9d000000` (FB base) | literal pool |
| `0x1c8` | `nop` | `00119400` (pixels) | literal pool |
| `0x1cc` | `nop` | `00000000` | padding |
| `0x1d0` | — (fim do arquivo) | `80000000` | literal do `HCR_EL2.RW` |
| `0x1d4` | — | `00000000` | padding |
| `0x1d8`/`0x1dc` | — | `nop` / `nop` | alinhamento até `_Payload` |

### O que **não** mudou

- `code0`/`code1` (`0x00`/`0x04`): `adr x1, _Payload` + `b 0x60`, idênticos.
- `text_offset` (`0x08`): `0x80800000` nos dois; `magic` em `0x38`: `ARM\x64` nos dois; `flags`/reservados: zero.
- `_FdBase` (`0x50`): `0x80800000` nos dois.
- Sequência completa: mascaramento de DAIF (`0x60`), desarme do watchdog `0x644e0000` com chave `0xe551` (`0x64`–`0x78`), `mov x19, x0` (`0x7c`), loops azul (`0x80`–`0x98`), cópia `ldp/stp` de 16 em 16 (`0xa8`–`0xcc`), verde (`0xd0`–`0xe8`), cache clean/ic iallu (`0xec`–`0x13c`), queda EL2→EL1 (`0x140`–`0x17c`), branco (`0x180`–`0x198`), `CPACR_EL1` + `mov x0, x19` + `br x5` (`0x19c`–`0x1b4`).
- `FD_SIZE` continua `0x400000`. O loop subtrai o tamanho do shim de `_CopySize`, então **copia exatamente 4 MiB nos dois casos**.

### `HAWAII_STAGE_COLORS`

As duas versões já tinham as três pinturas. Cada `FBPAINT` escreve `720 × 1600 = 0x119400` pixels de 32 bits = `0x465000` bytes (4,608,000) a partir de `0x9d000000`, com `str w1, [x0], #4` + `subs`/`b.ne` + `dsb sy`. As três juntas escrevem `0xd2f000` bytes. Isso está dentro do FB que o próprio cboot anuncia (`splashimage addr is 0x000000009d000000, fb size is 0xab0000`). A única mudança é *como* a base é obtida (`mov` imediato vs `ldr` de literal) — **nenhuma instrução de pintura foi adicionada** e o endereço é o mesmo `0x9d000000`. Logo, a hipótese "stage colors/FB base nova" está descartada como causa da regressão.

---

## 2. Headers ARM64 e layouts das boot.img

### ARM64 Image header dentro do campo `kernel`

| Campo | 464 B | 480 B |
|---|---|---|
| `+0x00` code0 | `0x10000001` | `0x10000001` |
| `+0x04` code1 | `0x14000017` | `0x14000017` |
| `+0x08` text_offset | `0x80800000` | `0x80800000` |
| `+0x10` image_size | `0x004001d0` | `0x004001e0` |
| `+0x18` flags | `0` | `0` |
| `+0x20..0x38` reserved | `0` | `0` |
| `+0x38` magic | `ARM\x64` | `ARM\x64` |
| `+0x50` `_FdBase` | `0x80800000` | `0x80800000` |
| `+0x58` `_CopySize` | `0x004001d0` | `0x004001e0` |
| `_Payload` (fim do shim) | `0x1d0` (464) | `0x1e0` (480) |

### `boot.img` (todas com 64 MiB = tamanho da partição)

| Campo | bom `boot_hold0_avb.img` | ruim `boot_clangdwarf_avb.img` | candidato `boot_oldshim_newfd_avb.img` |
|---|---|---|---|
| sha256 | `02fe09cf…f463d` | `6bdcb803…b50e3` | `66898807…39ae73` |
| magic / header_version / page | `ANDROID!` / 2 / 2048 | idem | idem |
| `kernel_size` | `0x004001d0` (4,194,768) | `0x0182f010` (25,358,352, **stock**) | `0x0182f010` (stock) |
| `kernel_addr` / `tags_addr` | `0x8000` / `0x100` | idem | idem |
| `ramdisk_size` | `0x00800000` (8,388,608) | `0x008f53fd` (9,393,149, **stock**) | `0x008f53fd` (stock) |
| `ramdisk_addr` | `0x05400000` | idem | idem |
| `os_version` | `0` | `0x16000182` (stock) | `0x16000182` (stock) |
| `dtb_size` | 175,534 | 175,466 (stock) | 175,466 (stock) |
| `dtb_addr` | `0x01f00000` | idem | idem |
| cmdline | `console=ttyS1,115200n8 buildvariant=user` | idêntica | idêntica |
| kernel @ | `0x800` | `0x800` | `0x800` |
| ramdisk @ | `0x401000` | `0x1830000` | `0x1830000` |
| DTB @ | `0xc01000` | `0x2125800` | `0x2125800` |
| `id[16]` | próprio | próprio | próprio (esperado, não funcional) |
| vbmeta `AVB0` @ | `0xc2c000` | `0x2151000` | `0x2151000` |
| footer `AVBf` @ | `0x3ffffc0` | `0x3ffffc0` | `0x3ffffc0` |
| footer | versão 1.0; `vbmeta_offset = vbmeta_size = 0xc2c000`; reservados zerados | versão 0.0; campos em `+8/+16/+24` = `0x2151000`, `0x2151000`, `0x1000`; SHA-256 em `+32..+63` | idem ao ruim |
| sha do DTB | `d4daa83e…` | `9b157c4b…` (= base stock) | `9b157c4b…` |

Observações:

- O ruim/candidato foram gerados por `scripts/pack_unixnu_boot.py`, que **mantém os tamanhos stock no cabeçalho** e preenche os slots com zero até `kernel_slot = 0x182f800` e `ramdisk_slot = 0x8f5800`, deixando o DTB em `0x2125800` (ver `pack_oldshim_newfd.log`). A imagem boa tem geometria diferente: kernel termina em `0x401000`, ramdisk em `0xc01000`, DTB em `0xc01000`.
- Conteúdo útil: ruim = shim novo (480 B) + FD `e7ef52e2…` + 21,16 MiB de padding + FAT 8 MiB + padding + DTB stock. Candidato = shim antigo (464 B) + **mesmo** FD `e7ef52e2…` + o mesmo padding/FAT/DTB stock. A FAT nova contém `EFI/UniXNU/Payloads/kernel.macho` e `default = "ios"` — isso só é consumido depois que o UEFI roda, portanto não explica parada em `rpmb_read`.
- Footer/vbmeta: o ruim/candidato usam o formato simplificado de `scripts/avb_sign.py`, não o `add_hash_footer` padrão. Isso é uma diferença real, mas nos ciclos que chegam ao AVB o U-Boot imprime `Public key … does not match` seguido de `allow_verification_error is 1` e `avb slot verify OK!` — ou seja, **não é o que interrompe os ciclos em questão**.

---

## 3. Evidência dos logs (segmentação por banner U-Boot)

Ciclos relevantes (tempos são os do RTC do aparelho, deslocados em relação ao host):

| Log | ciclo | hora | slot | `cert_key` | `img_ver[]`/AVB | desfecho |
|---|---|---|---|---|---|---|
| `20261129-011445-FD_CLANGDWARF` | 10 | `2026.11.29_09:15:46` | a | sim | não | `cert_key` → 2× SCSI sense `0x6` → `boot count 482` |
| `20261129-012009-FD_CLANGDWARF_CTRL` | 10 | `2026.11.29_09:15:46` | a | sim | não | **idêntico byte a byte ao anterior** (mesmo ciclo físico lido duas vezes) |
| `20261129-012009-FD_CLANGDWARF_CTRL` | 8 | `2026.11.29_09:21:08` | a | sim | não | 2× SCSI sense `0x6` → `boot count 482` |
| `20261129-011445-FD_CLANGDWARF` | 11 | `2026.11.29_09:15:50` | b | sim | **sim** | `avb slot verify OK!`, `set_root_of_trust succeeded.` |
| `20261129-012009-FD_CLANGDWARF_CTRL` | 9 | `2026.11.29_09:21:12` | b | sim | **sim** | idem |

Sequência exata nos ciclos que falham (trecho representativo, linhas 2771–2783 do log ruim):

```
sprd_get_vboot_key(): load_buf is 0x000000009efffe00.
sprd_get_vboot_key(): sechdr_offset is 0x11e860.
sprd_get_vboot_key(): sechdr_addr is 0x000000009f11e660.
cert_key
dumpHex:32 bytes  ab81445eafc8c405cb81d82862476026 / 96cdf0cf0b75db0e5f51c0902b8e6019
Error!handle_scsi_completion(): SCSI Command error, sense data=0x6, ...
Error!handle_scsi_completion(): SCSI Command error, sense data=0x6, ...
boot count 482
```

O dump de `cert_key` é **idêntico** ao dos ciclos bem-sucedidos: a leitura do sechdr/certificado funcionou. O que falta é a etapa seguinte (`sprd_get_all_imgversion()` → RPMB).

Referência boa histórica (`20261128-204554-classificar boot shim ho`, ciclo 5, slot_a): `img_ver[0..31]`, `avb slot verify OK!`, `set_root_of_trust succeeded.`, `merge_dtbo`, `uboot_check_rpmb_key …`, e depois **`Synchronous Abort` / `ELR: 8080201c` / `LR: 80800804` sem `load_fixup_dt_img()` imediatamente antes** — assinatura de salto real para o FD. Os outros ciclos daquele mesmo log que mostram `load_fixup_dt_img(): image is not a fdt` + `ELR: e` são um modo de falha distinto (DTB), não o deste registro.

---

## 4. Hipóteses ranqueadas (uma mudança por ciclo)

### H1 — Alta: falha de UFS/RPMB no slot_a, antes do shim
- **Explica:** último marcador `cert_key`; dois `sense data=0x6`; ausência de `ab_slot_flag`, `rpmb read blk 65534`, `img_ver[]`, AVB, `load_fixup_dt`, abort/ELR. Falha repetida em 09:15:46 e 09:21:08, sempre slot_a; slot_b logo depois chega a AVB OK. `cert_key` idêntico ao dos ciclos bons mostra que o certificate path não é o problema.
- **Não explica:** por que passou a aparecer com a nova imagem (pode ser intermitência/estado do RPMB/sequência de escrita, não conteúdo de código).
- **Teste (1 variável):** regravar **somente** `boot_hold0_avb.img` (sha `02fe09cf…`) no `boot_a` e repetir o ciclo. Se falhar igual → problema de UFS/RPMB/slot, pare de investigar shim/FD. Se passar → siga para H2/H3.

### H2 — Média-alta: geometria do `boot.img` altera a janela de carga do cboot
- **Explica:** é a única mudança de *imagem* anterior à execução do shim. `kernel_size` 4 MiB → 25,36 MiB, ramdisk 8 MiB → 9,39 MiB, DTB `0xc01000` → `0x2125800`. O próprio `pack_unixnu_boot.py` comenta que os tamanhos stock são preservados porque o cboot "walking the kernel_size" localiza o DTB; uma janela de leitura maior pode sobrescrever estado usado por RPMB/TOS ou mudar o caminho de `load_fixup_dt`.
- **Não explica:** existem ciclos com a mesma imagem nova que chegam a AVB OK (p. ex. slot_b após cada falha, e ciclos de slot_a anteriores no mesmo log).
- **Teste (1 variável):** gerar uma imagem com **apenas a geometria da imagem boa** (`kernel_size=0x4001d0`, `ramdisk_size=0x800000`, DTB em `0xc01000`) mantendo shim novo + FD novo. Comparar com o ruim. Variante inversa, igualmente válida: imagem boa com **apenas** o FD trocado.

### H3 — Média-baixa: FD `DEBUG_CLANGDWARF` (`e7ef52e2…`)
- **Explica:** é a mudança de conteúdo executável mais óbvia em relação ao FD `e1881e0f…` da imagem boa; `sprd_get_vboot_key()` lê o sechdr em `0x11e860`, dentro da região do campo kernel.
- **Não explica:** o dump de `cert_key` é idêntico; a falha ocorre antes de qualquer salto para `0x80800000`; ciclos com o mesmo FD new chegam a AVB OK.
- **Teste (1 variável):** imagem com geometria boa + FD novo (isolamento do FD) **ou** imagem boa com shim novo + FD antigo (isolamento do shim). O candidato existente `boot_oldshim_newfd_avb.img` isola o shim, não o FD.

### H4 — Baixa: footer/vbmeta simplificado de `scripts/avb_sign.py`
- **Explica:** diferença estrutural real em relação ao footer padrão da imagem boa (versão 0.0 em vez de 1.0; hash no "reserved"; vbmeta em `0x2151000` em vez de `0xc2c000`).
- **Não explica:** a parada é anterior ao AVB; quando o AVB é alcançado ele termina em `OK!` (com aviso de chave, esperado por `allow_verification_error=1`).
- **Teste (1 variável):** assinar o mesmo unsigned com `avbtool add_hash_footer --algorithm SHA256_RSA4096` e repetir.

### H5 — Descartada: `HAWAII_STAGE_COLORS` / FB base `0x9d000000`
Ambos os shims pintam azul/verde/branco no mesmo endereço com o mesmo tamanho; a diferença é apenas `mov` → `ldr` e +16 bytes de literal pool. Não há variável nova aqui para testar.

### H6 — Baixa: metadata de rollback/RPMB do slot_a (bloco 65534 vs 65532 do slot_b)
- **Explica:** seletividade slot_a/slot_b; o slot_b imprime `ab_slot_flag is 1` e lê bloco 65532, enquanto o slot_a leria 65534.
- **Não explica:** a imagem boa histórica também bootou slot_a e passou.
- **Teste (1 variável):** alternar a mesma imagem conhecida-bom entre slot_a e slot_b, comparando `img_ver[]` e o valor de rollback (somente leitura; não alterar o RPMB).

---

## 5. Recomendação de qual imagem testar primeiro

**Não comece pelo candidato `boot_oldshim_newfd_avb.img`.** Comece pela **outra**: `boot_hold0_avb.img` (sha `02fe09cf4e0f037bd7fe60b463eb6445e6415860af278e84c910c1fdf07f463d`) no `boot_a`, repetindo o mesmo procedimento de energização/captura. Justificativa: a falha é pré-shim; esse teste elimina de uma vez shim, FD, payload, geometria e assinatura, e responde à pergunta "é a imagem ou é o slot/UFS?".

Se o controle bom passar (falha é dependente de imagem), a ordem de maior informação por ciclo é:

1. `boot_oldshim_newfd_avb.img` (sha `66898807…`, **já existe**): única variável = os 16 bytes do shim. Como o diff é semanticamente neutro, a expectativa é continuar falhando; serve para fechar H3-shim.
2. **A construir**: `boot_hold0_avb.img` com **apenas o FD novo** `e7ef52e2…` (ou, equivalentemente, ruim com apenas a geometria boa restaurada): isola FD vs geometria — é o teste que realmente separa H2 de H3.
3. Só depois repetir `boot_clangdwarf_avb.img` para medir intermitência.

`boot_drytest_avb.img` não é um probe útil: contém `dummy-kernel.macho` de 4 bytes e serve apenas ao teste de empacotamento.

---

## 6. Segurança que deve ser verificada em `boot_b`

- `boot_b` é o **fallback Android** e não deve ser gravado em nenhum destes testes. Os logs mostram que, após cada falha em slot_a, o ciclo seguinte em **slot_b** alcança `avb slot verify OK!` e `set_root_of_trust succeeded.` — essa rota de escape precisa continuar existindo.
- Antes e depois de cada ciclo, em somente leitura, comparar o `boot_b` do aparelho com o dump local `.local/work/boot_b.full.bin` (sha256 `9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce`) e conferir que `vbmeta_b` não foi alterado.
- Confirmar que o rollback do slot_b continua coerente (`img_ver[0..13] = 0x2` nos ciclos bons) e que `set_active`/`misc` não deixou o aparelho preso em slot_a com `tries` esgotado.
- Não interpretar `boot_b: Public key used to sign data does not match key in chain partition descriptor` como rejeição: com `flash.locked=0`, `vbmeta.device_state=unlocked` e `allow_verification_error is 1`, o U-Boot segue e imprime `avb slot verify OK!`. O que prova salto para o payload é `Synchronous Abort`/`ELR:` (ex.: `ELR: 8080201c`), não a mensagem de chave.

---

## Apêndice — hashes de referência

| Artefato | sha256 |
|---|---|
| shim 464 B (bom) | `571091adec23a02e238c1f8f4cc01548bf0794a4c909bb8af1b6ac6ce3b8f9bd` |
| shim 480 B (novo) | `46ef4f2a6f2438b9f46bd8f4035f59c5cc7ab00c38532d305ab52d5793c8cb26` |
| shim antigo + FD novo (kernel field) | `4194768` bytes; prefixo `571091adec23a02e…` |
| FD clangdwarf | `e7ef52e2fa2a293e448c6c6b281064544e1d88db9fab070f60f6e76269e4f119` |
| `boot_hold0_avb.img` | `02fe09cf4e0f037bd7fe60b463eb6445e6415860af278e84c910c1fdf07f463d` |
| `boot_clangdwarf_avb.img` | `6bdcb803ecdd44f650bd604d0f2296b48120d95b07a7d086a1b1951c369b50e3` |
| `boot_oldshim_newfd_avb.img` | `66898807406a35e2dd4fd997c8764440e9c01381f8fa1c42962f92604639ae73` |
| dump local de `boot_b` | `9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce` |

---

## 7. Correlação com o modo de reboot (achado em 29/11, via adb direto)

Lendo o `uboot_log` circular direto do aparelho com `adb shell` + root
(`dd if=/dev/block/by-name/uboot_log | strings`), as 10 tentativas de
`ANDROID: Booting slot_a` registradas se dividem assim:

| Boot A | `enter boot mode` | `sprd_get_all_imgversion()` | `rpmb read blk` | `avb slot verify OK!` |
|---|---|---|---|---|
| #01,#02,#03,#05,#06,#08 | 4 | não | não | não |
| #04,#07 | **12** | **sim** | **sim (65534)** | **sim** |
| #09,#10 | 2 (sysrq `b`) | não | não | não |

Nos boots B: modo 2 passa (`img_ver[]`, `rpmb read blk 65532`, AVB OK),
modo 4 não passa. Ou seja, **o slot A só completa a leitura RPMB quando o
reboot anterior foi um kernel crash (`reset_mode (c)`, boot mode 12)**.
Com reboot normal (`reset_mode (2)`, modo 2, gerado por `sysrq b` no
`hawaii-cycle.py`), o U-Boot imprime `cert_key` e a chave, emite dois
`SCSI sense=0x6` e reinicia — sem jamais chamar `sprd_get_all_imgversion()`.

Isso explica por que o controle `HOLD0-CTRL` (imagem histórica “boa”)
também parou em `rpmb_read`: a variável não é a imagem, é o gatilho de
reboot usado pelo ciclo. O script padrão usa `echo b > /proc/sysrq-trigger`;
os ciclos históricos que passaram vieram de `reset_mode (c)`.

Experimento `20261129-015306-SYSRQ-C-REBOOT`: cópia do ciclo com
`echo c > /proc/sysrq-trigger` (`SYSRQ-C-REBOOT`), mesma imagem da gate 6.
O `sysrq c` de fato produziu `reset_mode (c)-(kernel_crash)` e
`enter boot mode 12`, **mas o boot A ainda parou em `cert_key`**, sem
`img_ver[]`/AVB. Portanto o modo de reboot é necessário, mas não suficiente:
falta testar a outra variável da combinação histórica.

Ciclo `20261129-015552-HOLD0-SYSRQ-C`: **mesma imagem histórica
`02fe09cf…` + `sysrq c`** também parou em `rpmb_read` (geração 1796),
com `cert_key`, dois `SCSI sense=0x6`, sem `img_ver[]`, sem AVB e sem
markers. `boot_b` intacto. Portanto **nem a imagem/geometria, nem o
gatilho de reboot explicam a parada**: a combinação que passava em 28/11
(holds + kernel_crash) não passa mais. O estado de RPMB/rollback do
aparelho mudou desde então, e não há via segura de leitura/escrita dele
a partir do Android.

Conclusão para o port: a gate 8 continua **FECHADA**. A regra do plano
veta avançar para driver/kernel/userland sem `UNIXNU:`/`DARWINBOOT:`;
a ação correta é parar as gravações em `boot_a`, manter o fallback B e
registrar o bloqueio. Não mexer em header/sechdr/RPMB às cegas.
