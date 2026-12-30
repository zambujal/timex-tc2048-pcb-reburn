# V2 — saída RGB e som

A mesma placa da [V1 original](../V1%20original/README.md), sem nenhuma pista alterada, com uma ficha a mais (CN4) para um módulo de saída RGB no lugar do modulador de RF.

> **Estado:** em curso. A ficha está colocada com as redes atribuídas; **as pistas até ela ainda não estão desenhadas.**

## CN4

Seis furos em linha, passo de 2,54 mm, encostados à borda de baixo da caixa do modulador, do lado de fora (x de 61,0 a 73,7 mm, y = 54,6 mm), à direita do sítio onde, em algumas placas, uma patilha da caixa do modulador é soldada ao plano de massa. Furos redondos de 1,7 mm com broca de 1 mm, para uma régua de pinos.

| Pino | Sinal | Rede | Origem |
|---|---|---|---|
| 1 | R | `R` | SCLD pino 44 |
| 2 | G | `G` | SCLD pino 40 |
| 3 | B | `B` | SCLD pino 41 |
| 4 | BRIGHT | `BRIGHT` | SCLD pino 20 |
| 5 | CSYNC | `CSYNC` | SCLD pino 9 |
| 6 | Som | `TPOUT` | SCLD pino 12, antes do transístor do altifalante |

São sinais lógicos directos do SCLD. A mistura do brilho, os níveis para 75 Ω e a ficha de saída ficam no módulo, que recebe a massa, os 5 V e o vídeo composto pelos furos do modulador (MD1).

A ficha fica fora da caixa metálica do modulador (que assenta na placa), por isso pode coexistir com o modulador original.
