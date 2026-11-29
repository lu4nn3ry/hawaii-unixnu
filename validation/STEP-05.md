# Gate 5 — hardware e firmware

**Estado: PASS** (29/11/2026)

## Objetivo
Confirmar que o DTS compila e que o firmware compila com `CLANGDWARF`
no tamanho esperado, contendo todos os módulos necessários no volume.

## Comandos
```
dtc -I dts -O dtb -o <tmp>/hawaii.dtb dts/hawaii.dts
./unixnu firmware -D <device-tree> --uefi <Mu-Silicium> --clang-bin <EDK2 clang>
```

## Resultado
| Verificação | Resultado |
|---|---|
| `dts/hawaii.dts` compila com `dtc` | sim (apenas warnings de formato de `unit-address`) |
| DTB gerado | 7.902 bytes |
| Toolchain do firmware | `CLANGDWARF` (não `CLANGPDB`) |
| FD `SILICIUM_UEFI.fd` | 4.194.304 bytes (`0x400000`, bate com `FD_SIZE`) |
| SHA-256 do FD | `e7ef52e2fa2a293e448c6c6b281064544e1d88db9fab070f60f6e76269e4f119` |
| Módulos no FVMAIN | `UniXNUDxe`, `DarwinBoot`, `UniXNURamDiskDxe`, `DiskIoDxe`, `Fat`, `SimpleFbDxe` |

## Observações
- O FD final é comprimido com LZMA (`FVMAIN_COMPACT`), por isso as strings
  dos módulos não aparecem no binário bruto. A presença foi confirmada nos
  `.efi` compilados e no `FVMAIN.inf`.
- O candidato histórico `fd_tested.bin` (17/11) tem SHA-256
  `e1881e0fbc7d5e09209eb42647494d487091fae4a82192a31ec89d5564ee582b` e
  difere byte-a-byte do FD atual. Nenhum dos dois foi bootado nesta rodada;
  a comparação funcional depende do ciclo de hardware da gate 7.

## Ajustes host necessários
Dois pontos do core foram corrigidos localmente e documentados fora do repo:
o toolchain passa a ser inferido do campo `fd` do `board.toml`, e os campos
canônicos `{mu_plus}` / `{mu_oem_sample}` passam a resolver para os
subdiretórios do checkout Mu-Silicium. O `board.toml` permanece inalterado.

Evidência bruta: `validation/results/step5.json`,
`validation/gate5-firmware-clangdwarf.log` (fora do controle de versão).
