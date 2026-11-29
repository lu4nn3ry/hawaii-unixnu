# Gate 7 — bring-up UEFI

**Estado: PASS** (29/11/2026)

## Objetivo
Existir ao menos um ciclo verificado em hardware que tenha alcançado SEC/FV
ou estágio superior, com o slot de fallback preservado.

## Critério
Classificação do `uboot_log` circular com `stage` em `sec_fv` ou melhor;
todos os hashes de `boot_b` registrados no ciclo iguais ao valor sagrado.

## Resultado
| Verificação | Resultado |
|---|---|
| Ciclos arquivados | 30 |
| Ciclos classificados | 24 |
| Melhor estágio | `sec_fv` |
| `boot_id` | `20261128-204554` |
| Mudança testada | `classificar boot shim hold0 assinado` |
| SHA-256 da imagem | `02fe09cf4e0f037bd7fe60b463eb6445e6415860af278e84c910c1fdf07f463d` |
| Hashes de `boot_b` no ciclo | todos `9af73f3d…` |

## Observação
O ciclo que alcançou `sec_fv` usou a imagem `hold0`, não o FD `CLANGDWARF`
da gate 5. O gate registra que o hardware já entrega execução ao SEC/FV,
mas o firmware atual ainda precisa do seu próprio ciclo após a gate 6.

Evidência bruta: `validation/results/step7.json` (fora do controle de versão).
