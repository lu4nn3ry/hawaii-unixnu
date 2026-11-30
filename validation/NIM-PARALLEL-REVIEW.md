# Revisão paralela NIM — branch `openmapple` (29/11)

Quatro modelos NVIDIA NIM revisaram em paralelo: (1) segurança do ciclo
`set_active a`, (2) próximo passo de instrumentação, (3) mapeamento do guia de
porting do Open Mapple, (4) documentação obsoleta. O que foi **aproveitado** e
o que foi **descartado** está registrado aqui; nenhuma sugestão de MediaTek/LK,
EDL/Qualcomm ou Asahi/m1n1 foi aplicada ao UMS9230.

## 1. Segurança do ciclo — aplicado

| Risco apontado | Ajuste feito em `scripts/hawaii-setactive-cycle.py` |
|---|---|
| `set_active a` pode falhar silenciosamente | `fastboot getvar current-slot` após o comando; aborta se não contiver `a` |
| `set_active b` na recuperação pode falhar | `getvar current-slot` também após B, com aviso explícito no log |
| Backup sem prova de integridade | backups de `boot_a` e `misc` via `dd conv=fsync` + `adb pull`; hashes no `cycle.json` |
| ADB pode não voltar | `wait_online`/`wait_android` com timeout configurável; captura pulada, restauração garantida no `finally` |
| Classificar sessão A de fastboot como boot real | classificador generation-first; sessões `fastboot-only` ignoradas quando existe vboot na janela |
| `boot_b` pode mudar entre checagem e restauração | hash conferido no pre-check, depois do teste e no final (`fallback_ok`) |

Descartado: "watchdog externo para SIGKILL" e "escrever one-try com retry" —
o primeiro está fora do escopo do script, o segundo é o caminho morto do gate 18.

## 2. Próxima instrumentação — ranqueada

1. **Marcador de entrada do loader no primeiro estágio** (maior valor): escrever
   um cookie imediato na região ramoops/pstore e uma linha `UNIXNU: SEC-ENTRY`
   no início do SEC/BootShim, antes de stack/BSS/UART. Prova se o firmware
   próprio recebeu o controle após `enter mode normal` da geração 1806.
2. **Marcadores em cada gate do loader** (`UBOOT-HANDOFF`, `SEC-OK`,
   `DXE-OK`, `BDS-OK`) no mesmo buffer. Localiza a parada sem depender de cor
   de tela nem de UART funcional.
3. **Eco do handoff**: cboot registra endereço de entrada e o firmware responde
   com `UNIXNU: HANDOFF-OK`. Só faz sentido se (1) falhar.

Não aplicar: sugestão de instrumentar `bsd_init` primeiro — o gate 13 já prova
`bsd_init` em QEMU; em hardware ainda não há evidência de que o loader foi
executado.

## 3. Guia Open Mapple — método transferível

| Método do guia | Equivalente no hawaii | Falta |
|---|---|---|
| Um boot-arg por passo, vários empilhados por run, halving no failure | `cpus=1 kt_fixed_zones=120 fips_mode=320` no `unixnu.toml` | halving automatizado |
| Boot-args record de 1 bloco no fim da root, escrito de dentro do iOS | `unixnu.toml` no FAT do ramdisk | bloco persistente gravável sem reflash de `boot` |
| Safe boot que ignora o record | slot B congelado + restauração imediata | desligar GPU/Wi-Fi/BT por arg |
| Log do loader em ramoops, lido após reboot | `uboot_log.bin` (cboot) + `pstore/` do ciclo novo | integração do console do firmware no pstore |
| Backup de boot/lk/GPT antes de escrever | backup de `boot_a` + `misc` + hash de `boot_b` | backup de GPT na automação |
| Nunca comitar firmware/serial/DT do aparelho | config fora do repo | reforçar policy |
| Fastboot entrado com Volume Down preso no `adb reboot` | `bootonce-bootloader` explicou a gen 1807 | apertar a janela depois do logo |

Os agents confundiram Open Mapple com Asahi/m1n1 e sugeriram EDL/bootrom de
Qualcomm — **não aplicável**: Open Mapple é iOS-on-Android (MT6781/SM7150) e o
nosso caminho é Unisoc cboot + A/B slots.

## 4. Documentação limpa

- `scripts/README-cycling.md`: reescrito — one-try marcado como morto,
  `set_active a` como caminho de validação, pstore listado entre os artefatos.
- `validation/PLAN.md`: gate 8 corrigido de "FECHADA" para FAIL; seção com a
  revisão do seletor e a gen 1806/1807.
- `validation/test_external_port_methods.py`: checks agora provam que a 1806
  bootou até o handoff e que a 1807 é armadilha de fastboot, separadamente.
- Histórico de gate (REGRESSION-*.md, stepN.json) mantido: é evidência, não
  documentação prescritiva.

Regra adotada: **one-try não é mais método de bring-up**; documentação que o
apresenta como canônico é defasada e foi reescrita, não apenas anotada.
