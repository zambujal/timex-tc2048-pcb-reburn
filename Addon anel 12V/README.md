# Timex Computer 2048/2068 e ZX Spectrum — bobina dos 12 V num anel de ferrite

A bobina original do conversor (L1) não é uma peça que se arranje hoje à venda. Este addon é para a **enrolar à mão num anel de ferrite** e voltar a ter, com o circuito de época, as tensões que a placa precisa: **+12 V** e **−5 V**.

*The original converter coil (L1) is no longer something you can buy. This add-on is about hand-winding it on a ferrite ring, to get the +12 V and −5 V rails back using the original circuit. Work in progress: turns are calculated, not tested yet.*

> **Estado: trabalho para se ir fazendo.** As ligações foram tiradas do ficheiro KiCad da placa. **As espiras são calculadas e ainda não foram testadas.** Os resultados vão sendo postos aqui.

> **A que máquina se aplica:** o esquema, as referências e as espiras desta página são os da placa do **TC2048** (306-950100-04B). O TC2068 ainda vai ser visto numa máquina real. No ZX Spectrum a ideia é a mesma, mas **a bobina e o transístor são outros**: ver [ZX Spectrum](#zx-spectrum).

## Porque é que isto existe

O computador recebe só 9 V. Os 5 V saem do 7805, mas o MC1377 (o codificador de cor) trabalha a 12 V, e a ficha de expansão leva também −5 V, como no ZX Spectrum. A maneira de a Timex ter estas tensões a partir de uma fonte simples era este oscilador com uma bobina, um transístor, díodos e condensadores.

O PCB **não muda**: a bobina nova liga nos três furos da L1.

## Esquema

![Esquema completo](esquema_completo.svg)

## Como funciona

1. **Oscilador:** o Q1 puxa corrente pelo enrolamento A. A ponta do B (**VAC**) devolve o sinal à base pelo C21 e pela R51, e o circuito oscila sozinho. O manual dá 49,8 kHz e cerca de 14 V de pico a pico no VAC.
2. **+12 V:** o D11 apanha os picos do VAC e o C22 guarda-os. O zener D18, com o D13 e o D14, trava o oscilador quando chega aos 12 V.
3. **Negativos:** a bobina nunca vai a negativo; quem faz o negativo é o **C23**.
   - Quando a onda sobe, o D16 prende o lado − do C23 à massa e o condensador carrega.
   - Quando a onda desce, o C23 continua carregado e o lado − é empurrado para baixo de zero.
   - O D15 passa esse negativo para o C24 (cerca de −12 V, calculado).
   - A R53 e o zener D19 cortam-no para **−5 V**, que vão à posição 20A da ficha.

O **+ do C24 vai à massa**. Parece ao contrário, mas ali a tensão é negativa.

## A bobina

| | |
|---|---|
| Anel | TDK **B64290L0044X087**, N87, 12,5 × 7,5 × 5 mm, AL 1120 nH (DigiKey 495-5071-ND) |
| Enrolamento A | **20 espiras** (ponto de partida) |
| Enrolamento B | **3 a 4 espiras** (ponto de partida) |
| Fio | esmaltado, 0,3 mm |
| Q1 | ZTX753, em vez do ZTX750 original (PNP; não usar um NPN) |

Enrola o A, faz um laço (a tomada) e continua com o B **no mesmo sentido**. O B pode ficar por cima do A.

| Furo da L1 | Liga a |
|---|---|
| 1 | início do A (+9 V depois do interruptor) |
| 2 | tomada (emissor do Q1) |
| 3 | fim do B (VAC) |

## ZX Spectrum

O ZX Spectrum 48K usa a mesma ideia, uma bobina a oscilar para tirar +12 V e −5 V dos 9 V, e a bobina também se pode rebobinar. Mas **não é a mesma bobina** e não se pode copiar a tabela de cima:

| | TC2048 | ZX Spectrum 48K |
|---|---|---|
| Bobina | um fio com tomada | dois enrolamentos separados |
| Espiras | 20 + 3 a 4 no anel (calculadas) | 39 e 13 na original, segundo o [Spectrum for Everyone](https://www.spectrumforeveryone.com/wp-content/uploads/2023/11/ZX_Spectrum_Issue_1_Layout_v1.pdf); algumas Issue 1 tinham 41 e 15 |
| Transístor da bobina | Q1, ZTX750 (PNP) | TR4, ZTX650 (**NPN**), com o TR5 a regular |
| Quem usa as tensões | MC1377 (+12 V) e a ficha | as memórias 4116 (+12 V e −5 V) e a ficha |

As espiras do Spectrum são para o núcleo original. Num anel têm de ser calculadas de novo, o que **ainda não foi feito**.

**Cuidado no Spectrum:** sem os −5 V, as memórias 4116 podem queimar. Ensaiar fora da placa e medir as duas tensões antes de a ligar às memórias.

## O que vou fazer

- [ ] Enrolar o primeiro anel, 20 + 4 espiras
- [ ] Ver na bancada se oscila (esquema de ensaio)
- [ ] Juntar os díodos e medir os +12 V com carga
- [ ] Juntar C23, C24, D15, D16, R53 e D19, e medir os −5 V
- [ ] Acertar as espiras e pôr aqui os números finais, com fotos da onda
- [ ] Montar na placa nova e ver a cor a funcionar
- [ ] Tirar dados de um Timex 2068 verdadeiro: a bobina, as peças e as tensões, e comparar com o 2048
- [ ] Calcular e ensaiar um anel para o ZX Spectrum

## Ensaio na bancada

Só para ver se mexe, chegam a bobina, o Q1, o C21, a R51 e a R52:

![Esquema de ensaio](esquema_ensaio.svg)

- Fonte a 9 V, **limitada a 200 mA**. Ensaios curtos, e ver se o Q1 aquece.
- Se não oscilar, trocar as duas pontas do B.
- No circuito completo, pôr 330 Ω / 1 W entre os +12 V e a massa, a fazer de MC1377 (cerca de 36 mA), e nunca ligar sem o D18.
- Se os +12 V derem só uns 8,3 V, não está a oscilar: são os 9 V a passar pelo D12.
- **Medir os 12 V antes de pôr o MC1377 no suporte.**

## Resultados

| Data | A | B | VAC (Vpp) | Frequência | +12 V com carga | −5 V | Notas |
|---|---|---|---|---|---|---|---|
| | | | | | | | por medir |

## Por esclarecer

- **R52:** 4k7 na lista de peças, 2k2 nos esquemas.
- **C24:** 1 µF no manual, 100 µF no redesenho "rev. 5".
- Espiras da bobina original: desconhecidas.

## Se não quiseres enrolar

Um módulo pronto faz os 12 V, mas sem os −5 V: ver [FONTE_12V_POLOLU.md](../V1%20original/FONTE_12V_POLOLU.md).

---

António Vitor. Foi usada IA (Claude) no processo.
