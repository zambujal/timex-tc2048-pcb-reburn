#!/usr/bin/env python3
"""Converte a captura dos pinos de video do SCLD (R, G, B, BRIGHT, CSYNC) numa imagem.

Cada caracter do ficheiro e' uma amostra a 14,112 MHz (2 por pixel):
  chr(48 + csync*16 + bright*8 + g*4 + r*2 + b)
A imagem e' montada so' a partir do sincronismo composto, como faria um monitor.

uso: video2png.py captura.txt saida.png
"""
import sys
from PIL import Image

s = open(sys.argv[1]).read().replace('\n', '')
v = [ord(c) - 48 for c in s]
sync = [x >> 4 for x in v]
# nivel de repouso do sincronismo = o mais frequente
rest = 1 if sum(sync) * 2 > len(sync) else 0
# impulsos de sincronismo: (inicio, comprimento)
pulses = []; i = 0; n = len(v)
while i < n:
    if sync[i] != rest:
        j = i
        while j < n and sync[j] != rest: j += 1
        pulses.append((i, j - i)); i = j
    else:
        i += 1
if not pulses: sys.exit('sem sincronismo na captura')
lens = sorted(p[1] for p in pulses)
hlen = lens[len(lens) // 2]                       # impulso de linha tipico
vs = [p for p in pulses if p[1] > 4 * hlen]       # impulsos longos = sincronismo vertical
print('amostras:', n, 'impulsos:', len(pulses), 'impulso de linha:', hlen, 'amostras; verticais:', [(a, b) for a, b in vs][:6])
start = vs[0][0] if vs else pulses[0][0]
# linhas: do inicio de cada impulso de sincronismo ao seguinte
lines = [p for p in pulses if p[0] >= start]
period = sorted(b[0] - a[0] for a, b in zip(lines, lines[1:]))[len(lines) // 2]
print('periodo de linha:', period, 'amostras =', period / 2, 'pixels')
# alinhar o inicio pelas linhas normais (o impulso vertical pode comecar a meio da linha)
hs = [p[0] for p in lines if abs(p[1] - hlen) <= 2 and p[0] > start + 12 * period]
if hs: start -= (start - hs[0]) % period
rows = []
pos = start
while pos + period <= n and len(rows) < 312:
    rows.append(v[pos:pos + period]); pos += period
W = period // 2; H = len(rows)
img = Image.new('RGB', (W, H))
px = img.load()
for y, row in enumerate(rows):
    for x in range(W):
        c = row[2 * x + 1]
        lv = 255 if c & 8 else 205
        px[x, y] = (lv if c & 2 else 0, lv if c & 4 else 0, lv if c & 1 else 0)
img = img.resize((W * 2, H * 2), Image.NEAREST)
img.save(sys.argv[2])
print('imagem', W, 'x', H, '->', sys.argv[2])
