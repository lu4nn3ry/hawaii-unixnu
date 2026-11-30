# Gate 12 — snapshot do estado atual e do que a nota fez no aparelho

## Objetivo

Transformar a resposta de "status do port" em algo verificável por regressão,
sem gravar no aparelho. A gate 12 usa o próprio servidor MCP `device_mcp.py`
via JSON-RPC stdio (`device_status`, `verify_fallback`, `list_cycles`) e cruza
o resultado com os artefatos da nota Dontpad no host.

## Invariantes registrados (2026-11-29)

| Campo | Valor esperado |
|---|---|
| ADB/root | online, rooted |
| Slot ativo | `_b` |
| `sys.boot_completed` | `1` |
| `boot_b` (fallback sagrado) | `9af73f3d536c148a32ac56c4c8ccd764e3ff43efcb5ed3be50da98fd8b24bbce` |
| `boot_a` (teste) | `003fc9b3401c0f5193fa9e0a1d05ed1281578f647af09a581541af214629e846` |
| Último ciclo | `20261129-020842-AVBTOOL-FOOTER`, terminado em `2026-11-29T02:10:49` |
| ADT da nota | `88789cb89b1d3522…` (com `intc`/`wdt`) |
| Kernel do QEMU | `efab719ac00bf17f…` |
| Payload externo | manifesto `stub_external.json` consistente com `boot_stub_external_avb.img` e `unixnu-external-esp.img` |

## Checks (12)

1. `device_online`, `device_rooted`, `slot_b`, `android_ready`;
2. `fallback_ok` e `fallback_boot_b_hash` contra a referência sagrada;
3. `boot_a_is_gate6_image` — o hash lido do aparelho é o mesmo do arquivo
   `xnu-build/boot_gate6_avbtool.img` no host;
4. `no_new_hardware_cycle` e `latest_cycle_matches_boot_a` — nenhum ciclo
   posterior ao checkpoint e o último ciclo explica exatamente o `boot_a`
   atual;
5. `dontpad_adt_hash`, `dontpad_qemu_kernel_hash`,
   `dontpad_external_manifest`;
6. `gate8_blocker_recorded` — `results/step8.json` permanece `FAIL` (sem
   `UNIXNU:`/`DARWINBOOT:` no aparelho).

Se um ciclo novo for executado de propósito, os valores do checkpoint devem
ser atualizados em `test_device_state.py`: a gate falha até o snapshot ser
reescrito, o que impede que uma mudança de hardware passe despercebida.

## Limite

A gate **não** grava, não reinicia e não chama `run_cycle`/`restore_b`. Ela
comprova apenas o estado atual e a consistência dos artefatos. Sem aparelho
online retorna `SKIP`, não um `PASS` falso.
