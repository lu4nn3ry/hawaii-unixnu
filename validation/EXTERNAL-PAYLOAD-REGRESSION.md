# Gate 11 — boot.img só com stub e payload externo (dica 3 da nota)

## Objetivo

Reduzir o que precisa ser reescrito em `boot_a` quando o kernel muda. O
`boot.img` de teste mantém **exatamente** a geometria do gate 6 (slots de
kernel/ramdisk e DTB no offset stock `0x2125800`), mas o FAT interno fica
vazio: nem `unixnu.toml`, nem `kernel.macho`, nem `.efi`. O payload pesado vai
em uma imagem FAT32/ESP separada (`unixnu-external-esp.img`), destinada a
`userdata` ou SD.

## Artefatos (host-side, nada é gravado no aparelho)

Gerados por `build_stub_external.py` (aceita `WORK_DIR` positional,
`UNIXNU_WORK` e `UNIXNU_ROOT`):

- `boot_stub_external_unsigned.img` — shim+FD no slot de kernel, FAT vazio no
  slot de ramdisk, DTB original.
- `boot_stub_external_avb.img` — mesmo prefixo, assinado com
  `avbtool add_hash_footer --partition_name boot --partition_size 67108864
  --algorithm SHA256_RSA4096 --rollback_index 2 --salt <stock>`; `AVBf` em
  `0x3ffffc0`, tamanho total 64 MiB.
- `unixnu-external-esp.img` — ESP com `EFI/BOOT/BOOTAA64.EFI`,
  `EFI/UniXNU/unixnu.toml` (`default = "ios"` e `[driver]` DarwinBoot),
  `Payloads/{UniXNU,DarwinBoot}.efi`, `Payloads/kernel.macho` e
  `Payloads/kernel.macho.adt`.
- `stub_external.json` — hashes de todos os artefatos para auditoria.

## O que o gate 11 verifica

17 checks em `test_external_payload.py`:

- geometria do cabeçalho (`kernel=4198400`, `ramdisk=30556160`, `page=2048`)
  e DTB no offset stock, com os mesmos bytes do `boot_b.full.bin`;
- prefixo do imagem assinada igual ao não-assinado, footer AVB presente,
  tamanho dentro da partição de 64 MiB;
- FAT interno sem config/kernel/EFI (`mdir -s`);
- ESP com config válida, EFIs presentes e hashes do kernel (`efab719a…`) e do
  ADT (`88789cb8…`) idênticos aos arquivos-fonte;
- manifesto consistente com os artefatos no disco.

## Limite explícito

O gate 11 **não** prova que o FD hawaii consegue montar a partição externa nem
que o DarwinBoot encontra o payload fora do ramdisk passado pelo bootloader.
Isso exigiria um ciclo de hardware, que continua bloqueado pela gate 8 (sem
markers `UNIXNU:`/`DARWINBOOT:` no aparelho) e pelo pré-requisito da nota
(`_bsd_init` ainda não é alcançado em QEMU). Nenhum `RUN-CYCLE` foi solicitado
nem executado.
