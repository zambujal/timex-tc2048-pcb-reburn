# V2a — pontos de saída para vídeo, som e cassete

A mesma placa da [V1 original](../V1%20original/README.md) com uma ficha a mais (CN4), que leva os sinais do SCLD até ao lugar do modulador de RF. Serve para encaixar aí um módulo de saída de vídeo (RGB, SCART ou HDMI) em vez do modulador.

> **Estado:** pistas desenhadas e verificadas. Cada pino ligado está na mesma ilha que a sua origem e nenhuma pista nova fica a menos de 0,15 mm de cobre de outro sinal. Três pistas antigas (`D7`, `B` e `TPOUT`) foram desviadas uns décimos de milímetro para dar passagem; as ligações são as mesmas.

## CN4

Nove furos em linha, passo de 2,54 mm, em y = 54,6 mm, de x = 53,3 a 73,7 mm, logo abaixo da caixa do modulador. Furos redondos de 1,7 mm com broca de 1 mm, para uma régua de pinos. Da esquerda para a direita ficam os pinos 9, 8, 7 e depois 1 a 6.

| Pino | Serigrafia | Rede | Origem | Estado |
|---|---|---|---|---|
| 1 | R | `R` | SCLD pino 44 | ligado |
| 2 | G | `G` | SCLD pino 40 | ligado |
| 3 | B | `B` | SCLD pino 41 | ligado |
| 4 | BR | `BRIGHT` | SCLD pino 20 | ligado |
| 5 | CS | `CSYNC` | SCLD pino 9 | ligado |
| 6 | AU | `TPOUT` | SCLD pino 12, antes das resistências do altifalante | ligado |
| 7 | CK | `CPUCLK` | SCLD pino 14 (relógio do Z80, 3,5 MHz) | ligado |
| 8 | RES | `AYCLK` | SCLD pino 29 | reserva, sem pista |
| 9 | TI | `TPIN` | SCLD pino 10 (entrada de cassete) | ligado |

São sinais lógicos de 5 V directos do SCLD. A mistura do brilho, os níveis e a ficha de saída ficam no módulo, que recebe a massa, os 5 V e o vídeo composto pelos furos do modulador (MD1).

Notas:

- O `TPIN` também é comandado pelo circuito da ficha EAR; um módulo que o queira comandar deve entrar por uma resistência em série.
- O pino 8 fica livre. O pino 29 do SCLD original do TC2048 não é usado na placa; com um CPLD no lugar do SCLD pode servir para um sinal extra.
- Os pinos 7, 8 e 9 ficam do lado onde, em algumas placas, uma patilha da caixa do modulador é soldada ao plano de massa. Quem montar o modulador original deve confirmar que não lhes toca.
