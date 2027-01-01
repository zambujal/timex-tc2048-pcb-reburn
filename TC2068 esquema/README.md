# Esquema do Timex Computer 2068 (TC2068)

Esquema em KiCad, passado do desenho original da TMX Portugal, n.º **335-900501**, issue 01, de Maio de 1985, com as correcções do esquema de **Jarek Adamski** (zx.yarek.pl). Placa: TIMEX TS2068A, 335-950001-03.

*KiCad schematic of the Timex Computer 2068, redrawn from the original TMX Portugal drawing 335-900501 (1985), with corrections from Jarek Adamski's schematic. The original swaps +9V and +5V on the edge connector; see below.*

> **Estado:** trabalho em curso. Ainda não foi comparado com o cobre da placa.

| Ficheiro | O que é |
|---|---|
| [`tc2068_esquema.pdf`](tc2068_esquema.pdf) | O esquema em PDF, uma folha A1 |
| `tc2068.kicad_pro` | Abrir este no KiCad (7 ou mais recente) |
| `tc2068.kicad_sch`, `tc2068.kicad_sym`, `sym-lib-table` | O esquema e os símbolos; têm de ficar na mesma pasta |

Desenho original: [esquema-TC2068-initial-release.pdf](https://www.gods69.com/download/TC2048/esquema-TC2068-initial-release.pdf) (gods69.com).

## ⚠️ Erro no desenho original: 9 V e 5 V trocados na ficha de expansão

| Contacto (lado da solda) | Desenho original | ZX Spectrum e este esquema |
|---|---|---|
| B4 | +9 V | **+5 V** |
| B5 | +5 V | **+9 V** |

O próprio desenho chama "Spectrum bus" a esta parte da ficha, o TC2068 é compatível com os periféricos do Spectrum, a placa do TC2048 deste repositório tem os 5 V antes dos 9 V, e o esquema corrigido por Jarek Adamski também os mostra por esta ordem. Ligar um periférico seguindo o desenho original punha 9 V na linha dos 5 V e podia queimá-lo.

Falta ainda confirmar com o multímetro na placa. **Medir antes de ligar.**

## Outras correcções ao desenho

| Onde | Desenho original | Aqui |
|---|---|---|
| U3 e U4 (ROM) | alimentação nos pinos 24 e 12 | 28 e 14 (são integrados de 28 pinos) |
| C27 no MC1377 | pino 2 | pino 7 (o 2 já é o CSYNC) |
| B26 da ficha de expansão | só o nome `ROMCS'` | `MEMDIS`: desliga as ROM através de dois díodos (Adamski) |
| Cartucho, pinos 32 e 33 | em branco | `ROMCS` e `MEMDIS` (Adamski) |
| U4 | ROM 16K, quatro pinos sem número | ROM 8K; 26 e 27 ao `RD`, 22 ao `MREQ`, 20 ao `EXROM'` (como no TS2068, desenho 335-870500) |
| R41 | sem valor | 47K (Adamski) |

## Por confirmar na placa

- C114 (16 pF do cristal X1): no desenho a outra ponta vai dar à entrada da cassete; devia ser massa. Está como no desenho.
- D107 (`MEMDIS`): está desenhado a ligar ao `MREQ` do Z80, o que forçava a saída do processador. Deve faltar uma resistência.
- W1 (pino 20) e W2 (pino 27) do U3: postos como no TS2068.
- `EXROM` e `ROMCS` nas fichas: antes ou depois do R32 e do R31.
- CN3 (teclado): ordem dos 14 pinos.
- B16 da ficha: o desenho só diz VIDEO.
- D1 e D2 do teclado: no desenho as filas aparecem trocadas em relação ao Spectrum.
- U15: o desenho só mostra um amplificador de 8 pinos; os pinos coincidem com o LM386.
- Valores que não estão no desenho: R31, R32, C10, C115, X1, X2 e Q2.

As peças com número de 101 para cima (R101, C101, …) não têm nome no desenho; os nomes são provisórios. Oito pinos do SCLD sem número no desenho foram tirados da placa do TC2048. O ERC do KiCad ainda não foi corrido.

Feito com a ajuda de IA (Claude).
