# Regressao da missao dontpad — ADT + shim/payload (29/11)

## Contexto

A nota em `dontpad.com/hawaii-unixnu` (lida via `api.dontpad.com/hawaii-unixnu.zip`,
porque o endpoint `.body.json` devolve 429) recomenda dividir o problema:

1. validar XNU/ADT em QEMU antes do hardware;
2. ter cuidado na conversao DTB -> ADT (RAM, CPUs, PSCI, interruptores);
3. contornar `cert_key`/`rpmb_read` com `boot.img` enxuto (so stub UEFI) e
   payload pesado em FAT32/ESP externa.

Os testes abaixo cobrem os tres itens sem gravar no aparelho. O item 1 entrou
na gate 10 (`test_qemu_boot.py`) depois da instalacao de
`qemu-system-arm`/`qemu-efi-aarch64`; ver `QEMU-REGRESSION.md`.

## Artefatos protegidos

| Artefato | Origem | Verificacao |
|---|---|---|
| `adt/hawaii.dtb` | `boot_b.full.bin` @ `0x2125840`, 175402 B | magic `d00dfeed`, `totalsize`, byte-identico ao slice |
| `adt/hawaii.adt` | `make-adt.py` + patch local | 13356 B, RAM `0x80000000+0x200000000`, 8 CPUs, PSCI smc, timebase 19.2 MHz |
| `patches/unixnu/devicetree.py` | copia versionada do gerador upstream | ignora filhos `cpu-map` como CPUs |
| `xnu-build/boot_gate6_unsigned.img` | boot stock com shim+FD | `kernel_size=4198400`, DTB em `0x2125800` |
| `xnu-build/payload_gate6.img` | FAT do ramdisk | `kernel.macho` + `unixnu.toml` (`default="ios"`) |

## Testes

### `test_adt_payload.py` (gate 9, 28 checks)

- DTB: presenca, magic, `totalsize`, identidade com `boot_b`, nos de DRAM/PSCI,
  topologia 6x A55 + 2x A75.
- ADT: parseia inteiro sem sobra, identidade `J120AP`/`sprd,ums9230`, janela
  `darwinboot-memory-size=0x10000000`, DRAM casando com o DTB,
  `unique-chip-id=0x80423209`, `chip-id=0x9230`, 8 CPUs com regs `0..0x700`,
  timebase em todos, `running`/`waiting`, PSCI `arm,psci-0.2` + `smc`.
- Gerador: patch versionado presente e `regen_adt.py` reproduz o ADT commitado.
- boot.img: `kernel_size` enxuto, DTB no offset stock.
- payload FAT: `kernel.macho`, `unixnu.toml`, `default=ios`, hash do kernel.

Controle negativo: corromper o `timebase-frequency` do cpu0 (ex.: em
`/tmp/opencode/adt-negctrl/adt/hawaii.adt`) faz `adt_cpu_timebase` falhar —
confirmado.

### `regen_adt.py`

Pipeline determinstico a partir do `boot_b.full.bin`:

1. extrai DTB em `0x2125840`;
2. `dtc -I dtb -O dts`, injeta `timebase-frequency = <19200000>` em `/cpus`,
   `dtc -I dts -O dtb`;
3. copia `scripts/unixnu` do tree do UniXNU para temp dir, aplica
   `patches/unixnu/devicetree.py`;
4. roda `make-adt.py` e compara SHA256 com o artefato, **zerando o campo
   aleatorio `random-seed`** (255 bytes) antes do hash.

Isso e necessario porque `unixnu tree`/`unixnu fetch` (gates 2 e 4) re-materializam
o checkout e descartam patches locais. Na primeira execucao da regressao completa
isso foi detectado: `generator_skips_non_cpu_children` falhou com mtime do gerador
voltando para 28/11. O fix agora vive no repo, nao no checkout.

## Integracao

`validate.py` registra `gate_step9` e `gate_step10`; `run_regression.py`
inclui os steps 9 e 10. Gate 10 valida em QEMU os markers e a execução do
entry do XNU com o mesmo kernel/ADT, sem provar drivers de hardware.
Resultado atual: gates 1-7, 9 e 10 PASS; gate 8 FAIL (sem markers no aparelho).
