-- GERADO AUTOMATICAMENTE por gen.py a partir de: TC2048_PCP4_306-950100-04B.kicad_pcb
-- Nao editar a' mao. Cada linha "pN => rede" e' um pino soldado nessa rede no PCB.
library ieee; use ieee.std_logic_1164.all;
entity tc2048_board is
  generic (
    ROM_FILE   : string  := "TC2048.rom";
    ROM_KIND   : integer := 0;       -- 0 ROM de mascara, 1 EPROM 27128, 2 ROM com seleccao no pino 27
    W2_CLOSED  : boolean := false;   -- W2: RD ao pino 22 (/OE) da ROM
    W3_CLOSED  : boolean := false;   -- W3 em vez de JMP2: MREQ ao pino 27 da ROM
    JMP5_FITTED: boolean := true;    -- fio IORQ - IORQGE
    U15_FITTED : boolean := true;    -- 74LS244 entre MA e SMA
    R13_20_FITTED : boolean := false;-- resistencias MA-SMA (alternativa ao U15)
    P5060      : std_logic := '0'    -- ponte do pino 26 do SCLD
  );
  port (
    n_A11            : inout std_logic := 'Z';
    n_A12            : inout std_logic := 'Z';
    n_A13            : inout std_logic := 'Z';
    n_A14            : inout std_logic := 'Z';
    n_A15            : inout std_logic := 'Z';
    n_CPUCLK         : inout std_logic := 'Z';
    n_D4             : inout std_logic := 'Z';
    n_D3             : inout std_logic := 'Z';
    n_D5             : inout std_logic := 'Z';
    n_D6             : inout std_logic := 'Z';
    n_D2             : inout std_logic := 'Z';
    n_D7             : inout std_logic := 'Z';
    n_D0             : inout std_logic := 'Z';
    n_D1             : inout std_logic := 'Z';
    n_INT            : inout std_logic := 'Z';
    n_NMI            : inout std_logic := 'Z';
    n_HALT           : inout std_logic := 'Z';
    n_MREQ           : inout std_logic := 'Z';
    n_IORQ           : inout std_logic := 'Z';
    n_RD             : inout std_logic := 'Z';
    n_WR             : inout std_logic := 'Z';
    n_BUSAK          : inout std_logic := 'Z';
    n_WAIT           : inout std_logic := 'Z';
    n_BUSRQ          : inout std_logic := 'Z';
    n_RESET          : inout std_logic := 'Z';
    n_M1             : inout std_logic := 'Z';
    n_RFSH           : inout std_logic := 'Z';
    n_A0             : inout std_logic := 'Z';
    n_A1             : inout std_logic := 'Z';
    n_A2             : inout std_logic := 'Z';
    n_A3             : inout std_logic := 'Z';
    n_A4             : inout std_logic := 'Z';
    n_A5             : inout std_logic := 'Z';
    n_A6             : inout std_logic := 'Z';
    n_A7             : inout std_logic := 'Z';
    n_A8             : inout std_logic := 'Z';
    n_A9             : inout std_logic := 'Z';
    n_A10            : inout std_logic := 'Z';
    n_KB1            : inout std_logic := 'Z';
    n_KB2            : inout std_logic := 'Z';
    n_KB0            : inout std_logic := 'Z';
    n_KB3            : inout std_logic := 'Z';
    n_BC1            : inout std_logic := 'Z';
    n_MUX            : inout std_logic := 'Z';
    n_CSYNC          : inout std_logic := 'Z';
    n_TPIN           : inout std_logic := 'Z';
    n_SD0            : inout std_logic := 'Z';
    n_TPOUT          : inout std_logic := 'Z';
    n_SD3            : inout std_logic := 'Z';
    n_SMA5           : inout std_logic := 'Z';
    n_SMA6           : inout std_logic := 'Z';
    n_SD4            : inout std_logic := 'Z';
    n_SD5            : inout std_logic := 'Z';
    n_BRIGHT         : inout std_logic := 'Z';
    n_SMA4           : inout std_logic := 'Z';
    n_CAS            : inout std_logic := 'Z';
    n_A7RB           : inout std_logic := 'Z';
    n_P5060          : inout std_logic := 'Z';
    n_AYCLK          : inout std_logic := 'Z';
    n_IORQGE         : inout std_logic := 'Z';
    n_BE             : inout std_logic := 'Z';
    n_ROMCS          : inout std_logic := 'Z';
    n_XTA1           : inout std_logic := 'Z';
    n_XTA0           : inout std_logic := 'Z';
    n_ROSCS          : inout std_logic := 'Z';
    n_EXROM          : inout std_logic := 'Z';
    n_G              : inout std_logic := 'Z';
    n_B              : inout std_logic := 'Z';
    n_KB4            : inout std_logic := 'Z';
    n_R              : inout std_logic := 'Z';
    n_RAS            : inout std_logic := 'Z';
    n_CAS1           : inout std_logic := 'Z';
    n_TS             : inout std_logic := 'Z';
    n_CAS2           : inout std_logic := 'Z';
    n_SMA2           : inout std_logic := 'Z';
    n_MWE            : inout std_logic := 'Z';
    n_SD7            : inout std_logic := 'Z';
    n_SMA1           : inout std_logic := 'Z';
    n_SMA7           : inout std_logic := 'Z';
    n_SMA3           : inout std_logic := 'Z';
    n_SD6            : inout std_logic := 'Z';
    n_SMA0           : inout std_logic := 'Z';
    n_SD2            : inout std_logic := 'Z';
    n_SD1            : inout std_logic := 'Z';
    n_RDN            : inout std_logic := 'Z';
    n_BDIR           : inout std_logic := 'Z';
    n_CPUCLKB        : inout std_logic := 'Z';
    n_ROM_CE         : inout std_logic := 'Z';
    n_ROM_OE         : inout std_logic := 'Z';
    n_JOY_OE         : inout std_logic := 'Z';
    n_JOY_RIGHT      : inout std_logic := 'Z';
    n_JOY_LEFT       : inout std_logic := 'Z';
    n_JOY_DOWN       : inout std_logic := 'Z';
    n_JOY_UP         : inout std_logic := 'Z';
    n_JOY_FIRE       : inout std_logic := 'Z';
    n_JOY_D5         : inout std_logic := 'Z';
    n_JOY_D6         : inout std_logic := 'Z';
    n_JOY_D7         : inout std_logic := 'Z';
    n_MA6            : inout std_logic := 'Z';
    n_MA5            : inout std_logic := 'Z';
    n_MA4            : inout std_logic := 'Z';
    n_MA7            : inout std_logic := 'Z';
    n_MA3            : inout std_logic := 'Z';
    n_MA2            : inout std_logic := 'Z';
    n_MA1            : inout std_logic := 'Z';
    n_MA0            : inout std_logic := 'Z';
    n_RD_OR_A5       : inout std_logic := 'Z';
    n_RGB_OR         : inout std_logic := 'Z';
    n_R_OR_G         : inout std_logic := 'Z';
    n_KROW1          : inout std_logic := 'Z';
    n_KROW2          : inout std_logic := 'Z';
    n_KROW3          : inout std_logic := 'Z';
    n_KROW4          : inout std_logic := 'Z';
    n_KROW5          : inout std_logic := 'Z';
    n_KROW6          : inout std_logic := 'Z';
    n_KROW7          : inout std_logic := 'Z';
    n_KROW8          : inout std_logic := 'Z'
  );
end entity;

architecture pcb of tc2048_board is
  signal n_5v     : std_logic := '1';
  signal n_ground : std_logic := '0';
  signal u3_p22, u3_p27 : std_logic;
  function weak(s : std_logic) return std_logic is
  begin case to_x01(s) is when '1' => return 'H'; when '0' => return 'L'; when others => return 'W'; end case; end function;
begin
  n_5v <= '1'; n_ground <= '0';

  -- U1 : Z80 CPU
  u1 : entity work.z80_dip40
    port map (
      p1 => n_A11, p2 => n_A12, p3 => n_A13, p4 => n_A14, p5 => n_A15, p6 => n_CPUCLK,
      p7 => n_D4, p8 => n_D3, p9 => n_D5, p10 => n_D6, p11 => n_5v, p12 => n_D2,
      p13 => n_D7, p14 => n_D0, p15 => n_D1, p16 => n_INT, p17 => n_NMI, p18 => n_HALT,
      p19 => n_MREQ, p20 => n_IORQ, p21 => n_RD, p22 => n_WR, p23 => n_BUSAK, p24 => n_WAIT,
      p25 => n_BUSRQ, p26 => n_RESET, p27 => n_M1, p28 => n_RFSH, p29 => n_ground, p30 => n_A0,
      p31 => n_A1, p32 => n_A2, p33 => n_A3, p34 => n_A4, p35 => n_A5, p36 => n_A6,
      p37 => n_A7, p38 => n_A8, p39 => n_A9, p40 => n_A10);

  -- U2 : SCLD
  u2 : entity work.scld_plcc68
    port map (
      p1 => n_A0, p2 => n_A3, p3 => n_KB1, p4 => n_KB2, p5 => n_KB0, p6 => n_KB3,
      p7 => n_BC1, p8 => n_MUX, p9 => n_CSYNC, p10 => n_TPIN, p11 => n_SD0, p12 => n_TPOUT,
      p13 => n_SD3, p14 => n_CPUCLK, p15 => n_SMA5, p16 => n_SMA6, p17 => n_SD4, p18 => n_ground,
      p19 => n_SD5, p20 => n_BRIGHT, p21 => n_SMA4, p22 => n_CAS, p23 => n_A7RB, p24 => n_RD,
      p25 => n_A15, p26 => n_P5060, p27 => n_A13, p28 => n_RFSH, p29 => n_AYCLK, p30 => n_A14,
      p31 => n_MREQ, p32 => n_IORQGE, p33 => n_INT, p34 => n_BE, p35 => n_ROMCS, p36 => n_XTA1,
      p37 => n_XTA0, p38 => n_ROSCS, p39 => n_EXROM, p40 => n_G, p41 => n_B, p42 => n_WR,
      p43 => n_KB4, p44 => n_R, p45 => n_RAS, p46 => n_CAS1, p47 => n_TS, p48 => n_CAS2,
      p49 => n_SMA2, p50 => n_MWE, p51 => n_5v, p52 => n_SD7, p53 => n_SMA1, p54 => n_SMA7,
      p55 => n_SMA3, p56 => n_SD6, p57 => n_SMA0, p58 => n_SD2, p59 => n_SD1, p60 => n_A5,
      p61 => n_RDN, p62 => n_A7, p63 => n_BDIR, p64 => n_A6, p65 => n_CPUCLKB, p66 => n_A2,
      p67 => n_A4, p68 => n_A1);

  -- U3 : ROM
  u3 : entity work.rom28 generic map (FILENAME => ROM_FILE, KIND => ROM_KIND)
    port map (
      p1 => n_5v, p2 => n_A12, p3 => n_A7, p4 => n_A6, p5 => n_A5, p6 => n_A4,
      p7 => n_A3, p8 => n_A2, p9 => n_A1, p10 => n_A0, p11 => n_D0, p12 => n_D1,
      p13 => n_D2, p14 => n_ground, p15 => n_D3, p16 => n_D4, p17 => n_D5, p18 => n_D6,
      p19 => n_D7, p20 => n_ROM_CE, p21 => n_A10, p22 => u3_p22, p23 => n_A11, p24 => n_A9,
      p25 => n_A8, p26 => n_A13, p27 => u3_p27, p28 => n_5v);

  -- U4 : 74LS245: bus de dados CPU <-> bus de dados do SCLD/RAM de video
  u4 : entity work.ls245
    port map (
      p1 => n_RDN, p2 => n_D0, p3 => n_D1, p4 => n_D2, p5 => n_D3, p6 => n_D4,
      p7 => n_D5, p8 => n_D6, p9 => n_D7, p10 => n_ground, p11 => n_SD7, p12 => n_SD6,
      p13 => n_SD5, p14 => n_SD4, p15 => n_SD3, p16 => n_SD2, p17 => n_SD1, p18 => n_SD0,
      p19 => n_TS, p20 => n_5v);

  -- U5 : 74LS244: joystick
  u5 : entity work.ls244
    port map (
      p1 => n_JOY_OE, p2 => n_JOY_RIGHT, p3 => n_D7, p4 => n_JOY_LEFT, p5 => n_D6, p6 => n_JOY_DOWN,
      p7 => n_D5, p8 => n_JOY_UP, p9 => n_D4, p10 => n_ground, p11 => n_JOY_FIRE, p12 => n_D3,
      p13 => n_JOY_D5, p14 => n_D2, p15 => n_JOY_D6, p16 => n_D1, p17 => n_JOY_D7, p18 => n_D0,
      p19 => n_JOY_OE, p20 => n_5v);

  -- U6 : RAM de video, bits 0-3
  u6 : entity work.ram4416
    port map (
      p1 => n_CAS, p2 => n_SD3, p3 => n_SD2, p4 => n_MWE, p5 => n_RAS, p6 => n_SMA6,
      p7 => n_SMA5, p8 => n_SMA4, p9 => n_5v, p10 => n_SMA7, p11 => n_SMA3, p12 => n_SMA2,
      p13 => n_SMA1, p14 => n_SMA0, p15 => n_SD1, p16 => n_CAS, p17 => n_SD0, p18 => n_ground);

  -- U7 : RAM de video, bits 4-7
  u7 : entity work.ram4416
    port map (
      p1 => n_CAS, p2 => n_SD7, p3 => n_SD6, p4 => n_MWE, p5 => n_RAS, p6 => n_SMA6,
      p7 => n_SMA5, p8 => n_SMA4, p9 => n_5v, p10 => n_SMA7, p11 => n_SMA3, p12 => n_SMA2,
      p13 => n_SMA1, p14 => n_SMA0, p15 => n_SD5, p16 => n_CAS, p17 => n_SD4, p18 => n_ground);

  -- U8 : RAM 8000-BFFF
  u8 : entity work.ram4416
    port map (
      p1 => n_CAS1, p2 => n_D4, p3 => n_D5, p4 => n_WR, p5 => n_MREQ, p6 => n_MA6,
      p7 => n_MA5, p8 => n_MA4, p9 => n_5v, p10 => n_MA7, p11 => n_MA3, p12 => n_MA2,
      p13 => n_MA1, p14 => n_MA0, p15 => n_D6, p16 => n_CAS1, p17 => n_D7, p18 => n_ground);

  -- U9 : RAM 8000-BFFF
  u9 : entity work.ram4416
    port map (
      p1 => n_CAS1, p2 => n_D0, p3 => n_D1, p4 => n_WR, p5 => n_MREQ, p6 => n_MA6,
      p7 => n_MA5, p8 => n_MA4, p9 => n_5v, p10 => n_MA7, p11 => n_MA3, p12 => n_MA2,
      p13 => n_MA1, p14 => n_MA0, p15 => n_D2, p16 => n_CAS1, p17 => n_D3, p18 => n_ground);

  -- U10 : RAM C000-FFFF
  u10 : entity work.ram4416
    port map (
      p1 => n_CAS2, p2 => n_D4, p3 => n_D5, p4 => n_WR, p5 => n_MREQ, p6 => n_MA6,
      p7 => n_MA5, p8 => n_MA4, p9 => n_5v, p10 => n_MA7, p11 => n_MA3, p12 => n_MA2,
      p13 => n_MA1, p14 => n_MA0, p15 => n_D6, p16 => n_CAS2, p17 => n_D7, p18 => n_ground);

  -- U11 : RAM C000-FFFF
  u11 : entity work.ram4416
    port map (
      p1 => n_CAS2, p2 => n_D0, p3 => n_D1, p4 => n_WR, p5 => n_MREQ, p6 => n_MA6,
      p7 => n_MA5, p8 => n_MA4, p9 => n_5v, p10 => n_MA7, p11 => n_MA3, p12 => n_MA2,
      p13 => n_MA1, p14 => n_MA0, p15 => n_D2, p16 => n_CAS2, p17 => n_D3, p18 => n_ground);

  -- U13 : 74LS157: multiplexador de enderecos
  u13 : entity work.ls157
    port map (
      p1 => n_MUX, p2 => n_A10, p3 => n_A3, p4 => n_MA3, p5 => n_A8, p6 => n_A1,
      p7 => n_MA1, p8 => n_ground, p9 => n_MA2, p10 => n_A2, p11 => n_A9, p12 => n_MA0,
      p13 => n_A0, p14 => n_A0, p15 => n_ground, p16 => n_5v);

  -- U14 : 74LS157: multiplexador de enderecos
  u14 : entity work.ls157
    port map (
      p1 => n_MUX, p2 => n_A7RB, p3 => n_A7RB, p4 => n_MA7, p5 => n_A11, p6 => n_A4,
      p7 => n_MA4, p8 => n_ground, p9 => n_MA6, p10 => n_A6, p11 => n_A13, p12 => n_MA5,
      p13 => n_A5, p14 => n_A12, p15 => n_ground, p16 => n_5v);

  -- U15 : 74LS244: enderecos MA -> RAM de video (SMA)
  g_u15 : if U15_FITTED generate
  u15 : entity work.ls244
      port map (
        p1 => n_TS, p2 => n_MA0, p3 => n_SMA7, p4 => n_MA1, p5 => n_SMA6, p6 => n_MA2,
        p7 => n_SMA5, p8 => n_MA3, p9 => n_SMA4, p10 => n_ground, p11 => n_MA4, p12 => n_SMA3,
        p13 => n_MA5, p14 => n_SMA2, p15 => n_MA6, p16 => n_SMA1, p17 => n_MA7, p18 => n_SMA0,
        p19 => n_TS, p20 => n_5v);
  end generate;

  -- U16 : 74LS32
  u16 : entity work.ls32
    port map (
      p1 => n_RD, p2 => n_A5, p3 => n_RD_OR_A5, p4 => n_RD_OR_A5, p5 => n_IORQ, p6 => n_JOY_OE,
      p7 => n_ground, p8 => n_RGB_OR, p9 => n_B, p10 => n_R_OR_G, p11 => n_R_OR_G, p12 => n_R,
      p13 => n_G, p14 => n_5v);

  -- ROM, pino 22: no cobre so liga ao W2 (rede ['ROM_OE']). W2 fechado leva-lhe o RD.
  u3_p22 <= to_x01(n_RD) when W2_CLOSED else 'Z';
  -- ROM, pino 27: 5 V pelo JMP2 (como na placa) ou MREQ pelo W3.
  u3_p27 <= to_x01(n_MREQ) when W3_CLOSED else '1';

  -- resistencias a 5 V (pull-up) e a massa (pull-down)
  n_BUSRQ <= 'H';  -- R3
  n_D0 <= 'H';  -- R56
  n_D1 <= 'H';  -- R57
  n_D2 <= 'H';  -- R58
  n_D3 <= 'H';  -- R59
  n_D4 <= 'H';  -- R60
  n_D5 <= 'H';  -- R61
  n_D6 <= 'H';  -- R62
  n_D7 <= 'H';  -- R63
  n_JOY_D5 <= 'L';  -- R10
  n_JOY_D6 <= 'L';  -- R11
  n_JOY_D7 <= 'L';  -- R12
  n_JOY_DOWN <= 'L';  -- R7
  n_JOY_FIRE <= 'L';  -- R9
  n_JOY_LEFT <= 'L';  -- R6
  n_JOY_RIGHT <= 'L';  -- R5
  n_JOY_UP <= 'L';  -- R8
  n_NMI <= 'H';  -- R1
  n_RESET <= 'H';  -- R4
  n_WAIT <= 'H';  -- R2
  n_TPIN <= 'L';  -- R33 R34: divisor 5 V / massa (entrada de cassete em repouso)

  -- resistencias em serie entre dois sinais digitais
  g_r17 : if R13_20_FITTED generate n_SMA2 <= weak(n_MA2); end generate;  -- R17
  g_r15 : if R13_20_FITTED generate n_SMA1 <= weak(n_MA1); end generate;  -- R15
  g_r20 : if R13_20_FITTED generate n_SMA4 <= weak(n_MA4); end generate;  -- R20
  g_r16 : if R13_20_FITTED generate n_SMA6 <= weak(n_MA6); end generate;  -- R16
  n_ROM_CE <= weak(n_ROMCS);  -- R23: SCLD ROMCS -> /CE da ROM (a ficha de expansao pode sobrepor-se)
  g_r13 : if R13_20_FITTED generate n_SMA0 <= weak(n_MA0); end generate;  -- R13
  g_r18 : if R13_20_FITTED generate n_SMA5 <= weak(n_MA5); end generate;  -- R18
  g_r19 : if R13_20_FITTED generate n_SMA3 <= weak(n_MA3); end generate;  -- R19
  g_r14 : if R13_20_FITTED generate n_SMA7 <= weak(n_MA7); end generate;  -- R14

  -- fio JMP5: IORQ do Z80 -> IORQGE (SCLD pino 32 e ficha)
  -- no PCB: JMP5 pinos = {'1': ['IORQ'], '2': ['IORQGE']}
  g_jmp5 : if JMP5_FITTED generate n_IORQGE <= to_x01(n_IORQ); end generate;

  -- diodos do teclado: a linha de endereco a 0 puxa a linha do teclado a 0
  n_KROW1 <= '0' when to_x01(n_A8) = '0' else 'Z';  -- D1
  n_KROW2 <= '0' when to_x01(n_A9) = '0' else 'Z';  -- D2
  n_KROW3 <= '0' when to_x01(n_A10) = '0' else 'Z';  -- D3
  n_KROW4 <= '0' when to_x01(n_A11) = '0' else 'Z';  -- D4
  n_KROW5 <= '0' when to_x01(n_A12) = '0' else 'Z';  -- D5
  n_KROW6 <= '0' when to_x01(n_A13) = '0' else 'Z';  -- D6
  n_KROW7 <= '0' when to_x01(n_A14) = '0' else 'Z';  -- D7
  n_KROW8 <= '0' when to_x01(n_A15) = '0' else 'Z';  -- D8

  -- entradas sem nada ligado nesta simulacao
  n_KB0 <= 'H';  -- colunas do teclado em repouso a 1
  n_KB1 <= 'H';  -- colunas do teclado em repouso a 1
  n_KB2 <= 'H';  -- colunas do teclado em repouso a 1
  n_KB3 <= 'H';  -- colunas do teclado em repouso a 1
  n_KB4 <= 'H';  -- colunas do teclado em repouso a 1
  n_BE <= 'H';  -- pino 34 do SCLD sem pista no TC2048
  n_P5060 <= P5060;
  n_INT <= 'H';
end architecture;
