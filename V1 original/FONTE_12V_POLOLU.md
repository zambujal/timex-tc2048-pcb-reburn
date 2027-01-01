# 12 V com um módulo Pololu (em vez da bobina L1)

Alternativa moderna ao conversor original do TC2048. Um módulo **Pololu S13V25F12** (n.º 4984) faz os 12 V do MC1377 a partir dos 9 V da fonte. Não é preciso enrolar a bobina L1 nem arranjar o ZTX750, e **não se muda nada no PCB**: os três fios entram em furos que a placa já tem.

*Modern replacement for the original 12 V converter: a Pololu S13V25F12 step-up/step-down module, wired with three wires to existing holes. No PCB changes, no L1 coil to wind. The −5 V and VAC signals are lost on the edge connector; +12 V, +9 V and +5 V stay.*

> **Estado:** as ligações foram conferidas no ficheiro KiCad (V1 e V3, que aqui são iguais). **Ainda não foi montado nem testado numa placa real.**

## O módulo

| | |
|---|---|
| Entrada | 2,8 a 22 V (serve a fonte original, que varia entre uns 8 e 12 V) |
| Saída | 12 V fixos |
| Corrente | pelo menos 0,5 A; o MC1377 gasta uns 35 mA |
| Tamanho | 22,9 × 22,9 × 9,7 mm |
| Página do fabricante | <https://www.pololu.com/product/4984> |

## Ligações

| Pololu | Rede | Furo na placa | Posição no KiCad (mm) |
|---|---|---|---|
| **VIN** | `9V_SW` (9 V depois do interruptor) | L1, pino 1 | 259,4 / 81,6 |
| **GND** | `ground` | Q1, pino 3 | 252,8 / 90,4 |
| **VOUT** | `12v` | D12, pino 1 (lado dos 12 V) | 250,38 / 103,23 |
| EN | — | no ar: o módulo vem ligado de origem | |

## Peças a não montar (16)

- **Conversor:** L1, Q1, C21, R51, R52, D11, D12, D13, D14, D18.
  O **D12 tem mesmo de ficar de fora**: ligava os 9 V aos 12 V.
- **−5 V:** C23, C24, D15, D16, R53, D19. Sem a bobina não fazem nada.

Ficam montados o **C22**, a **R48**, o C52 e todo o circuito da cor, incluindo a L2.

## O que muda na ficha de expansão

Posições contadas com o rasgo (posição 5) incluído. Entre parênteses, o nome do pad no KiCad.

| Posição | Sinal | Com o Pololu |
|---|---|---|
| 4B (`4B`) | 9 V | igual |
| 3B (`3B`) | 5 V | igual |
| 22A (`21`) | 12 V | fica, vindo do Pololu |
| 23A (`22`) | VAC, a onda da bobina | sem sinal |
| 20A (`19`) | −5 V | sem sinal |

Na placa, os −5 V só vão à ficha: nenhum circuito interno os usa. Um periférico que precise de −5 V ou do VAC não funciona com esta montagem.

Isto vale para a placa **306-950100-04B**. Na Issue 5 a entrada da cassete usa uma tensão negativa tirada do mesmo conversor, por isso lá não basta fazer esta troca.

## Antes de montar

1. **Espaço:** o módulo fica elevado, por cima da zona livre das peças que não se montam (entre a ROM, o interruptor e o C19). Pelo ficheiro KiCad cabe à justa: confirmar com o paquímetro.
2. Isolar a face de baixo do módulo, para não tocar em nada.
3. **Medir 12 V no C22 antes de pôr o MC1377 no suporte.**

## Voltar ao original

Tira-se o módulo e montam-se as 16 peças: os furos são os mesmos.

---

António Vitor. Foi usada IA (Claude) no processo.
