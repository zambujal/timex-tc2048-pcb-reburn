#!/bin/sh
# Corridas curtas (4 ms) com cada combinacao de jumpers / tipo de ROM.
# Precisa de ./build.sh feito antes. Resultados em res/variantes.txt
R="ghdl -r --std=93c -fsynopsys -fexplicit --workdir=work tb_tc2048 -gRUN_MS=4"
mkdir -p res
run() { # etiqueta, descricao, opcoes...
  tag=$1; desc=$2; shift 2
  $R -gTAG=res/$tag "$@" >/dev/null 2>&1
  f=res/${tag}_resumo.txt
  rom=$(grep "leituras da ROM" $f | sed 's/.*ROM *: *//')
  ram=$(grep "RAM conferidas" $f | sed 's/.*conferidas: *//')
  x=$(grep "indefinidas (X)" $f | sed 's/.*: *//')
  cores=$(tail -1 $f | awk '{print $3}')
  printf "%-46s | ROM %-24s | RAM %-18s | X %-6s | borda vermelha %s\n" "$desc" "$rom" "$ram" "$x" "$cores"
}
{
echo "== Tipo de ROM e jumpers da ROM (ROM do TC2048, 4 ms) =="
run rA "ROM de mascara, placa como esta"
run rB "EPROM 27128, W2 aberto"            -gROM_KIND=1
run rC "EPROM 27128, W2 fechado (RD no pino 22)" -gROM_KIND=1 -gW2_CLOSED=true
run rD "ROM com seleccao no pino 27, JMP2 (5 V)" -gROM_KIND=2
run rE "ROM com seleccao no pino 27, W3 (MREQ)"  -gROM_KIND=2 -gW3_CLOSED=true
echo
echo "== Resto da placa (ROM de diagnostico: borda vermelha + escrita/leitura em 17 enderecos de RAM) =="
run dA "placa como esta"                    -gROM_FILE=diag.rom
run dF "sem o fio JMP5 (IORQ-IORQGE)"       -gROM_FILE=diag.rom -gJMP5_FITTED=false
run dG "sem U15, com R13-R20"               -gROM_FILE=diag.rom -gU15_FITTED=false -gR13_20_FITTED=true
run dH "sem U15 e sem R13-R20"              -gROM_FILE=diag.rom -gU15_FITTED=false
} | tee res/variantes.txt
