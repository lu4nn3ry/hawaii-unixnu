# Gate 6 — kernel, payload e boot.img

**Estado: PASS** (29/11/2026)

## Objetivo
Produzir um `kernel.macho` XNU real para `hawaii`, embalá-lo no volume FAT
usado pelo BootShim/DarwinBoot e gerar um `boot.img` assinado com AVB, sem
alterar o DTB stock nem o slot de fallback.

## Critério
- toolchain Linux do core completa e `lzfse` disponível;
- `unixnu kernel --skip-prelink` termina com exit 0;
- self-test do empacotador (`pack_unixnu_boot.py`) com kernel/ramdisk
  byte-idênticos e DTB em `0x2125800`;
- AVB `SHA256_RSA4096`, rollback `2`, salt stock;
- o kernel real (não dummy) está dentro do FAT final e o menu usa
  `default = "ios"`;
- gates 1–5 e 7 continuam PASS na regressão completa.

## Resultado
| Verificação | Resultado |
|---|---|
| `kernel.macho` | 18.186.216 bytes, Mach-O arm64 `MH_EXECUTE` |
| SHA-256 do kernel | `efab719ac00bf17f042be4efb32971d34468b389b41f3aa77aba22fbc6ca177e` |
| BootShim + FD (`bootshim_fd.bin`) | SHA `299429e73db5cc305aab48b7bb7253bb9684c945adf7f2c6b7658b90905511aa` |
| FAT final `payload_gate6.img` | 30.556.160 bytes, SHA `323d0c90d9cdd59717256738fdaf94380ba08c3fdddb82ba2f4a40ea1e6c98c6` |
| Imagem não-assinada | SHA `a054f3c0f524fd23d316a2c7a9498466f8b5b4d3e47a7b2a48f98ce2facd9be8` |
| Imagem final `boot_kernel_payload_avb.img` | 67.108.864 bytes, SHA `a00b0258522f05f12e5fda7081d5784232c74abc252195174e1ad2a01166ce89` |
| AVB | `AVBf`, `SHA256_RSA4096`, rollback `2`, salt stock, digest confere |
| DTB no offset stock | `0x2125800`, byte-idêntico ao `boot_b` |
| Menu | `default = "ios"`, entrada com kernel integrado |
| Checks da gate 6 | 20/20 PASS (`validation/results/step6.json`) |

## Ajuste necessário no empacotamento
O slot de ramdisk da geometria stock tem ~9 MiB e não comporta o kernel de
18 MiB; aumentar a imagem ERA proibido porque deslocaria o DTB de
`0x2125800` e quebrava o boot (`image is not a fdt`). A solução adotada
em `xnu-build/build_gate6_payload.py` (fora do repo) redistribui os dois
campos de tamanho do header: o slot do kernel passa a `0x401000` e o da
ramdisk a `0x1d24000`, mantendo a soma exata e, portanto, o offset do DTB.
O BootShim/FD e o `unixnu.toml` são os mesmos das etapas anteriores; só o
tamanho declarado dos slots muda. O FAT é recriado com geometria
`1865×1×32` e o kernel é copiado para `\EFI\UniXNU\Payloads\kernel.macho`.

## Correções locais no core
Três correções foram necessárias no checkout do core e estão documentadas em
`HOST-CORE-FIXES.md`: restauração do corecrypto, remoção de `vfs_conf.o`
obsoleto e definição de `arm64_platform_sleep_hook` em `osfmk/arm64/cpu.c`.
Nenhuma delas altera o working tree do device repo.

## Regressão
`REGRESSION-20261129-013624.md`: gates 1–7 PASS; gate 8 permanece FECHADA
(sem markers `UNIXNU:`/`DARWINBOOT:` em nenhum log). Esta imagem ainda não
foi gravada em hardware; o próximo ciclo de uma mudança é justamente testar
este boot com o kernel real, preservando `boot_b` (`9af73f3d…`).

Evidência bruta: `validation/results/step6.json`,
`xnu-build/gate6-kernel-build.log`, `xnu-build/build_gate6_payload.log`
(fora do controle de versão).
