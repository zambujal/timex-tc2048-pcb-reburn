# V3 — a placa do TC2048 com "addons": RGB, AY e 128K

A mesma placa da [`V1 original`](../V1%20original/README.md), pista a pista, com três fichas/pontes a mais. Com tudo na posição original continua a ser um TC2048 normal; com um CPLD no lugar do SCLD, a ROM do 128K e memórias 4464, passa a ser um Spectrum 128K, sem DivMMC.

*Same board as V1, plus two headers and two solder jumpers. Stock parts: a plain TC2048. With the CPLD SCLD replacement, the 128K ROM and 4464 DRAMs: a 128K Spectrum.*

> **Estado:** desenhada e simulada. O VHDL cabe no CPLD (268 de 288 macrocélulas). **Ainda não foi fabricada nem testada numa placa real.**

## O que há de novo na placa

| Peça | Onde | Para quê |
|---|---|---|
| **CN4** (9 pinos) | no lugar do modulador | `R`, `G`, `B`, `BRIGHT`, `CSYNC`, `TPOUT`, `CPUCLK`, `AYCLK`, `TPIN`: vídeo RGB, som e cassete para um módulo externo (por exemplo RGB→HDMI) |
| **CN5** (12 pinos) | junto ao modulador | `D0`–`D7`, `BDIR`, `BC1`, 5 V e massa: um AY-3-8912 verdadeiro ou emulado |
| **SJ1** (ponte de solda) | junto ao U13 | lado **A0** = original; lado **BNK** = o CPLD escolhe o banco dentro das 4464 |
| **SJ2** (ponte de solda) | junto à ROM | lado **5V** = original; lado **A14** = o CPLD troca entre as duas ROM de uma EPROM de 32K |

As duas pontes mudam sempre juntas e têm de ficar soldadas num dos lados.

## As duas maneiras de a montar

| | TC2048 original | Spectrum 128K |
|---|---|---|
| SCLD | o original (ou o CPLD com o `retoq09`) | o CPLD com o VHDL `128k interno` |
| ROM | a do TC2048 (16K) | EPROM 27256 com a ROM 0 do 128K seguida da ROM 1 |
| RAM | seis 4416 | seis 4464 (mesmos pinos, mesmos sockets) |
| SJ1 / SJ2 | lado A0 / lado 5V | lado BNK / lado A14 |
| U15 (74LS244) | como no original | montado |
| W2 | como no original | fechado (o /OE da EPROM precisa do RD) |

## Como é que 48K passam a 128K sem mexer nas pistas

A 4416 e a 4464 têm os mesmos pinos. As duas recebem 8 bits de endereço na linha, mas na coluna a 4416 só usa 6 e a 4464 usa os 8. Esses dois bits a mais quadruplicam cada par de chips: de 16K para 64K.

O CPLD põe o número do banco nesses dois bits, por dois sinais que a placa já tinha:

- **`BNK`** (pino 34 do SCLD, que no TC2048 não tinha pista) → SJ1 → pino 14 do U13: bit 0 da coluna.
- **`A7RB`**: na placa do TC2048 as duas entradas do multiplexador para o MA7 vêm deste pino, por isso é o CPLD que troca o A7 (linha) pelo bit do banco (coluna) quando o `MUX` muda.

| Banco do 128K | Chips | Escolhido por |
|---|---|---|
| 5 e 7 | U6/U7 (RAM de vídeo) | RAS/CAS do vídeo; `BNK` distingue o 5 do 7 |
| 0, 1, 2, 3 | U8/U9 | `CAS1`; `BNK` e `A7RB` dão o número |
| 4 e 6 | U10/U11 | `CAS2`; `A7RB` distingue o 4 do 6 |

Os três pares dão 192K; o 128K usa 128K e ficam 64K livres. O bit 4 do porto 7FFD (qual das ROM) sai no pino 38 do SCLD, que no TC2048 também não tinha pista, e vai pela SJ2 ao A14 da EPROM.

## O que foi verificado

Tudo em simulação (GHDL), com a placa gerada rede a rede a partir do ficheiro KiCad desta pasta, um Z80 em VHDL (T80) e modelos simples dos integrados. Detalhes em [`sim/`](sim/).

| Configuração | Resultado |
|---|---|
| V3 + `retoq09` + ROM do TC2048 + 4416, pontes no lado original | Arranca até ao ecrã de copyright. Aos 2,6 s os contadores (leituras da ROM, da RAM, último PC) são iguais aos da simulação da placa V1 |
| V3 + VHDL `128k interno` + ROM do 128K + 4464, pontes no lado 128K | Chega ao menu do 128K aos 2,1 s. 948 958 leituras da ROM e 297 992 leituras da RAM conferidas banco a banco, nenhuma errada; o teste de memória da ROM percorre os oito bancos |
| VHDL `128k interno` no Xilinx ISE (XC95288XL-10-TQ144) | Cabe: 268/288 macrocélulas, 162 registos, 66 pinos |

![Menu do 128K na simulação](sim/sim_v3_128k_arranque.png)

### O que a simulação não prova

- Os tempos reais das RAM (os modelos são ideais). O ponto a vigiar é o `A7RB` a mudar ao mesmo tempo que o `MUX`. O VHDL assume 4464 de 100 ns na RAM de vídeo.
- A troca de ROM em funcionamento: na corrida ficou sempre na ROM 0 (só muda ao escolher "48 BASIC").
- Dimensões mecânicas, que vêm dos scans (ver a V1).
- Um SCLD original com 4464: não foi testado.

## Ficheiros

| Pasta | Conteúdo |
|---|---|
| [`kicad/`](kicad/) | `TC2048_PCP4_v3_addons.kicad_pcb` (KiCad 10, sem os scans embutidos) |
| [`vhdl 128k interno/`](vhdl%20128k%20interno/) | O VHDL do CPLD para o modo 128K só com a placa, projecto do ISE (`.xise`), pinos (`.ucf`) e o `.jed` já compilado |
| [`vhdl zx128-06 original/`](vhdl%20zx128-06%20original/) | A base de onde partiu: o 128K que precisava do DivTIESUS, sem alterações |
| [`vhdl retoq09 original/`](vhdl%20retoq09%20original/) | O substituto do SCLD sem 128K, usado no teste em 48K |
| [`sim/`](sim/) | Gerador da placa a partir do KiCad, modelos, banco de ensaio, resumos e imagens |

As ROM não estão incluídas.

### Alterações do `128k interno` em relação ao `zx128-06`

Só mudam o `scld.vhd` e o `scld_regs.vhd`:

1. Modo 128K sempre ligado (constante `M128_INTERNO`), sem o porto F4 = F0 do DivTIESUS.
2. Bancos nas seis 4464, como na tabela acima (`CAS1`/`CAS2`, `BNK`, `A7RB`).
3. Bit 4 do 7FFD no pino do `ROSCS`, para o A14 da EPROM.
4. O porto F3 arranca com 1Dh (constante `F3_AO_LIGAR`): AY nos portos do 128K, tempos do 128K, contenção nos bancos 1/3 e contenção como num Spectrum.

## Antes de fabricar

- O conversor de 12 V é igual ao da V1 e também se pode trocar por um módulo Pololu: ver [FONTE_12V_POLOLU.md](../V1%20original/FONTE_12V_POLOLU.md).
- Correr o DRC do KiCad neste ficheiro (a pista nova do A14 da ROM foi traçada automaticamente: 230 mm e 9 vias; é um sinal parado, mas só foi conferida por programa).
- Os pads do SCLD são de montagem em superfície (68 pads, filas a 24,5 × 25,0 mm): confirmar com o socket a usar.
- Os pontos em aberto da V1 continuam a valer: medidas tiradas só do scan e peças que faltam no KiCad. Das folgas apertadas resta uma: 0,15 mm entre `RGB_OR` e o C29.

## Licença do VHDL

O VHDL do SCLD é de Load ZX Museum, Alvaro Lopes, Paulo Cortesão e António Vítor, sob Creative Commons Attribution-ShareAlike 4.0 (ver o cabeçalho de cada ficheiro). As alterações desta pasta seguem a mesma licença.
