#!/usr/bin/env python3
"""Copia o VHDL do SCLD para scld/ tirando os blocos so' de simulacao
(entre "-- synthesis translate_off" e "-- synthesis translate_on"), que
dependem de pacotes de teste que nao fazem parte do integrado.

uso: prep_scld.py pasta_rtl_original
"""
import re, glob, os, sys
os.makedirs('scld', exist_ok=True)
for f in glob.glob(os.path.join(sys.argv[1], '*.vhd')):
    out = []; skip = False
    for l in open(f, encoding='latin-1'):
        if re.search(r'--\s*synthesis\s+translate_off', l): skip = True; continue
        if re.search(r'--\s*synthesis\s+translate_on', l): skip = False; continue
        if not skip: out.append(l)
    open(os.path.join('scld', os.path.basename(f)), 'w').write(''.join(out))
    print(os.path.basename(f))
