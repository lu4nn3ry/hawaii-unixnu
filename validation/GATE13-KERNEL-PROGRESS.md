# Gate 13 — `arm_init` e `bsd_init` provados em QEMU (29/11/2026)

Gate 13 fecha o pré-requisito da nota Dontpad: **não gravar `boot_a` antes de
DarwinBoot passar do `arm_init` e do `bsd_init` em emulação**. A prova não é
cor de tela nem marker de bootloader: cada marco é uma cave de semihosting
(`mov w0,#0x20026; mov w1,#0x4244; hlt #0xf000`) injetada numa **cópia** do
kernel. O QEMU imprime `Unsupported SemiHosting SWI 0x20026` com o PC físico
da cave quando aquela instrução executa.

## Kernel validado

- sha256 `ee598f17aaf14c9404d894629c3ec310ca7ec84a257924d0663d8a71acfe9892`
- ADT de produção `88789cb89b1d3522df9fae5a8c9afc5860683908e7beb5b5f6a7212337f12f03`
- ADT QEMU-only `276e1aa8afa08b0b996976d04022cdab7c00d86984dfce65ac48fc717c4f6e56`
  (derivada da de produção, removendo apenas o nó `wdt` que o `virt` não tem)

Marcos (todos PASS, ~17 s por sonda):

| Marco | VA | Significado |
|---|---|---|
| `arm_init_entry` | `0xfffffff007a16e14` | entrou em `_arm_init` |
| `machine_startup` | `0xfffffff007427d38` | chegou a `_machine_startup` |
| `bsd_init_entry` | `0xfffffff0076f41b8` | entrou em `_bsd_init` |
| `bsd_init_printf` | `0xfffffff0076f420c` | primeiro `bl _printf` de `_bsd_init` |

Boot args: `-v serial=3 cpus=1 kt_fixed_zones=120 fips_mode=320`. A ADT de
produção tem oito CPUs, mas só `cpu0` está `state=running`; sem `cpus=1` o
`_ml_parse_cpu_topology()` espera quatro e não retorna. `kt_fixed_zones=120`
evita o assert em `kalloc.c`. Como a ADT e o kernel são os mesmos no hardware,
esses três args também foram enviados no `board.toml` e no `unixnu.toml` dos
payloads — não são apenas artifícios de QEMU.

## Três paradas reais do kernel host corrigidas

1. `FIPS Kernel POST Failed` em `corecrypto_kext_start()`: o provider compilado
   dentro do kernel não tem o Mach-O do kext Apple. `fips_mode=320`
   (`NOINTEG|NOPANIC`) é o único modo aceito pelo patch
   `source-crypto-early-bootstrap.patch`.
2. `image4 interface not available` em `trust_cache_runtime_init()`: não há
   `image4if`/`amfi` no UMS9230. Trocar só o `#if` não funcionou — o
   `-DXNU_NATIVE_TRUST_CACHE=0` do build script não venceu e o `startup.o`
   continuava chamando as funções. `disable-trust-cache-runtime.patch` remove
   o bloco inteiro do fonte.
3. `kperf_init_early()` dormia para sempre em `ml_wait_max_cpus()`: no DT
   platform não existe `AppleARMSMP`/`IOCPU` chamando `ml_set_max_cpus()`.
   `native-dt-max-cpus.patch` devolve `machine_info.max_cpus` quando o valor
   nunca foi inicializado.

Atenção de build: ao trocar patches é preciso remover `startup.o`,
`prng_random.o` e `machine_routines_common.o` de
`build/xnu/ios-obj/DEVELOPMENT_ARM64_BCM2837/osfmk/DEVELOPMENT`, senão o kernel
novo sai com hash idêntico ao antigo.

## Geração de artefatos — duas correções de pipeline

- `scripts/build_gate6_payload.py` assinava com o footer proprietário de
  `scripts/avb_sign.py` (major=0, offsets little-endian). O U-Boot stock exige
  `avbtool add_hash_footer` (major=1, BE64, hash descriptor no vbmeta). O script
  agora usa `halium/avbtool.py add_hash_footer`, rollback 2 e salt stock.
- O `pack_unixnu_boot.py` versionado preserva os slots stock para manter o DTB
  em `0x2125800`; sem isso o `load_fixup_dt_img()` falha logo após
  `set_root_of_trust`.

Artefatos regenerados com o kernel validado:

| Artefato | sha256 |
|---|---|
| `boot_kernel_payload_avb.img` | `b122a30fbc31e39edaf89d097aa61c7ea2146cf13586d42b337c657785d33987` |
| `boot_stub_external_avb.img` | ver `stub_external.json` |
| `unixnu-external-esp.img` | ver `stub_external.json` |

O ciclo `20261129-060214-GATE13-FULLBOOT` com o candidato anterior
(`43da732d…`) parou em `cert_key`: o `sechdr`/cert stock em `0x11f060`
(offset `0x11e860` relativo ao kernel) estava `0xff` no shim+FD. O build agora
preserva `0x4000` bytes do `boot_b` stock nesse buraco não usado; ver
`PRIOR-WORK-REGRESSION.md`.

`test_avb_layout.py` PASS no `boot_kernel_payload_avb.img`: footer 1.0, DTB
byte-idêntico ao stock em `0x2125800`, vbmeta SHA256_RSA4096/rollback 2/salt
stock. Nada disso foi gravado no aparelho; gate 8 continua dependendo de um
ciclo real com markers `UNIXNU:`/`DARWINBOOT:`.
