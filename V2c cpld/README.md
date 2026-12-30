# V2c — preparada para 128K com as memórias originais

A [V2a](../V2a%20rgb/README.md) com uma alteração no multiplexador de endereços, que permite trocar a página da memória de vídeo. Com o SCLD original a placa comporta-se como a V2a.

> **Estado:** pistas desenhadas à mão e verificadas (cada rede numa só ilha; folga mínima de 0,20 mm). O DRC do KiCad fica por confirmar.

## O que muda

Na placa original, o pino 14 do U13 (74LS157) recebe o `A0` uma segunda vez: é o bit de coluna do `MA0`, que as memórias 4416 não usam. Nesta versão esse pino passa por uma ponte de solda de três pads, **SJ1**, na face de baixo, junto ao U13:

| Pad | Rede | Liga a |
|---|---|---|
| 1 | `A0` | endereço A0, como no original |
| 2 | `MA0C` | U13 pino 14 |
| 3 | `BNK` | pad 34 do SCLD (sem uso na placa original) |

- **Solda entre 1 e 2:** igual à placa original.
- **Solda entre 2 e 3:** um CPLD no lugar do SCLD passa a comandar esse bit de coluna.

Com memórias 4464 (64K × 4) em U6 e U7, em vez das 4416, esse bit escolhe entre duas páginas de 16K na memória de vídeo: é o que é preciso para os dois ecrãs do 128K (bancos 5 e 7). O U15 (74LS244) tem de estar montado, porque é ele que leva o bit até às memórias.

Para abrir caminho à pista do `BNK` foram desviadas algumas pistas vizinhas (`A14`, `A7RB`, `A9`, `ROMCS` e massa); as ligações são as mesmas.

## Combinações

| SCLD | U6 e U7 | SJ1 | Resultado |
|---|---|---|---|
| original | 4416 | 1–2 | TC2048 normal |
| CPLD com suporte de 128K | 4464 | 2–3 | dois ecrãs comutáveis |
| original | 4464 | 2–3 | não usar: o bit fica sem comando |
