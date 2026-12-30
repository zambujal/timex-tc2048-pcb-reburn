# V2b — sinais do AY no lugar do modulador

A [V2a](../V2a%20rgb/README.md) com uma segunda ficha (CN5), que leva o barramento de dados e os sinais do AY até ao lugar do modulador. Serve para um módulo com um AY-3-8912, ou com um microcontrolador a fazer de AY.

> **Estado:** pistas traçadas por programa e verificadas por um segundo programa (cada sinal numa só ilha; folga mínima de 0,27 mm ao cobre de outros sinais). **O DRC do KiCad ainda não foi confirmado**, e as pistas novas atravessam planos de massa: depois de refazer as zonas convém ver se nenhuma parte da massa ficou isolada.

## CN5

Doze furos em linha, passo de 2,54 mm, em y = 36,8 mm, de x = 38,1 a 66,0 mm.

| Pino | Serigrafia | Rede | Origem |
|---|---|---|---|
| 1 a 8 | D0 a D7 | `D0` a `D7` | barramento de dados do Z80 |
| 9 | BD | `BDIR` | SCLD pino 63 |
| 10 | BC | `BC1` | SCLD pino 7 |
| 11 | 5V | `5v` | alimentação |
| 12 | GN | `ground` | plano de massa |

O relógio do AY vai no pino 8 da CN4 (`AYCLK`, SCLD pino 29), que nesta versão já tem pista.

Notas:

- O SCLD original do TC2048 não comanda `BDIR`, `BC1` nem `AYCLK`; esta ficha só é útil com um CPLD no lugar do SCLD.
- Com a CN5 montada, a caixa de um modulador original assentava em cima dos pinos de dados: as duas coisas não coexistem.
- São 198 troços e 55 vias novas, com pistas de 87 a 160 mm, porque os dados só existem do outro lado da placa. `pistas_novas.png` mostra só o que foi acrescentado.
