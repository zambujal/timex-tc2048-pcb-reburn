-- Modelos de simulacao dos integrados do Timex TC2048, com portos numerados
-- pelos PINOS do encapsulamento. A placa (tc2048_board.vhd) e' gerada a partir
-- do ficheiro KiCad e liga cada pino a' rede onde ele esta' soldado no cobre.
--
-- Modelos funcionais, sem atrasos de propagacao.

------------------------------------------------------------------------------
-- Z80 (DIP40) : nucleo T80a
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all;
entity z80_dip40 is
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18,p19,p20,
        p21,p22,p23,p24,p25,p26,p27,p28,p29,p30,p31,p32,p33,p34,p35,p36,p37,p38,p39,p40 : inout std_logic := 'Z');
end entity;
architecture pins of z80_dip40 is
  signal a : std_logic_vector(15 downto 0);
  signal d : std_logic_vector(7 downto 0);
  signal clk, rst, wt, int, nmi, busrq : std_logic;
  signal m1, mreq, iorq, rd, wr, rfsh, halt, busak : std_logic;
begin
  clk <= to_x01(p6); rst <= to_x01(p26); wt <= to_x01(p24);
  int <= to_x01(p16); nmi <= to_x01(p17); busrq <= to_x01(p25);
  cpu : entity work.T80a
    port map (RESET_n => rst, R800_mode => '0', CLK_n => clk, WAIT_n => wt, INT_n => int,
              NMI_n => nmi, BUSRQ_n => busrq, M1_n => m1, MREQ_n => mreq, IORQ_n => iorq,
              RD_n => rd, WR_n => wr, RFSH_n => rfsh, HALT_n => halt, BUSAK_n => busak,
              A => a,
              D(0) => p14, D(1) => p15, D(2) => p12, D(3) => p8,
              D(4) => p7,  D(5) => p9,  D(6) => p10, D(7) => p13);
  p30 <= a(0);  p31 <= a(1);  p32 <= a(2);  p33 <= a(3);  p34 <= a(4);  p35 <= a(5);
  p36 <= a(6);  p37 <= a(7);  p38 <= a(8);  p39 <= a(9);  p40 <= a(10); p1  <= a(11);
  p2  <= a(12); p3  <= a(13); p4  <= a(14); p5  <= a(15);
  p27 <= m1; p19 <= mreq; p20 <= iorq; p21 <= rd; p22 <= wr; p28 <= rfsh; p18 <= halt; p23 <= busak;
end architecture;

------------------------------------------------------------------------------
-- SCLD (PLCC68) : o VHDL do substituto em CPLD (retoq8), pinagem do SCLD TC
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all;
entity scld_plcc68 is
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18,p19,p20,
        p21,p22,p23,p24,p25,p26,p27,p28,p29,p30,p31,p32,p33,p34,p35,p36,p37,p38,p39,p40,
        p41,p42,p43,p44,p45,p46,p47,p48,p49,p50,p51,p52,p53,p54,p55,p56,p57,p58,p59,p60,
        p61,p62,p63,p64,p65,p66,p67,p68 : inout std_logic := 'Z');
end entity;
architecture pins of scld_plcc68 is
  signal a  : std_logic_vector(15 downto 0);
  signal kb : std_logic_vector(4 downto 0);
  signal clk, mreq, iorq, rd, wr, p5060, tpin, rfsh, be : std_logic;
begin
  -- o SCLD real nao tem pinos A8..A12
  a <= to_x01(p25) & to_x01(p30) & to_x01(p27) & "00000" & to_x01(p62) & to_x01(p64) &
       to_x01(p60) & to_x01(p67) & to_x01(p2) & to_x01(p66) & to_x01(p68) & to_x01(p1);
  kb <= to_x01(p43) & to_x01(p6) & to_x01(p4) & to_x01(p3) & to_x01(p5);
  clk <= to_x01(p37); mreq <= to_x01(p31); iorq <= to_x01(p32); rd <= to_x01(p24); wr <= to_x01(p42);
  p5060 <= to_x01(p26); tpin <= to_x01(p10); rfsh <= to_x01(p28);
  u : entity work.scld_devboard
    port map (SCLD_CLK => clk, A => a,
              D(0) => p11, D(1) => p59, D(2) => p58, D(3) => p13, D(4) => p17, D(5) => p19, D(6) => p56, D(7) => p52,
              MREQ => mreq, IORQ => iorq, RD => rd, WR => wr, P5060 => p5060, TPIN => tpin, RFSH => rfsh, BNK => p34, KB => kb,
              RAS => p45, CAS => p22, TS => p47, RDN => p61, MUX => p8, INT => p33, CAS2 => p48, CAS1 => p46,
              MWE => p50, CPUCLK => p14, CSYNC => p9,
              MA(0) => p57, MA(1) => p53, MA(2) => p49, MA(3) => p55, MA(4) => p21, MA(5) => p15, MA(6) => p16, MA(7) => p54,
              MAe => open, R => p44, G => p40, B => p41, BRIGHT => p20, A7RB => p23, AYCLK => p29,
              ROMCS => p35, ROSCS => p38, EXROM => p39, EPROM_CE => open, TPOUT => p12, BDIR => p63,
              CPUCLKB => p65, BC1 => p7);
end architecture;

------------------------------------------------------------------------------
-- ROM / EPROM de 28 pinos, 16K
--   KIND 0 : ROM de mascara, activa so' com o pino 20 a 0 (pinos 22 e 27 ignorados)
--   KIND 1 : EPROM 27128 : pino 20 = /CE, pino 22 = /OE, pino 27 = /PGM (tem de estar a 1)
--   KIND 2 : ROM com segunda seleccao activa a 0 no pino 27 (20 e 27 a 0)
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity rom28 is
  generic (FILENAME : string := "TC2048.rom"; KIND : integer := 0);
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18,p19,p20,
        p21,p22,p23,p24,p25,p26,p27,p28 : inout std_logic := 'Z');
end entity;
architecture sim of rom28 is
  type mem_t is array (0 to 32767) of std_logic_vector(7 downto 0);
  impure function load return mem_t is
    type cf is file of character; file f : cf open read_mode is FILENAME;
    variable m : mem_t; variable c : character;
  begin
    for i in mem_t'range loop
      if not endfile(f) then read(f, c); m(i) := std_logic_vector(to_unsigned(character'pos(c), 8)); else m(i) := m(i mod 16384); end if;
    end loop;
    return m;
  end function;
  signal mem : mem_t := load;
  signal a : std_logic_vector(13 downto 0);
  signal a14 : std_logic;
  signal q : std_logic_vector(7 downto 0);
  signal ce, oe, p27x, en : std_logic;
begin
  a <= to_x01(p26) & to_x01(p2) & to_x01(p23) & to_x01(p21) & to_x01(p24) & to_x01(p25) & to_x01(p3) & to_x01(p4) &
       to_x01(p5) & to_x01(p6) & to_x01(p7) & to_x01(p8) & to_x01(p9) & to_x01(p10);
  ce <= to_x01(p20); oe <= to_x01(p22); p27x <= to_x01(p27);
  -- en : '1' a conduzir, '0' em alta impedancia, 'X' indefinido (pino de controlo no ar)
  en <= not ce                              when KIND = 0 else
        (not ce) and (not oe) and p27x      when KIND = 1 else
        (not ce) and (not oe)               when KIND = 3 else
        (not ce) and (not p27x);
  a14 <= p27x when KIND = 3 else '0';
  q <= mem(to_integer(unsigned(a14 & a))) when not is_x(a) and not is_x(a14) else (others => 'X');
  process (en, q) begin
    if en = '1' then (p19,p18,p17,p16,p15,p13,p12,p11) <= q;
    elsif en = '0' then (p19,p18,p17,p16,p15,p13,p12,p11) <= std_logic_vector'("ZZZZZZZZ");
    else (p19,p18,p17,p16,p15,p13,p12,p11) <= std_logic_vector'("XXXXXXXX");
    end if;
  end process;
end architecture;

------------------------------------------------------------------------------
-- RAM dinamica 4416 (16K x 4)
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity ram4416 is
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18 : inout std_logic := 'Z');
end entity;
architecture sim of ram4416 is
  type mem_t is array (0 to 16383) of std_logic_vector(3 downto 0);
  signal g, w, ras, cas : std_logic;
  signal ad : std_logic_vector(7 downto 0);
  signal dq_in, dq_out : std_logic_vector(3 downto 0);
  signal drive : std_logic := '0';
begin
  g <= to_x01(p1); w <= to_x01(p4); ras <= to_x01(p5); cas <= to_x01(p16);
  ad <= to_x01(p10) & to_x01(p6) & to_x01(p7) & to_x01(p8) & to_x01(p11) & to_x01(p12) & to_x01(p13) & to_x01(p14);
  dq_in <= to_x01(p17) & to_x01(p15) & to_x01(p3) & to_x01(p2);
  process (ras, cas, w)
    variable mem : mem_t := (others => "0101");   -- conteudo inicial qualquer
    variable row : std_logic_vector(7 downto 0);
    variable col : std_logic_vector(5 downto 0);
    variable active : boolean := false;
    variable idx : integer;
  begin
    if falling_edge(ras) then row := ad; end if;
    if falling_edge(cas) and ras = '0' then col := ad(6 downto 1); active := true; end if;
    if cas /= '0' or ras /= '0' then
      if cas /= '0' then active := false; end if;
    end if;
    if active and not is_x(row) and not is_x(col) then
      idx := to_integer(unsigned(row)) * 64 + to_integer(unsigned(col));
      if w = '0' and (falling_edge(w) or falling_edge(cas)) then mem(idx) := dq_in; end if;
      dq_out <= mem(idx);
    else
      dq_out <= "XXXX";
    end if;
    if active and cas = '0' then drive <= '1'; else drive <= '0'; end if;
  end process;
  (p17, p15, p3, p2) <= dq_out when drive = '1' and w = '1' and g = '0' else std_logic_vector'("ZZZZ");
end architecture;

------------------------------------------------------------------------------
-- RAM dinamica 4464 (64K x 4)
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity ram4464 is
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18 : inout std_logic := 'Z');
end entity;
architecture sim of ram4464 is
  type mem_t is array (0 to 65535) of std_logic_vector(3 downto 0);
  signal g, w, ras, cas : std_logic;
  signal ad : std_logic_vector(7 downto 0);
  signal dq_in, dq_out : std_logic_vector(3 downto 0);
  signal drive : std_logic := '0';
begin
  g <= to_x01(p1); w <= to_x01(p4); ras <= to_x01(p5); cas <= to_x01(p16);
  ad <= to_x01(p10) & to_x01(p6) & to_x01(p7) & to_x01(p8) & to_x01(p11) & to_x01(p12) & to_x01(p13) & to_x01(p14);
  dq_in <= to_x01(p17) & to_x01(p15) & to_x01(p3) & to_x01(p2);
  process (ras, cas, w)
    variable mem : mem_t := (others => "0101");   -- conteudo inicial qualquer
    variable row : std_logic_vector(7 downto 0);
    variable col : std_logic_vector(7 downto 0);
    variable active : boolean := false;
    variable idx : integer;
  begin
    if falling_edge(ras) then row := ad; end if;
    if falling_edge(cas) and ras = '0' then col := ad; active := true; end if;
    if cas /= '0' or ras /= '0' then
      if cas /= '0' then active := false; end if;
    end if;
    if active and not is_x(row) and not is_x(col) then
      idx := to_integer(unsigned(row)) * 256 + to_integer(unsigned(col));
      if w = '0' and (falling_edge(w) or falling_edge(cas)) then mem(idx) := dq_in; end if;
      dq_out <= mem(idx);
    else
      dq_out <= "XXXX";
    end if;
    if active and cas = '0' then drive <= '1'; else drive <= '0'; end if;
  end process;
  (p17, p15, p3, p2) <= dq_out when drive = '1' and w = '1' and g = '0' else std_logic_vector'("ZZZZ");
end architecture;

------------------------------------------------------------------------------
-- 74LS157 : 4 x multiplexador 2:1
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all;
entity ls157 is
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16 : inout std_logic := 'Z');
end entity;
architecture sim of ls157 is
  signal s, g : std_logic;
begin
  s <= to_x01(p1); g <= to_x01(p15);
  p4  <= '0' when g = '1' else to_x01(p2)  when s = '0' else to_x01(p3);
  p7  <= '0' when g = '1' else to_x01(p5)  when s = '0' else to_x01(p6);
  p9  <= '0' when g = '1' else to_x01(p11) when s = '0' else to_x01(p10);
  p12 <= '0' when g = '1' else to_x01(p14) when s = '0' else to_x01(p13);
end architecture;

------------------------------------------------------------------------------
-- 74LS244 : 2 x 4 buffers com saida de 3 estados
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all;
entity ls244 is
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18,p19,p20 : inout std_logic := 'Z');
end entity;
architecture sim of ls244 is
  signal g1, g2 : std_logic;
begin
  g1 <= to_x01(p1); g2 <= to_x01(p19);
  p18 <= to_x01(p2)  when g1 = '0' else 'Z';  p16 <= to_x01(p4)  when g1 = '0' else 'Z';
  p14 <= to_x01(p6)  when g1 = '0' else 'Z';  p12 <= to_x01(p8)  when g1 = '0' else 'Z';
  p9  <= to_x01(p11) when g2 = '0' else 'Z';  p7  <= to_x01(p13) when g2 = '0' else 'Z';
  p5  <= to_x01(p15) when g2 = '0' else 'Z';  p3  <= to_x01(p17) when g2 = '0' else 'Z';
end architecture;

------------------------------------------------------------------------------
-- 74LS245 : transceptor de 8 bits (DIR=1 : A para B)
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all;
entity ls245 is
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18,p19,p20 : inout std_logic := 'Z');
end entity;
architecture sim of ls245 is
  signal dir, oe : std_logic;
  signal ab, ba : boolean;
begin
  dir <= to_x01(p1); oe <= to_x01(p19);
  ab <= oe = '0' and dir = '1';  ba <= oe = '0' and dir = '0';
  p18 <= to_x01(p2) when ab else 'Z'; p17 <= to_x01(p3) when ab else 'Z'; p16 <= to_x01(p4) when ab else 'Z';
  p15 <= to_x01(p5) when ab else 'Z'; p14 <= to_x01(p6) when ab else 'Z'; p13 <= to_x01(p7) when ab else 'Z';
  p12 <= to_x01(p8) when ab else 'Z'; p11 <= to_x01(p9) when ab else 'Z';
  p2 <= to_x01(p18) when ba else 'Z'; p3 <= to_x01(p17) when ba else 'Z'; p4 <= to_x01(p16) when ba else 'Z';
  p5 <= to_x01(p15) when ba else 'Z'; p6 <= to_x01(p14) when ba else 'Z'; p7 <= to_x01(p13) when ba else 'Z';
  p8 <= to_x01(p12) when ba else 'Z'; p9 <= to_x01(p11) when ba else 'Z';
end architecture;

------------------------------------------------------------------------------
-- 74LS32 : 4 x OR de 2 entradas
------------------------------------------------------------------------------
library ieee; use ieee.std_logic_1164.all;
entity ls32 is
  port (p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14 : inout std_logic := 'Z');
end entity;
architecture sim of ls32 is
begin
  p3  <= to_x01(p1)  or to_x01(p2);
  p6  <= to_x01(p4)  or to_x01(p5);
  p8  <= to_x01(p9)  or to_x01(p10);
  p11 <= to_x01(p12) or to_x01(p13);
end architecture;
