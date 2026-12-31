-- Banco de ensaio da placa TC2048 gerada a partir do PCB.
-- So' fornece: o cristal (14,112 MHz no pino XTAL do SCLD) e o reset de arranque.
-- Tudo o resto e' observado nos pinos do Z80 e do SCLD.
-- captura dos pinos de video para um ficheiro: 2 amostras por pixel, 2 quadros
library ieee; use ieee.std_logic_1164.all; use std.textio.all;
entity vcap is
  generic (FNAME : string; START_MS : integer);
  port (clk, r, g, b, bright, csync : in std_logic);
end entity;
architecture sim of vcap is
begin
  process (clk)
    file f : text;
    variable l : line;
    variable n : integer := 0;
    variable opened : boolean := false;
    variable v : integer;
    constant NS : integer := 2 * 312 * 896 + 2000;
    function bi(s : std_logic) return integer is begin if to_x01(s) = '1' then return 1; else return 0; end if; end function;
  begin
    if rising_edge(clk) and START_MS > 0 and now >= START_MS * 1 ms and n < NS then
      if not opened then file_open(f, FNAME, write_mode); opened := true; end if;
      v := bi(csync) * 16 + bi(bright) * 8 + bi(g) * 4 + bi(r) * 2 + bi(b);
      write(l, character'val(48 + v)); n := n + 1;
      if n mod 896 = 0 or n = NS then writeline(f, l); end if;
      if n = NS then file_close(f); end if;
    end if;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
use std.textio.all;

entity tb_tc2048 is
  generic (
    ROM_FILE  : string  := "128k.rom";
    ROM_KIND  : integer := 3;
    W2_CLOSED : boolean := true;
    SJ1_23    : boolean := true;
    SJ2_23    : boolean := true;
    W3_CLOSED : boolean := false;
    JMP5_FITTED : boolean := true;
    U15_FITTED  : boolean := true;
    R13_20_FITTED : boolean := false;
    RUN_MS    : integer := 5;        -- duracao da simulacao
    CAP_MS    : integer := 0;        -- instante em que comeca a captura de video (0 = sem captura)
    CAP2_MS   : integer := 0;        -- segunda captura
    CAP3_MS   : integer := 0;        -- terceira captura
    KEY_MS    : integer := 0;        -- instante em que comeca a carregar nas teclas (0 = sem teclas)
    KEY_ENTER : boolean := false;
    TAG       : string  := "run"
  );
end entity;

architecture sim of tb_tc2048 is
  constant HALF : time := 35431 ps;                -- 14,112 MHz
  signal clk : std_logic := '0';
  signal done : boolean := false;
  signal a : std_logic_vector(15 downto 0);
  signal d : std_logic_vector(7 downto 0);
  signal reset_n, m1, mreq, iorq, rd, wr, cpuclk, halt, int : std_logic;
  signal r, g, b, bright, csync : std_logic;
  signal krow : std_logic_vector(8 downto 1);
  signal kb : std_logic_vector(4 downto 0);
  signal key_j, key_p, key_ss, key_en : boolean := false;
  signal m1_d, mreq_d, iorq_d : std_logic;
  signal a_d : std_logic_vector(15 downto 0);   -- estado dos sinais 10 ns antes (durante o ciclo)

  type rom_t is array (0 to 32767) of integer;
  impure function load return rom_t is
    type cf is file of character; file f : cf open read_mode is ROM_FILE;
    variable m : rom_t; variable c : character;
  begin
    for i in rom_t'range loop if not endfile(f) then read(f, c); m(i) := character'pos(c); else m(i) := m(i mod 16384); end if; end loop; return m;
  end function;
  constant ROM : rom_t := load;

  signal n_fetch, n_fetch_rom, e_fetch_rom, n_rd_ram, e_rd_ram, n_wr_ram, n_x, n_x_cpu : integer := 0;
  signal n_io_wr, n_int : integer := 0;
  signal cpu_edges : integer := 0;
  signal ramtop_lo, ramtop_hi : integer := -1;
  signal last_pc : integer := 0;
  signal border : integer := -1;
  signal pg_bank : integer := 0;   -- 7FFD bits 2-0
  signal pg_rom  : integer := 0;   -- 7FFD bit 4
  signal pg_lock : boolean := false;
  signal n_7ffd  : integer := 0;
  signal last_7ffd : integer := -1;
  type hist_t is array (0 to 7) of integer;
  signal hist : hist_t := (others => 0);     -- amostras de video por cor (G R B)

  function hex(v : integer; n : integer) return string is
    constant H : string := "0123456789ABCDEF"; variable s : string(1 to n); variable x : integer := v;
  begin
    for i in n downto 1 loop s(i) := H(x mod 16 + 1); x := x / 16; end loop; return s;
  end function;
begin
  clk <= not clk after HALF when not done else '0';
  a_d <= to_x01(a) after 10 ns;
  m1_d <= to_x01(m1) after 10 ns; mreq_d <= to_x01(mreq) after 10 ns; iorq_d <= to_x01(iorq) after 10 ns;

  -- reset de arranque: o condensador C49 mantem RESET a 0, depois a R4 puxa-o a 5 V
  reset_n <= '0', 'Z' after 300 us;

  dut : entity work.tc2048_board
    generic map (ROM_FILE => ROM_FILE, ROM_KIND => ROM_KIND, W2_CLOSED => W2_CLOSED, W3_CLOSED => W3_CLOSED,
                 JMP5_FITTED => JMP5_FITTED, U15_FITTED => U15_FITTED, R13_20_FITTED => R13_20_FITTED, SJ1_23 => SJ1_23, SJ2_23 => SJ2_23)
    port map (
      n_XTA0 => clk, n_RESET => reset_n,
      n_A0 => a(0), n_A1 => a(1), n_A2 => a(2), n_A3 => a(3), n_A4 => a(4), n_A5 => a(5), n_A6 => a(6), n_A7 => a(7),
      n_A8 => a(8), n_A9 => a(9), n_A10 => a(10), n_A11 => a(11), n_A12 => a(12), n_A13 => a(13), n_A14 => a(14), n_A15 => a(15),
      n_D0 => d(0), n_D1 => d(1), n_D2 => d(2), n_D3 => d(3), n_D4 => d(4), n_D5 => d(5), n_D6 => d(6), n_D7 => d(7),
      n_M1 => m1, n_MREQ => mreq, n_IORQ => iorq, n_RD => rd, n_WR => wr, n_CPUCLK => cpuclk, n_HALT => halt, n_INT => int,
      n_KROW1 => krow(1), n_KROW2 => krow(2), n_KROW3 => krow(3), n_KROW4 => krow(4),
      n_KROW5 => krow(5), n_KROW6 => krow(6), n_KROW7 => krow(7), n_KROW8 => krow(8),
      n_KB0 => kb(0), n_KB1 => kb(1), n_KB2 => kb(2), n_KB3 => kb(3), n_KB4 => kb(4),
      n_R => r, n_G => g, n_B => b, n_BRIGHT => bright, n_CSYNC => csync);

  process (clk) variable v : integer; begin
    if rising_edge(clk) and not is_x(to_x01(g)) and not is_x(to_x01(r)) and not is_x(to_x01(b)) then
      v := 0; if to_x01(g) = '1' then v := v + 4; end if; if to_x01(r) = '1' then v := v + 2; end if; if to_x01(b) = '1' then v := v + 1; end if;
      hist(v) <= hist(v) + 1;
    end if;
  end process;
  process (cpuclk) begin if rising_edge(cpuclk) then cpu_edges <= cpu_edges + 1; end if; end process;
  process (int) begin if falling_edge(int) then n_int <= n_int + 1; end if; end process;

  -- leituras: observadas no flanco de subida de RD, nos pinos do Z80
  process (rd)
    file f : text open write_mode is TAG & "_fetch.log";
    variable l : line;
    type sh_t is array (0 to 65535) of integer;
    variable dummy : integer;
    variable ad, dv : integer;
  begin
    if rising_edge(rd) and mreq_d = '0' and to_x01(reset_n) = '1' then
      if is_x(a_d) or is_x(to_x01(d)) then
        null;   -- contado no processo da RAM
      else
        ad := to_integer(unsigned(a_d)); dv := to_integer(unsigned(to_x01(d)));
        if m1_d = '0' then
          n_fetch <= n_fetch + 1; last_pc <= ad;
          if n_fetch < 48 then
            write(l, string'("M1 ") & hex(ad, 4) & " : " & hex(dv, 2));
            if ad < 16384 then write(l, string'("   ROM=") & hex(ROM(ad + 16384 * pg_rom), 2)); if ROM(ad + 16384 * pg_rom) = dv then write(l, string'(" ok")); else write(l, string'(" ERRO")); end if; end if;
            writeline(f, l);
          end if;
        end if;
        if ad < 16384 then
          n_fetch_rom <= n_fetch_rom + 1;
          if ROM(ad + 16384 * pg_rom) /= dv then e_fetch_rom <= e_fetch_rom + 1; end if;
        end if;
      end if;
    end if;
  end process;

  -- RAM: memoria-sombra de tudo o que o Z80 escreve, comparada em cada leitura
  process (rd, wr)
    type sh_t is array (0 to 131071) of integer;
    variable sh : sh_t := (others => -1);
    variable ad, dv : integer;
    -- endereco fisico: 4000h = banco 5, 8000h = banco 2, C000h = banco do 7FFD
    impure function fis(a : integer) return integer is
    begin
      if a < 32768 then return 5 * 16384 + (a mod 16384);
      elsif a < 49152 then return 2 * 16384 + (a mod 16384);
      else return pg_bank * 16384 + (a mod 16384); end if;
    end function;
    file f : text open write_mode is TAG & "_ram.log";
    variable l : line;
  begin
    -- o Z80 escreveu um valor indefinido (registo que o programa nunca carregou)
    if rising_edge(wr) and mreq_d = '0' and not is_x(a) and is_x(to_x01(d)) then
      if to_integer(unsigned(a)) >= 16384 then sh(fis(to_integer(unsigned(a)))) := -2; end if;
    end if;
    if rising_edge(wr) and mreq_d = '0' and not is_x(a) and not is_x(to_x01(d)) then
      ad := to_integer(unsigned(a)); dv := to_integer(unsigned(to_x01(d)));
      if ad >= 16384 then
        sh(fis(ad)) := dv; n_wr_ram <= n_wr_ram + 1;
        if ad = 16#5CB4# then ramtop_lo <= dv; end if;
        if ad = 16#5CB5# then ramtop_hi <= dv; end if;
      end if;
    end if;
    if rising_edge(wr) and iorq_d = '0' and not is_x(a) and not is_x(to_x01(d)) then
      n_io_wr <= n_io_wr + 1;
      if a(0) = '0' then border <= to_integer(unsigned(to_x01(d))) mod 8; end if;
      if a(15) = '0' and a(1) = '0' and not pg_lock then
        dv := to_integer(unsigned(to_x01(d)));
        pg_bank <= dv mod 8; pg_rom <= (dv / 16) mod 2; pg_lock <= (dv / 32) mod 2 = 1;
        n_7ffd <= n_7ffd + 1; last_7ffd <= dv;
      end if;
    end if;
    if rising_edge(rd) and mreq_d = '0' and to_x01(reset_n) = '1' and (is_x(a_d) or is_x(to_x01(d))) then
      if not is_x(a_d) and to_integer(unsigned(a_d)) >= 16384 and sh(fis(to_integer(unsigned(a_d)))) = -2 then
        n_x_cpu <= n_x_cpu + 1;
      else
        n_x <= n_x + 1;
        if n_x < 30 then
          write(l, string'("leitura indefinida: A="));
          for i in 15 downto 0 loop write(l, std_logic'image(a_d(i))(2)); end loop;
          write(l, string'(" D="));
          for i in 7 downto 0 loop write(l, std_logic'image(d(i))(2)); end loop;
          write(l, string'(" em ") & time'image(now)); writeline(f, l);
        end if;
      end if;
    end if;
    if rising_edge(rd) and mreq_d = '0' and not is_x(a_d) and not is_x(to_x01(d)) then
      ad := to_integer(unsigned(a_d)); dv := to_integer(unsigned(to_x01(d)));
      if ad >= 16384 and sh(fis(ad)) >= 0 then
        n_rd_ram <= n_rd_ram + 1;
        if sh(fis(ad)) /= dv then
          e_rd_ram <= e_rd_ram + 1;
          if e_rd_ram < 30 then
            write(l, string'("RAM ") & hex(ad, 4) & " leu " & hex(dv, 2) & " esperado " & hex(sh(fis(ad)), 2) & " banco " & integer'image(fis(ad) / 16384) & " em " & time'image(now)); writeline(f, l);
          end if;
        end if;
      end if;
    end if;
  end process;

  cap1 : entity work.vcap generic map (FNAME => TAG & "_video.txt",  START_MS => CAP_MS)  port map (clk, r, g, b, bright, csync);
  cap2 : entity work.vcap generic map (FNAME => TAG & "_video2.txt", START_MS => CAP2_MS) port map (clk, r, g, b, bright, csync);
  cap3 : entity work.vcap generic map (FNAME => TAG & "_video3.txt", START_MS => CAP3_MS) port map (clk, r, g, b, bright, csync);

  -- teclado: cada tecla liga uma linha (KROW, que vem do endereco pelos diodos D1-D8) a uma coluna (KB)
  -- sequencia: J (LOAD), SYMBOL SHIFT+P (") duas vezes e, se KEY_ENTER, ENTER
  process (krow, key_j, key_p, key_ss, key_en)
    variable c : std_logic_vector(4 downto 0);
  begin
    c := "ZZZZZ";
    if key_j  and to_x01(krow(7)) = '0' then c(3) := '0'; end if;   -- A14: ENTER L K J H
    if key_en and to_x01(krow(7)) = '0' then c(0) := '0'; end if;
    if key_p  and to_x01(krow(6)) = '0' then c(0) := '0'; end if;   -- A13: P O I U Y
    if key_ss and to_x01(krow(8)) = '0' then c(1) := '0'; end if;   -- A15: SPACE SYM M N B
    kb <= c;
  end process;
  process
    procedure tecla(signal k : out boolean; signal k2 : out boolean; both : boolean) is
    begin
      k <= true; if both then k2 <= true; end if;
      wait for 70 ms; k <= false; k2 <= false; wait for 90 ms;
    end procedure;
  begin
    if KEY_MS > 0 then
      wait for KEY_MS * 1 ms;
      tecla(key_j, key_ss, false);
      tecla(key_p, key_ss, true);
      tecla(key_p, key_ss, true);
      if KEY_ENTER then wait for 120 ms; tecla(key_en, key_ss, false); end if;
    end if;
    wait;
  end process;

  process
    file f : text open write_mode is TAG & "_resumo.txt";
    variable l : line;
    procedure p(s : string) is begin write(l, s); writeline(f, l); report s severity note; end procedure;
  begin
    wait for RUN_MS * 1 ms;
    p("tempo simulado           : " & integer'image(RUN_MS) & " ms");
    p("relogio do Z80 (CPUCLK)  : " & integer'image(cpu_edges / RUN_MS) & " kHz");
    p("buscas de instrucao (M1) : " & integer'image(n_fetch));
    p("leituras da ROM          : " & integer'image(n_fetch_rom) & "   erradas: " & integer'image(e_fetch_rom));
    p("escritas na RAM          : " & integer'image(n_wr_ram));
    p("leituras da RAM conferidas: " & integer'image(n_rd_ram) & "   erradas: " & integer'image(e_rd_ram));
    p("leituras indefinidas (X) : " & integer'image(n_x));
    p("leituras de valores indefinidos escritos pelo proprio Z80 (registos nunca carregados): " & integer'image(n_x_cpu));
    p("escritas em portos       : " & integer'image(n_io_wr) & "   cor da borda: " & integer'image(border));
    p("interrupcoes (INT)       : " & integer'image(n_int));
    p("RAMTOP escrito (5CB4/5)  : " & integer'image(ramtop_hi) & "," & integer'image(ramtop_lo));
    p("ultimo PC                : " & hex(last_pc, 4));
    p("escritas no porto 7FFD   : " & integer'image(n_7ffd) & "   ultimo valor: " & integer'image(last_7ffd) & "   banco " & integer'image(pg_bank) & "   ROM " & integer'image(pg_rom));
    p("amostras de video por cor (preto azul vermelho magenta verde ciano amarelo branco):");
    p("  " & integer'image(hist(0)) & " " & integer'image(hist(1)) & " " & integer'image(hist(2)) & " " & integer'image(hist(3)) & " " & integer'image(hist(4)) & " " & integer'image(hist(5)) & " " & integer'image(hist(6)) & " " & integer'image(hist(7)));
    done <= true;
    wait;
  end process;
end architecture;
