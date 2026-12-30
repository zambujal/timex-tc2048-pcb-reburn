# Simulação da placa a partir do PCB

Prova de que as ligações desenhadas no KiCad formam um TC2048 que arranca.

A placa simulada **não vem do esquema**: é gerada pelo `gen.py` directamente do ficheiro `kicad/TC2048_PCP4_306-950100-04B.kicad_pcb`. Cada rede do PCB passa a ser um sinal, e cada integrado é ligado pino a pino à rede onde está soldado no cobre (`tc2048_board.vhd`, legível em `netlist_ics.txt`). Uma pista trocada, em falta ou em curto num sinal que o arranque usa faz a máquina simulada falhar.

## Resultado

Com a ROM original do TC2048 (16 K, MD5 `9dd7ecf784a6c04265c073c236f5fadb`) e a placa como está montada:

| | |
|---|---|
| ![arranque](resultados/sim_1_arranque.png) | ![LOAD](resultados/sim_2_load.png) |
| 1,82 s depois do reset | depois de carregar em `J`, `SYMBOL SHIFT`+`P`, `SYMBOL SHIFT`+`P` |

As imagens são montadas pelo `video2png.py` só a partir dos pinos R, G, B, BRIGHT e CSYNC do SCLD, usando o sincronismo como um monitor faria.

Depois do `ENTER` o ecrã limpa (`resultados/sim_3_enter.png`) e o Z80 fica na rotina de leitura da cassete da ROM (PC = 05F1), à espera de sinal na entrada EAR.

Contas da corrida completa (`resultados/load_resumo.txt`), 2,75 s de máquina:

| Verificação | Resultado |
|---|---|
| Leituras da ROM comparadas byte a byte com o ficheiro | 1 585 369, **0 erradas** |
| Escritas na RAM | 204 468 |
| Leituras da RAM comparadas com o último valor escrito nesse endereço | 220 808, **0 erradas** |
| Leituras indefinidas (barramento no ar ou em conflito) | **0** |
| Teste de RAM da ROM | RAMTOP = FFFF (48 K) |
| Interrupções de quadro (INT) | 165 em 2,75 s |
| Relógio do Z80 | 3,528 MHz (média 3,378 MHz com as paragens de contenção) |

Há ainda 21 583 leituras de um valor que o próprio Z80 escreveu indefinido. Não é da placa: a ROM guarda o registo HL' na pilha (rotina INPUT-AD) antes de alguma vez o ter carregado. Num Z80 real esse registo tem um valor qualquer; no modelo fica "indefinido". O banco de ensaio conta estes casos à parte.

## O que é simulado

| Ref. | Modelo |
|---|---|
| U1 Z80 | núcleo T80 (`T80a`, com os pinos de 3 estados do Z80 real) |
| U2 SCLD | o VHDL do substituto em CPLD ([CPLD-XC95288XL-replacement-for-scld-timex](https://github.com/zambujal/CPLD-XC95288XL-replacement-for-scld-timex), versão retoq8), em `scld/` |
| U3 ROM | modelo com três tipos (ver abaixo), conteúdo lido de `TC2048.rom` |
| U6–U11 | RAM dinâmica 4416 (RAS, CAS, escrita e leitura; linha e coluna multiplexadas) |
| U4, U5, U13, U14, U15, U16 | 74LS245, 74LS244, 74LS157 ×2, 74LS244, 74LS32 |
| Resistências a 5 V e à massa | pull-up / pull-down, tiradas do PCB |
| R23 | SCLD `ROMCS` → `/CE` da ROM |
| D1–D8 e ficha do teclado | tirados do PCB; as teclas ligam linha com coluna |
| JMP5, W2, W3, U15 / R13–R20 | opções da simulação |

O banco de ensaio (`tb_tc2048.vhd`) só fornece o cristal de 14,112 MHz, o reset de arranque e as teclas. Tudo o resto é observado nos pinos.

## Jumpers e tipo de ROM

Corridas curtas com cada combinação (`resultados/variantes.txt`):

| ROM montada | Jumpers | Resultado |
|---|---|---|
| ROM de máscara (só `/CE` no pino 20) | como na placa: JMP1 e JMP2 fechados, W2 e W3 abertos | arranca |
| EPROM 27128 | **W2 aberto** | não arranca: o pino 22 (`/OE`) fica no ar |
| EPROM 27128 | **W2 fechado** (RD ao pino 22), JMP2 (5 V no pino 27, `/PGM`) | arranca |
| ROM com segunda selecção activa a 0 no pino 27 | JMP2 (5 V no pino 27) | não arranca: a ROM nunca é seleccionada |
| ROM com segunda selecção activa a 0 no pino 27 | **W3 em vez de JMP2** (MREQ ao pino 27) | arranca |

Com uma ROM de diagnóstico (`diag.rom`: borda vermelha e escrita/leitura em 17 endereços dos três bancos de RAM):

| Alteração | Resultado |
|---|---|
| placa como está | 17 leituras certas, borda vermelha |
| sem o fio JMP5 (IORQ–IORQGE) | o SCLD não vê os portos: borda não muda e a RAM de vídeo falha |
| sem U15, com R13–R20 | funciona igual |
| sem U15 e sem R13–R20 | a RAM de vídeo fica sem endereços: 7 leituras indefinidas |

O pino 1 da ROM (Vpp numa EPROM) está a 5 V no cobre.

## Limites desta prova

- É uma simulação **lógica**, sem atrasos de propagação. Não prova tempos de acesso da ROM e das RAM, nem margens de sinal.
- Não cobre a parte analógica: fonte, conversor dos 12 V, MC1377, modulador, som, entrada e saída de cassete.
- O SCLD é o modelo em VHDL, não o integrado original; a correspondência pino–função segue a pinagem do SCLD do TC2048. Os blocos só de simulação do VHDL (`translate_off`) foram retirados com o `prep_scld.py`.
- A ROM de máscara é modelada como activa só pelo pino 20; os pinos 22 e 27 de uma ROM de máscara real dependem de como foi encomendada.
- As colunas do teclado (KB0–KB4) estão em repouso a 1 por hipótese (no PCB só ligam ao SCLD e à ficha). O sentido dos díodos D1–D8 é o habitual (endereço a 0 puxa a linha).
- Entradas sem pista no TC2048: `BE` a 1, ponte do pino 26 (50/60 Hz) a 0, entrada de cassete em repouso.
- Um erro que só afecte componentes não simulados, ou um sinal que o arranque e o teclado não usam (por exemplo o joystick), não aparece.

## Como repetir

Precisa de `ghdl` (testado com a versão 4.1), `git` e `python3` com Pillow. A ROM não está incluída: copia a tua para `sim/TC2048.rom`.

```sh
cd sim
python3 gen.py ../kicad/TC2048_PCP4_306-950100-04B.kicad_pcb   # gera tc2048_board.vhd a partir do PCB
./build.sh                                                     # vai buscar o T80 e compila
./variantes.sh                                                 # tabela de jumpers (alguns segundos)

# arranque completo + LOAD "" (2,75 s de máquina; cerca de 14 min com o GHDL-LLVM, mais de meia hora com o mcode)
ghdl -r --std=93c -fsynopsys -fexplicit --workdir=work tb_tc2048 \
     -gRUN_MS=2750 -gCAP_MS=1820 -gKEY_MS=1900 -gCAP2_MS=2400 -gKEY_ENTER=true -gCAP3_MS=2700 -gTAG=load
python3 video2png.py load_video2.txt load.png
```

Opções (`-gNOME=valor`): `ROM_FILE`, `ROM_KIND` (0 máscara, 1 EPROM 27128, 2 selecção no pino 27), `W2_CLOSED`, `W3_CLOSED`, `JMP5_FITTED`, `U15_FITTED`, `R13_20_FITTED`.

## Créditos e licenças

- `scld/`: modelo do SCLD, © Load ZX Museum, Alvaro Lopes, Paulo Cortesão e António Vitor, licença CC BY-SA 4.0 (cabeçalhos mantidos nos ficheiros).
- T80: © Daniel Wallner e contribuidores; não está copiado para aqui, o `build.sh` vai buscá-lo a <https://github.com/mist-devel/T80>.
- ROM do TC2048: não incluída.
