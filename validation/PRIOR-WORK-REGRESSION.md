# Gate 15 — regressão unificada do trabalho anterior (29/11/2026)

`validation/test_prior_work.py` verifica, em um único comando e **sem tocar no
aparelho**, todas as correções feitas nas sessões anteriores. É o teste de
"nada se perdeu" entre a prova do kernel em QEMU e o ciclo de hardware.

## Cobertura

| Área | O que é verificado |
|---|---|
| Kernel/ADT | sha `ee598f17…` do kernel de produção e `88789cb8…` da ADT hawaii |
| Gate 13 | `results/step13.json` PASS com os 4 marcos (`arm_init`, `_machine_startup`, `bsd_init`, primeiro `_printf`) e `semi_hit=true` |
| Ferramentas de sonda | patcher com `--semihosting`/`--site-va`, runner com `-semihosting-config`, ADT QEMU-only sem nó `wdt` |
| Patches nativos | os 4 patches (`platform-sleep`, `source-crypto`, `disable-trust-cache`, `native-dt-max-cpus`) existem e estão em `series` |
| Config de produção | `hawaii_defconfig` com `NATIVE_AES=n`, `CRYPTO_BOOTSTRAP="source"`, `TRUST_CACHE_RUNTIME=n`; `board.toml` e os dois `unixnu.toml` com `cpus=1 kt_fixed_zones=120 fips_mode=320` |
| Pack/payload | `pack_unixnu_boot.py` preserva os slots stock; DTB em `0x2125800` byte-idêntico ao stock; kernel embarcado no FAT com o sha esperado |
| AVB | `build_gate6_payload.py` usa `halium/avbtool.py add_hash_footer` (não o footer proprietário); `test_avb_layout.py` PASS no candidato |
| `sechdr` | os `0x4000` bytes em `0x11f060` (offset `0x11e860` relativo ao kernel) são idênticos ao `boot_b` stock |
| Classificador | `test_cycle_classifier.py` PASS (synthetic ring + ciclo antigo) e o ciclo `20261129-060214` é selecionado como geração 1799, slot A, `rpmb_read` |
| Harness | caminhos `TREE`/`WORK` corrigidos em `validate.py`, `test_avb_layout.py`, `test_device_state.py`, `test_cycle_classifier.py` |
| Aparelho | `results/step12.json` PASS, `boot_b=9af73f3d…`, hashes do ciclo autoconsistentes — tudo lido de arquivos, sem adb |
| Histórico | commit `2bec3dd` existe, `AGENTS.md` tem a tabela de gates e o workaround `.git/objects-new`, relatório `REGRESSION-20261129-055919.md` e nota Dontpad presentes |

## Correção encontrada pelo teste

A primeira execução do teste falhou em `sechdr_preserved`: o candidato tinha
`0xff` em `0x11f060`, enquanto o `boot_b` stock tem o cabeçalho de segurança e
o certificado ali. Isso explica o ciclo `20261129-060214-GATE13-FULLBOOT`: a
boot A parou logo após `cert_key`, sem `sprd_get_all_imgversion()`/`img_ver[]`,
enquanto a boot B (stock) seguiu até `avb slot verify OK!`.

`scripts/build_gate6_payload.py` agora copia `0x4000` bytes do `boot_b` stock
para esse buraco não usado do shim+FD e **recusa** sobrescrever se o trecho não
estiver todo `0xff`. O candidato regenerado é:

- `boot_kernel_payload_avb.img` — `b122a30fbc31e39edaf89d097aa61c7ea2146cf13586d42b337c657785d33987`

`test_avb_layout.py` continua PASS: footer 1.0, DTB stock em `0x2125800`,
vbmeta SHA256_RSA4096/rollback 2/salt stock. Nenhum bootloader foi gravado com
esta imagem ainda; gate 8 permanece aberto até o próximo ciclo com markers
`UNIXNU:`/`DARWINBOOT:`.

## Como rodar

```sh
cd /home/luan/unixnu/hawaii-unixnu/.local/work/restart-hawaii/validation
python3 test_prior_work.py          # JSON completo, rc=0 quando tudo PASS
python3 validate.py 15              # grava results/step15.json
python3 run_regression.py           # todas as gates, incluindo a 15
```
