# Simulação da placa V3

A placa é gerada rede a rede a partir do ficheiro KiCad (`gen.py`), sem usar nenhum esquema: cada pino de cada integrado fica ligado à rede onde está soldado no cobre.

| Ficheiro | O que é |
|---|---|
| `gen.py` | Lê o `.kicad_pcb` e escreve `tc2048_board.vhd`. As pontes SJ1 e SJ2 são dois parâmetros (`SJ1_23`, `SJ2_23`) |
| `models.vhd` | Modelos do Z80 (T80), SCLD, ROM/EPROM, 4416, 4464, 74LS157/244/245/32 |
| `tb_tc2048.vhd` | Banco de ensaio: cristal e reset; confere todas as leituras da ROM e da RAM (banco a banco) e captura o vídeo |
| `video2png.py` | Monta a imagem a partir dos pinos R, G, B, BRIGHT e CSYNC |
| `resumo_*.txt` | Contadores no fim de cada corrida |

Para repetir: GHDL, o [T80](https://github.com/mist-devel/T80) numa pasta `t80/`, o VHDL do SCLD numa pasta `scld/` (sem os blocos `synthesis translate_off`) e as ROM, que não estão incluídas: `TC2048.rom` (16K) ou `128k.rom` (ROM 0 seguida da ROM 1 do 128K, 32K).

Um segundo de máquina demora cerca de 10 minutos a simular.
