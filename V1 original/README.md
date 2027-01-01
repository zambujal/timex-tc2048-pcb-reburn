# Timex TC2048 — PCB "reburn" (PCP4, 306-950100-04B)

Cópia em KiCad da placa de um **Timex Computer 2048 original** (placa **PCP4**, `306-950100-04B`), traçada à mão por cima de scans a 600 dpi das duas faces de uma placa real.

*KiCad copy of an original Timex Computer 2048 main board (PCP4, `306-950100-04B`), hand-traced over 600 dpi scans of a real board. Includes a click-a-track PCB explorer.*

> **Estado:** trabalho em curso. As ligações estão dadas por concluídas e verificadas (ver abaixo), mas **nenhuma placa foi ainda fabricada a partir deste ficheiro**. Confere tudo antes de mandar fazer.

## O que está aqui

| Pasta | Conteúdo |
|---|---|
| `kicad/` | `TC2048_PCP4_306-950100-04B_com_scans.kicad_pcb` — o ficheiro de trabalho original em KiCad 10, com os scans das duas faces embutidos por baixo das pistas (61 MB)<br>`TC2048_PCP4_306-950100-04B.kicad_pcb` — a mesma placa sem os scans (2 MB), mais leve para abrir |
| `esquema/` | O esquema em KiCad e em [PDF](esquema/TC2048_PCP4_306-950100-04B.pdf), gerado a partir da placa, com os mesmos nomes de redes. Ver [esquema/README.md](esquema/README.md) |
| `explorer/` | Explorador interactivo: clica-se numa pista, furo ou via e tudo o que está ligado fica destacado, com a lista de pinos |
| `sim/` | Simulação da placa gerada a partir do PCB (Z80 + SCLD + ROM + RAM): arranca e aceita `LOAD ""`. Ver [sim/README.md](sim/README.md) |
| `BOM.md`, `bom.csv` | Lista de peças tirada do ficheiro KiCad |
| `FONTE_12V_POLOLU.md` | Alternativa moderna ao conversor de 12 V: um módulo Pololu em vez da bobina L1, sem mudar o PCB. Ver [FONTE_12V_POLOLU.md](FONTE_12V_POLOLU.md) |
| `scans/` | Scans a 600 dpi da face de cima e da face de baixo (a de baixo está alinhada com a de cima) |

### Explorador

Abre `explorer/index.html` num navegador, ou, com o GitHub Pages ligado neste repositório:
<https://zambujal.github.io/timex-tc2048-pcb-reburn/V1%20original/explorer/>

- **Clicar** numa pista, furo ou via: a ilha (rede) inteira fica amarela e aparece o nome e os pinos ligados. As pistas da face de baixo ficam a tracejado.
- **Cima / Baixo / Massa / Foto:** ligam e desligam cada face, as zonas de massa e a fotografia da placa real por baixo das pistas (ligada ao abrir).
- **Espelho:** vê a placa pelo lado de baixo.
- **Procura:** nome de rede (`IORQ`, `SD3`, `RAS`…) ou de peça (`U2`, `R35`…).

Serve para reparar: seguir um sinal de um pino até onde ele vai.

## Prova por simulação

A pasta [`sim/`](sim/README.md) tem uma simulação em que a placa é gerada directamente do ficheiro KiCad, pino a pino, e posta a correr com a ROM do TC2048, um Z80 (T80) e o SCLD em VHDL:

| | |
|---|---|
| ![arranque](sim/resultados/sim_1_arranque.png) | ![LOAD](sim/resultados/sim_2_load.png) |

- 1,58 milhões de leituras da ROM e 220 mil leituras da RAM conferidas, sem nenhuma errada; teste de RAM passa com 48 K.
- O teclado funciona através dos díodos e da ficha do PCB: `LOAD ""` escrito tecla a tecla.
- É uma simulação lógica: não prova tempos nem a parte analógica (fonte, vídeo composto, som). Os limites estão descritos em [sim/README.md](sim/README.md).

## A placa

- Timex Computer 2048, placa PCP4, `306-950100-04B`. Dimensões no ficheiro: 251,5 × 112,1 mm, cantos arredondados com raio de 1 mm.
- 179 componentes, 173 redes, 430 vias, duas faces.
- Z80, SCLD Timex (PLCC 68), ROM de 28 pinos, RAM dinâmica 4416, 74LS157 ×2, 74LS244, 74LS32, MC1377 (codificador PAL), modulador, conversor para 12 V.
- A ficha de expansão tem a mesma ordem de sinais do ZX Spectrum.
- Onde a placa original tem malha (grelha) de massa, o ficheiro tem cobre cheio.

### Nomes das redes

Um nome por ilha, com esta prioridade: nome do pino no **Z80** → nome no **SCLD** → nome na **ficha de expansão** → o resto com nomes de acordo com o sinal (`MC_*` para o MC1377, `JOY_*` para o joystick, `EAR`, `MIC`, etc.).

## Jumpers e pontes

### Selecção do tipo de ROM (W1 a W4, JMP1, JMP2)

Ao lado da ROM (U3, 28 pinos) há um grupo de jumpers que **mudam o caminho dos sinais para a ROM**. Servem para a mesma placa aceitar **três tipos de ROM/EPROM compatíveis**: conforme o integrado montado, fecham-se uns e abrem-se outros.

O que o cobre mostra, pino a pino da ROM:

| Pino da ROM | Pode receber | Jumper | Nesta placa |
|---|---|---|---|
| 20 (CE) | `ROM_CE` (linha da R23 e da posição 24B da ficha de expansão) | `JMP1` | fechado (fio) |
| 22 (OE) | `ROM_OE` | pista directa | ligado |
| 22 (OE) | `RD` | `W2` | aberto |
| 27 | 5 V | `JMP2` | fechado (fio) |
| 27 | `MREQ` | `W3` | aberto |

Combinações confirmadas na simulação:

| ROM montada | JMP2 (5 V no pino 27) | W2 (RD no pino 22) | W3 (MREQ no pino 27) |
|---|---|---|---|
| ROM de máscara original (só `/CE` no pino 20) | fechado | aberto | aberto |
| EPROM 27128 | fechado | **fechado** | aberto |
| ROM com segunda selecção activa a 0 no pino 27 | **aberto** | aberto | **fechado** |

Com uma EPROM 27128 e o W2 aberto a máquina não arranca (o `/OE` fica no ar). O JMP2 e o W3 nunca se fecham os dois ao mesmo tempo: ligava os 5 V ao `MREQ`.

- `W1` e `W4` fazem parte do mesmo grupo; ainda não estão no ficheiro KiCad como componentes.
- Os jumpers de fio estão no KiCad como resistências de 0 Ω.

### Outros

| Ref. | Estado nesta placa | O que liga |
|---|---|---|
| `JMP3` | fio | une duas partes da massa |
| `JMP4` | fio | 9 V à bobina L3 (conversor) |
| `JMP5` | fio preto | `IORQ` do Z80 a `IORQGE` (pino 32 do SCLD e ficha de expansão). No esquema original da Timex aparece como "JUMPER" |
| `LK4` | aberta | ponte junto à ficha do joystick (um lado à massa) |

- **`JMP5` sem fio:** foi acrescentada uma via exposta (sem máscara) logo acima do furo de baixo. Uma gota de solda entre a via e o furo faz a mesma ligação que o fio. Esta via **não existe na placa original**.
- `LK2` (PAL/NTSC, pino 20 do MC1377) e `LK3` (50/60 Hz, pino 26 do SCLD) ainda não estão no ficheiro como componentes.

## Diferenças em relação à placa original

O objectivo é uma cópia fiel, com estas excepções feitas de propósito:

- Cobre cheio em vez de malha nas zonas de massa.
- Via exposta para a ponte de solda do `JMP5`.
- Furos radiais acrescentados em alguns condensadores electrolíticos (os axiais já são difíceis de encontrar), por exemplo C22 e C38.
- Serigrafia refeita, com o valor ao lado da referência e um traço a unir os furos alternativos que são o mesmo pino.
- Recorte na ficha de expansão (posição 5) com os cantos arredondados.
- Tabela dos jumpers da ROM na serigrafia de baixo, entre as duas filas de pinos da ROM (que jumpers fechar para cada tipo de ROM).

## O que foi verificado

- DRC do KiCad: **0 furos por ligar**.
- Z80, ROM, SCLD, RAM, 74LS157, 74LS244, 74LS32 e ficha de expansão conferidos pino a pino com as pinagens.
- Vídeo, som, alimentação, relógio e reset comparados com o esquema original da Timex Portugal (desenho 306-900500) e com o redesenho "rev. 5".
- Sem pistas de redes diferentes a tocar.

## Por confirmar / por fazer

- `LK2` e `LK3`: abertas ou fechadas na placa real.
- Pino de 5 V na ficha do joystick (pode ser diferença de versão ou engano de traçado).
- Se o C26 é montado; um furo de fio em (132.1, 96.9) ainda sem explicação.
- Valores de alguns componentes: vêm da lista de material do Service Manual (Issue 03/04), que se lê mal em alguns algarismos; os duvidosos têm "?" no ficheiro.
- Em falta como componentes: Q6, R22, J4, LK2, LK3, W1, W4.
- Medida exacta da placa: o contorno vem dos scans (a largura foi reduzida 0,4 mm do lado direito, pelo scan de baixo); falta confirmar com paquímetro na placa real.
- Restam dois avisos de distância curta no DRC: `CSYNC` a 0,12 mm do pino 1 do U6 e `RGB_OR` a 0,15 mm do furo 2 do C29.
- Correr o ERC do KiCad no [esquema](esquema/README.md).

## Como foi feito

Traçado à mão no KiCad por António (Zambujal), pista a pista, por cima dos scans. A verificação contra pinagens e esquemas, os nomes das redes, a serigrafia e o explorador foram feitos com a ajuda do Claude (Anthropic).

## Projectos relacionados

- [CPLD-XC95288XL-replacement-for-scld-timex](https://github.com/zambujal/CPLD-XC95288XL-replacement-for-scld-timex) — substituto em CPLD para o SCLD
- [Timex-computer-2068-gray-bug](https://github.com/zambujal/Timex-computer-2068-gray-bug)
