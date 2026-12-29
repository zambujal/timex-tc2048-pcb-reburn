#!/bin/sh
# Compila a simulacao com o GHDL (testado com GHDL 4.1).
#   ./build.sh            compila para work/ (ghdl -r ...)
# Precisa de: ghdl, git, python3; a ROM do TC2048 em TC2048.rom (16384 bytes, nao incluida).
set -e
[ -d t80 ] || git clone --depth 1 https://github.com/mist-devel/T80 t80
[ -f tc2048_board.vhd ] || python3 gen.py ../kicad/TC2048_PCP4_306-950100-04B.kicad_pcb
mkdir -p work
O="--std=93c -fsynopsys -fexplicit --workdir=work"
ghdl -a $O t80/T80_Pack.vhd t80/T80_MCode.vhd t80/T80_ALU.vhd t80/T80_Reg.vhd t80/T80.vhd t80/T80a.vhd
ghdl -a $O scld/scld_timing.vhd scld/scld_regs.vhd scld/scld_contention.vhd scld/scld.vhd scld/scld_devboard.vhd
ghdl -a $O models.vhd tc2048_board.vhd tb_tc2048.vhd
ghdl -e $O tb_tc2048
echo "ok. Exemplo: ghdl -r $O tb_tc2048 -gRUN_MS=4 -gTAG=teste"
