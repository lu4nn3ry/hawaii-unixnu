# Gate 4 — resolver build

**Estado: PASS** (29/11/2026)

## Objetivo
Garantir que o build é reproduzível a partir de uma worktree limpa, com
lockfile fixado e status idêntico entre leituras consecutivas.

## Comandos
```
./unixnu defconfig hawaii_defconfig -D <device-tree>
./unixnu fetch -D <device-tree>
./unixnu status --json -D <device-tree>   # duas vezes
./unixnu tree -D <device-tree>
```

## Resultado
| Verificação | Resultado |
|---|---|
| `defconfig` selecionado | `hawaii_defconfig` |
| `unixnu.lock` antes/depois do `fetch` | idêntico |
| SHA-256 do lockfile | `0bbf113d5be71b4c7141f67a82ffeee03ce03e578d03802d5fcca5ecfe0da1a9` |
| SHA-256 do `status --json` | `8aa2e2d1a94ea08f4f10b02f5d8f4d798e351f01381b4ae72c08e38cec33f0e8` |
| Segunda leitura de status | byte-idêntica à primeira |
| `missing` | vazio |
| Componentes | `ArmDTPlatform`, `ArmCpu`, `SoftwareAES`, `XnuPrelink`, `DarwinBoot` |
| Perfil ativo | baseline `ipados-17.7.11-21H461` (temporário) |
| FD canônico | `CLANGDWARF` |
| `tree` | montado com sucesso |

## Notas
A árvore principal suja usa `CLANGPDB` e não serve como referência; o
baseline é a worktree limpa no commit `64f0f84`. A troca para o perfil
`ios-16.7.16-20H392` fica adiada para depois da gate 6, como mudança única.

Evidência bruta: `validation/results/step4.json` (fora do controle de versão).
