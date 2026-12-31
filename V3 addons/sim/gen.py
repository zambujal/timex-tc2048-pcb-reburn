#!/usr/bin/env python3
"""Gera tc2048_board.vhd a partir do ficheiro KiCad do PCB.

Cada rede do PCB passa a ser um sinal; cada integrado e' instanciado com os
pinos ligados a's redes onde estao soldados no cobre. Nada e' tirado do esquema.

uso: gen.py placa.kicad_pcb
"""
import re, sys, math, collections

src = sys.argv[1]
t = open(src, encoding='utf-8').read()

def fim(s, i):
    d = 0
    for j in range(i, len(s)):
        if s[j] == '(': d += 1
        elif s[j] == ')':
            d -= 1
            if d == 0: return j + 1
    raise ValueError

FP = collections.OrderedDict()            # ref -> {pino: rede}
for m in re.finditer(r'\n\t\(footprint "', t):
    a = m.start() + 2; s = t[a:fim(t, a)]
    r = re.search(r'\(property "Reference" "([^"]*)"', s)
    ref = r.group(1) if r else ''
    if not ref or ref.startswith('REF'): continue
    d = FP.setdefault(ref, collections.OrderedDict())
    for pm in re.finditer(r'\(pad "([^"]*)" ', s):
        ps = s[pm.start():fim(s, pm.start())]
        n = re.search(r'\(net "([^"]*)"', ps)
        d.setdefault(pm.group(1), []).append(n.group(1) if n else '')

def nets_of(ref, pin):
    return sorted(set(x for x in FP[ref].get(pin, []) if x))

RAMT = 'ram4464'
IC = collections.OrderedDict([
    ('U1', ('z80_dip40', 40, 'Z80 CPU')),
    ('U2', ('scld_plcc68', 68, 'SCLD')),
    ('U3', ('rom28', 28, 'ROM')),
    ('U4', ('ls245', 20, '74LS245: bus de dados CPU <-> bus de dados do SCLD/RAM de video')),
    ('U5', ('ls244', 20, '74LS244: joystick')),
    ('U6', (RAMT, 18, 'RAM de video, bits 0-3')), ('U7', (RAMT, 18, 'RAM de video, bits 4-7')),
    ('U8', (RAMT, 18, 'RAM 8000-BFFF')), ('U9', (RAMT, 18, 'RAM 8000-BFFF')),
    ('U10', (RAMT, 18, 'RAM C000-FFFF')), ('U11', (RAMT, 18, 'RAM C000-FFFF')),
    ('U13', ('ls157', 16, '74LS157: multiplexador de enderecos')),
    ('U14', ('ls157', 16, '74LS157: multiplexador de enderecos')),
    ('U15', ('ls244', 20, '74LS244: enderecos MA -> RAM de video (SMA)')),
    ('U16', ('ls32', 14, '74LS32')),
])
POWER = {'5v': "'1'", 'ground': "'0'"}
sig = lambda n: 'n_' + re.sub(r'[^A-Za-z0-9]', '_', n)

used = collections.OrderedDict()
for ref, (ent, np, _) in IC.items():
    for p in range(1, np + 1):
        ns = nets_of(ref, str(p))
        assert len(ns) <= 1, (ref, p, ns)
        if ns: used[ns[0]] = 1

# passivos
pull = collections.defaultdict(set); series = []
for ref, pins in FP.items():
    if re.match(r'R\d+$', ref):
        a = nets_of(ref, '1'); b = nets_of(ref, '2')
        if len(a) != 1 or len(b) != 1: continue
        a, b = a[0], b[0]
        for x, y in ((a, b), (b, a)):
            if y in POWER and x in used and x not in POWER: pull[x].add((ref, 'H' if y == '5v' else 'L'))
        if a in used and b in used and a not in POWER and b not in POWER: series.append((ref, a, b))

# diodos do teclado: um lado numa linha de endereco, o outro numa linha do teclado
kdiodes = []
for ref, pins in FP.items():
    if re.match(r'D\d+$', ref):
        a = nets_of(ref, '1'); b = nets_of(ref, '2')
        if len(a) == 1 and len(b) == 1:
            for x, y in ((a[0], b[0]), (b[0], a[0])):
                if x.startswith('KROW') and re.match(r'A\d+$', y): kdiodes.append((ref, x, y))
krows = sorted(set(k for _, k, _ in kdiodes), key=lambda s: int(s[4:]))

o = []
w = o.append
w('-- GERADO AUTOMATICAMENTE por gen.py a partir de: %s' % src.split('/')[-1])
w('-- Nao editar a' + "'" + ' mao. Cada linha "pN => rede" e' + "'" + ' um pino soldado nessa rede no PCB.')
w('library ieee; use ieee.std_logic_1164.all;')
w('entity tc2048_board is')
w('  generic (')
w('    ROM_FILE   : string  := "TC2048.rom";')
w('    ROM_KIND   : integer := 0;       -- 0 ROM de mascara, 1 EPROM 27128, 2 ROM com seleccao no pino 27')
w('    W2_CLOSED  : boolean := false;   -- W2: RD ao pino 22 (/OE) da ROM')
w('    W3_CLOSED  : boolean := false;   -- W3 em vez de JMP2: MREQ ao pino 27 da ROM')
w('    JMP5_FITTED: boolean := true;    -- fio IORQ - IORQGE')
w('    U15_FITTED : boolean := true;    -- 74LS244 entre MA e SMA')
w('    R13_20_FITTED : boolean := false;-- resistencias MA-SMA (alternativa ao U15)')
w("    SJ1_23     : boolean := true;    -- ponte SJ1 soldada em 2-3")
w("    SJ2_23     : boolean := true;    -- ponte SJ2 soldada em 2-3")
w("    P5060      : std_logic := '0'    -- ponte do pino 26 do SCLD")
w('  );')
w('  port (')
ports = [n for n in used if n not in POWER] + krows
w(';\n'.join('    %-16s : inout std_logic := \'Z\'' % sig(n) for n in ports))
w('  );')
w('end entity;')
w('')
w('architecture pcb of tc2048_board is')
w("  signal n_5v     : std_logic := '1';")
w("  signal n_ground : std_logic := '0';")
w('  signal u3_p22, u3_p27 : std_logic;')
w('  function weak(s : std_logic) return std_logic is')
w("  begin case to_x01(s) is when '1' => return 'H'; when '0' => return 'L'; when others => return 'W'; end case; end function;")
w('begin')
w("  n_5v <= '1'; n_ground <= '0';")
w('')
for ref, (ent, np, desc) in IC.items():
    w('  -- %s : %s' % (ref, desc))
    maps = []
    for p in range(1, np + 1):
        ns = nets_of(ref, str(p))
        s = sig(ns[0]) if ns else 'open'
        if ref == 'U3' and p == 22: s = 'u3_p22'
        if ref == 'U3' and p == 27: s = 'u3_p27'
        maps.append('p%d => %s' % (p, s))
    body = ',\n      '.join(', '.join(maps[i:i + 6]) for i in range(0, len(maps), 6))
    gm = ' generic map (FILENAME => ROM_FILE, KIND => ROM_KIND)' if ref == 'U3' else ''
    inst = '%s : entity work.%s%s\n    port map (\n      %s);' % (ref.lower(), ent, gm, body)
    if ref == 'U15':
        w('  g_u15 : if U15_FITTED generate'); w('  ' + inst.replace('\n', '\n  ')); w('  end generate;')
    else:
        w('  ' + inst)
    w('')

w('  -- ROM, pino 22: no cobre so liga ao W2 (rede %s). W2 fechado leva-lhe o RD.' % nets_of('U3', '22'))
w('  %s <= to_x01(%s) when W2_CLOSED else %s;' % ('u3_p22', sig('RD'), "'Z'"))
w('  -- ROM, pino 27: 5 V pelo JMP2 (como na placa) ou MREQ pelo W3.')
w("  -- V3: ponte SJ2. 1-2 = 5 V (original); 2-3 = A14 da EPROM pelo pino 38 do SCLD")
w("  u3_p27 <= to_x01(%s) when SJ2_23 else to_x01(%s) when W3_CLOSED else '1';" % (sig('ROMA14'), sig('MREQ')))
w("  -- V3: ponte SJ1. 1-2 = A0 (original); 2-3 = BNK do SCLD ao pino 14 do U13")
w("  %s <= to_x01(%s) when SJ1_23 else to_x01(%s);" % (sig('MA0C'), sig('BNK'), sig('A0')))
w('')
w('  -- resistencias a 5 V (pull-up) e a massa (pull-down)')
both = []
for n in sorted(pull):
    kinds = set(k for _, k in pull[n])
    refs = ' '.join(sorted(r for r, _ in pull[n]))
    if len(kinds) == 2: both.append((n, refs)); continue
    w("  %s <= '%s';  -- %s" % (sig(n), kinds.pop(), refs))
for n, refs in both:
    w("  %s <= 'L';  -- %s: divisor 5 V / massa (entrada de cassete em repouso)" % (sig(n), refs))
w('')
w('  -- resistencias em serie entre dois sinais digitais')
for ref, a, b in series:
    if {a, b} == {'ROMCS', 'ROM_CE'}:
        w('  %s <= weak(%s);  -- %s: SCLD ROMCS -> /CE da ROM (a ficha de expansao pode sobrepor-se)' % (sig('ROM_CE'), sig('ROMCS'), ref))
    elif a.replace('S', '', 1) == b or b.replace('S', '', 1) == a:
        ma, sma = (a, b) if a.startswith('MA') else (b, a)
        w('  g_%s : if R13_20_FITTED generate %s <= weak(%s); end generate;  -- %s' % (ref.lower(), sig(sma), sig(ma), ref))
    else:
        w('  -- %s entre %s e %s: nao modelada' % (ref, a, b))
w('')
w('  -- fio JMP5: IORQ do Z80 -> IORQGE (SCLD pino 32 e ficha)')
j = FP.get('JMP5', {})
w('  -- no PCB: JMP5 pinos = %s' % dict((k, sorted(set(v))) for k, v in j.items()))
w('  g_jmp5 : if JMP5_FITTED generate %s <= to_x01(%s); end generate;' % (sig('IORQGE'), sig('IORQ')))
w('')
w('  -- diodos do teclado: a linha de endereco a 0 puxa a linha do teclado a 0')
for ref, k, a in sorted(kdiodes, key=lambda t: int(t[0][1:])):
    w("  %s <= '0' when to_x01(%s) = '0' else 'Z';  -- %s" % (sig(k), sig(a), ref))
w('')
w('  -- entradas sem nada ligado nesta simulacao')
for k in range(5): w("  %s <= 'H';  -- colunas do teclado em repouso a 1" % sig('KB%d' % k))
w('  %s <= P5060;' % sig('P5060'))
w("  %s <= 'H';" % sig('INT'))
w('end architecture;')
open('tc2048_board.vhd', 'w').write('\n'.join(o) + '\n')

# lista legivel
with open('netlist_ics.txt', 'w') as f:
    for ref, (ent, np, desc) in IC.items():
        f.write('%s (%s)\n' % (ref, desc))
        for p in range(1, np + 1):
            f.write('  %2d  %s\n' % (p, (nets_of(ref, str(p)) or ['-'])[0]))
print('redes:', len(ports), 'pull:', len(pull), 'serie:', [(r, a, b) for r, a, b in series])
print('portos:', ' '.join(ports))
