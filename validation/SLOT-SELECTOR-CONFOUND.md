# Confundimento do seletor de slot (gate 18)

## 1. Evidência do histórico

A sessão antiga que chegou ao AVB não foi bootada com o `misc` one-try do
runner. A imagem `boot_hold0_stocklayout_signed.img` (`73b44e86…`) foi gravada
em `boot_a` por `dd` com root e bootada com `fastboot set_active a`
(mensagens 4255, 14288 e 14346 do histórico). O log circular mostra, para a
geração 1786:

```
ANDROID: Booting slot_a
cert_key
sprd_get_all_imgversion: ab_slot_flag is 0
sprd_get_all_imgversion: rpmb read blk 65534 successful
vboot_ver_info->img_ver[0] = 0x2 ...
avb slot verify OK!
set_root_of_trust succeeded.
merge_dtbo : offset = 0x20 size=0xc9d9
```

O runner atual (`scripts/hawaii-cycle.py`) escreve o par
`SLOT_A_ONETRY = (0x001F, 0x009E)`, ou seja A com `successful_boot=0` e B com
`successful_boot=1`. Em todos os ciclos gerados por ele, o boot A mais novo
termina assim:

```
ANDROID: Booting slot_a
cert_key
dumpHex:32 bytes  (o dump vem do OTP; aparece em boots bons e ruins)
 SCSI Command error, sense data=0x6   (ruído neste board)
boot count 484
bootup init log success on 1802 times
```

Não há `sprd_get_all_imgversion: ab_slot_flag is ...`, `img_ver[]`, AVB,
`set_root_of_trust`, `UNIXNU:` nem `DARWINBOOT:`. No mesmo log, o boot B com
`successful_boot=1` imprime `ab_slot_flag is 1` e segue pelo RPMB/AVB.

Varredura dos 16 slots de todos os logs salvos: 81 sessões B com `cert_key`
têm `ab_slot_flag` (zero exceções); 123 sessões A antigas têm, 51 sessões A
recentes não têm. O comportamento é específico do slot A no caminho one-try.

## 2. Conclusão

`cert_key` executou; o que falta é a chamada a `sprd_get_all_imgversion()`.
Ela só aparece quando o slot escolhido tem `successful_boot=1`. Com o one-try
do runner o slot A tem `successful_boot=0`, então o cboot desvia antes da
leitura de versão RPMB e nunca chega ao BootShim. Por isso nenhuma mudança de
kernel, FD, footer AVB, geometria, modo de reboot ou `sechdr` moveu a parada:
o one-try nunca testou o shim depois da verificação RPMB.

## 3. Regra para ciclos futuros

- Não repetir ciclo one-try A esperando `UNIXNU:`/`DARWINBOOT:`; isso já falhou
  com pelo menos quatro imagens diferentes e é um falso negativo.
- A próxima validação controlada precisa de `successful_boot=1` no slot A,
  obtido pelo mesmo mecanismo do boot histórico (`fastboot set_active a`),
  com `boot_b` verificado antes e depois e recuperação imediata para B.
- O `set_active a` não é substituto routineiro: ele retira o fallback do B e
  pode gerar bootloop se o A falhar. Usar uma única vez, com recuperação
  planejada para B, sem deixar o A ativo.
- Gate 8 continua FAIL até `UNIXNU:` e `DARWINBOOT:` aparecerem na geração
  mais nova do `uboot_log`. AVB OK em slot antigo não fecha o gate.
- Nenhum acesso de escrita ao aparelho é autorizado por este gate.
