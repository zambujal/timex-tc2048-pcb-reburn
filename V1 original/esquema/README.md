# Esquema do TC2048 (PCP4, 306-950100-04B)

Esquema em KiCad gerado a partir da placa [`../kicad/TC2048_PCP4_306-950100-04B.kicad_pcb`](../kicad/), com os mesmos nomes de redes, as mesmas referências e os mesmos números de pinos.

*KiCad schematic of the Timex Computer 2048, generated from the PCB file in this repository. Same net names, references and pin numbers.*

| Ficheiro | O que é |
|---|---|
| [`TC2048_PCP4_306-950100-04B.pdf`](TC2048_PCP4_306-950100-04B.pdf) | O esquema em PDF, uma folha A1 |
| `TC2048_PCP4_306-950100-04B.kicad_pro` | Abrir este no KiCad (7 ou mais recente) |
| `TC2048_PCP4_306-950100-04B.kicad_sch` | O esquema |
| `tc2048.kicad_sym`, `sym-lib-table` | Os símbolos usados; têm de ficar na mesma pasta |

## Verificação

A netlist do esquema foi comparada com a da placa: **181 peças e 787 pinos, todos na mesma rede e com o mesmo nome.**

Como o esquema sai da placa, isto prova que os dois dizem o mesmo; não é uma segunda prova de que a placa está igual à original.

## Notas

- `R13` a `R20` e o `U15` (74LS244) são alternativas: monta-se um ou os outros.
- `JMP1` a `JMP4` são fios em que as duas pontas estão na mesma rede, por isso aparecem com um só pino.
- Os nomes `CN1` (ficha de expansão) e `CN2` (teclado) foram dados aqui; no ficheiro da placa estas duas fichas não têm referência. Dois pontos soltos da placa (`WR` e `IORQ`) e o ponto `VIDEO_OUT` não aparecem como peças.
- O sentido dos díodos D1 a D10, D17 e D20 no desenho foi deduzido do circuito; conferir com a serigrafia ao montar.
- Os valores com `?` são os mesmos que estão por confirmar na [lista de peças](../BOM.md).
- Os símbolos não têm os footprints da placa. **Não usar "Actualizar a placa a partir do esquema" (F8)** sobre o ficheiro da placa.
- O verificador de regras eléctricas (ERC) do KiCad ainda não foi corrido.
