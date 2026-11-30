# Gate 14 — classificador do `uboot_log` circular

Data: 2026-11-29. Escopo: **somente leitura**. Nenhum acesso a `adb`/`fastboot`,
nenhuma gravação fora do worktree, nenhum ciclo de boot.

## Problema

`uboot_log.bin` é um anel de 16 slots independentes de 256 KiB
(`LOG_SLOT_SIZE = 0x40000`). A ordem física dos slots não é cronológica.
Uma leitura anterior atribuiu ao ciclo `20261129-020842-AVBTOOL-FOOTER` linhas
de `avb slot verify OK!` / `set_root_of_trust` de boots **antigos** (gerações
1784/1786, 2026-11-28). O boot real do ciclo é:

| Slot | Geração | Timestamp | Fim da sessão |
|---|---|---|---|
| 8 | 1797 | `2026.11.29_10:09:46` | `cert_key` + `dumpHex:32 bytes`, sem `img_ver[]`/AVB |

A classificação `rpmb_read` ("cert_key executou, mas img_ver[] não apareceram")
estava correta. O defeito estava em `session_lines()`, que ordenava por
`advanced` (contagem de marcadores) antes de `generation`: um boot antigo com
AVB OK podia ser escolhido no lugar do boot atual.

## Correção

- `session_lines()`: chave de seleção passa a ser
  `(generation, advanced, index)`. `advanced` só desempata retries da mesma
  geração.
- `classify()`: `next_action` do estágio `rpmb_read` deixa de sugerir repetir o
  flash e passa a dizer explicitamente que AVB OK em slots antigos não é
  evidência do ciclo e que o pré-requisito `arm_init`/`bsd_init` em QEMU vem
  antes de qualquer nova gravação.

## Teste

`validation/test_cycle_classifier.py` (9 checks com `HAWAII_CYCLE_LOG` apontando
para o `uboot_log.bin` capturado; 3 checks sem ele). O caminho do evidência é
configurável por ambiente e nunca fica versionado:

```sh
HAWAII_CYCLE_LOG=/caminho/para/uboot_log.bin python3 validation/validate.py 14
```

1. anel sintético com slot antigo AVB OK (gen 1796) e slot novo em `cert_key`
   (gen 1797): a seleção deve escolher o slot novo;
2. a classificação sintética não pode conter `avb_ok`;
3. o log capturado deve selecionar slot 8 / gen 1797 / slot A;
4. o estágio deve ser `rpmb_read`, com `cert_key`, sem `imgversion`, `img_ver`,
   `avb_ok` ou `root_of_trust`;
5. o mesmo arquivo deve conter AVB OK em **outros** slots (prova de que a
   distinção importa).

Sem isso, um relatório de gate 8 poderia dizer falsamente que o AVB passou no
hardware e que o gargalo mudou de lugar.
