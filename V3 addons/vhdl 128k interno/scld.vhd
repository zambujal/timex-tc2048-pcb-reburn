--
-- TIMEX(tm) SCLD 2068 Model
--
--  (c) by Load ZX Museum <curator@loadzx.com>
--  (c) by Alvaro Lopes <alvieboy@alvie.com>
--  (c) by Paulo Cortesao <cortesao.paulo@outlook.pt>
--  (c) by Antonio Vitor <nao tenho email nem telefone>
--
-- This TIMEX(tm) SCLD 2068 Model is licensed under a
-- Creative Commons Attribution-ShareAlike 4.0 International License.
--
-- You should have received a copy of the license along with this
-- work. If not, see <https://creativecommons.org/licenses/by-sa/4.0/>.
--
-- TIMEX is a trademark of TIMEX GROUP USA, INC
--
-- The authors of this work are not affiliated, sponsored or have any
-- partnership with the trademark holders. The trademark holders do not
-- sponsor or endorse this work or any of its authors
--


-- ---------------------------------------------------------------------------
-- scld_128: modo Spectrum 128K. Fica neste ficheiro para nao ser preciso
-- juntar outro ao projecto do ISE.
-- ---------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.numeric_std.all;

entity scld_128 is
  generic (
    INTERNO       : boolean := false   -- true: modo 128K sempre ligado, sem o F4 = F0 do DivTIESUS
  );
  port (
    clk_i         : in std_logic;
    hcounter_i    : in std_logic_vector(1 downto 0);
    D_i           : in std_logic_vector(7 downto 0);
    A_i           : in std_logic_vector(15 downto 0);
    IORQ_i        : in std_logic;
    MREQ_i        : in std_logic;
    WR_i          : in std_logic;
    TS_i          : in std_logic;
    banksel_i     : in std_logic_vector(7 downto 0);   -- porto F4
    modo128_o     : out std_logic;
    bank_o        : out std_logic_vector(2 downto 0);  -- 7FFD bits 2-0
    screen_o      : out std_logic;                     -- 7FFD bit 3
    rom_o         : out std_logic;                     -- 7FFD bit 4 (ROM 0 = editor 128, ROM 1 = BASIC 48)
    ext_o         : out std_logic                      -- 7FFD bit 6 (Pentagon 256)
  );
end entity scld_128;

architecture beh of scld_128 is

  signal modo128_s    : std_logic;
  signal idle_r       : unsigned(10 downto 0) := (others => '0');
  signal reset_s      : std_logic;
  signal bank_r       : std_logic_vector(2 downto 0) := "000";
  signal screen_r     : std_logic := '0';
  signal lock_r       : std_logic := '0';
  signal ext_r        : std_logic := '0';
  signal rom_r        : std_logic := '0';

begin

  modo128_s <= '1' when banksel_i = x"F0" or INTERNO else '0';

  -- Detector de reset: MREQ parado (alto) durante 2048 ciclos.
  process(clk_i)
  begin
    if rising_edge(clk_i) then
      if MREQ_i='0' then
        idle_r <= (others => '0');
      elsif idle_r /= (idle_r'range => '1') then
        idle_r <= idle_r + 1;
      end if;
    end if;
  end process;
  reset_s <= '1' when idle_r = (idle_r'range => '1') else '0';

  -- Porto 7FFD, amostrado como os outros portos em scld_regs.
  process(clk_i)
  begin
    if falling_edge(clk_i) then
      if reset_s='1' or modo128_s='0' then
        bank_r   <= "000";
        screen_r <= '0';
        lock_r   <= '0';
        ext_r    <= '0';
        rom_r    <= '0';
      elsif hcounter_i(1 downto 0)="00" then
        if IORQ_i='0' and WR_i='0' and TS_i='0' and MREQ_i='1'
           and A_i(15)='0' and A_i(1)='0' and lock_r='0' then
          bank_r   <= D_i(2 downto 0);
          screen_r <= D_i(3);
          rom_r    <= D_i(4);
          lock_r   <= D_i(5);
          ext_r    <= D_i(6);
        end if;
      end if;
    end if;
  end process;

  modo128_o <= modo128_s;
  bank_o    <= bank_r;
  screen_o  <= screen_r;
  rom_o     <= rom_r;
  ext_o     <= ext_r;

end beh;


-- ---------------------------------------------------------------------------
-- SCLD
-- ---------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.numeric_std.all;
use IEEE.std_logic_misc.all;
library work;
-- synthesis translate_off
use work.SCLDPKG.all;
use work.txt_util.all;
-- synthesis translate_on

entity SCLD is
  port (

    SCLD_CLK      : in std_logic;
    A_i           : in std_logic_vector(15 downto 0);
    D_i           : in std_logic_vector(7 downto 0);
    KB_i          : in std_logic_vector(4 downto 0);
    TPIN_i        : in std_logic;
    MREQ_i        : in std_logic;
    IORQ_i        : in std_logic;
    RD_i          : in std_logic;
    WR_i          : in std_logic;
    RFSH_i        : in std_logic;
    P5060_i       : in std_logic;
    -- O pino do BE nao tem uso no Timmy: passa a dar o BNK (U13 pino 14),
    -- o bit de coluna do MA0 que escolhe o banco 5 ou 7 na RAM de video.
    BNK_o         : out std_logic;
    RAS_o         : out std_logic;
    CAS_o         : out std_logic;
    TS_o          : out std_logic;
    RDN_o         : out std_logic;
    MUX_o         : out std_logic;
    CAS2_o        : out std_logic;
    CAS1_o        : out std_logic;
    MWE_o         : out std_logic;
    CPUCLK_o      : out std_logic;
    CPUCLKB_o     : out std_logic;
    CSYNC_o       : out std_logic;
    TPOUT_o       : out std_logic;
    MA_o          : out std_logic_vector(7 downto 0);
    MA_oe_o       : out std_logic;
    R_o           : out std_logic;
    G_o           : out std_logic;
    B_o           : out std_logic;
    BRIGHT_o      : out std_logic;
    A7RB_o        : out std_logic;
    ROMCS_o       : out std_logic;
    ROSCS_o       : out std_logic;
    EXROM_o       : out std_logic;
	 	 EPROM_CE_o    : out std_logic ; -- Para pino 132
    AYCLK_o       : out std_logic;
    BC1_o         : out std_logic;
    BDIR_o        : out std_logic;
    D_o           : out std_logic_vector(7 downto 0);
    D_oe_o        : out std_logic;
    INT_oe_o      : out std_logic;  -- Interrupt is open-drain. When 1 here, it should output zero.

    -- Other misc outputs
    HSYNC_o       : out std_logic;
    VSYNC_o       : out std_logic
  );
end entity SCLD;

architecture sim of SCLD is

  -- 'X' for synthesis, '0' for simulation
  constant DONTCARE               : std_logic := '0';

  signal vdisplay_s               : std_logic;
  signal TS_s                     : std_logic;
  signal TSBUF_s                  : std_logic;
  signal hblank_s                 : std_logic;
  signal dlatch_s                 : std_logic;
  signal alatch_s                 : std_logic;
  signal contention_s             : std_logic;
  signal mreq_active_s            : std_logic;
  signal MREQ_d1_s               : std_logic;
  signal MREQ_d2_s               : std_logic;
  signal MREQ_d3_s               : std_logic;
  signal ras_address_s            : std_logic_vector(7 downto 0);
  signal cas_attribute_address_s  : std_logic_vector(6 downto 1); -- 6 bits only
  signal cas_bitmap_address_s     : std_logic_vector(6 downto 1);
  signal CPUCLK_s                 : std_logic;
  signal CPUCLKB_s                : std_logic;
  signal ayclk_s                  : std_logic;
  signal MA_s                     : std_logic_vector(7 downto 0);

  signal ROMCS_s                      : std_logic;
  signal EXROM_s                      : std_logic;
  signal ROSCS_s                      : std_logic;
  

  signal prevsync_s               : std_logic;
  signal VRAM_address_s           : std_logic;
  signal EXTRAM_address_s         : std_logic;

  signal hcounter_s               : unsigned(9 downto 0);
  signal vcounter_s               : unsigned(8 downto 0);
  signal flash_s                  : std_logic;

  signal CAS_r                    : std_logic := '1';
  signal CAS1_r                   : std_logic := '1';
  signal CAS2_r                   : std_logic := '1';
  signal RAS_r                    : std_logic := '1';

  signal csync_s                  : std_logic;
  signal shreg_r                  : std_logic_vector(11 downto 0);
  signal bitmap_data_r            : std_logic_vector(7 downto 0);
  signal MUX_r                    : std_logic := '1';
  signal A6_r                     : std_logic := '1';
  signal A7RB_r                   : std_logic := '1';
  signal RFSH_r                   : std_logic := '1';
                                  
  signal MUXDLY_r                 : std_logic := '1';
  signal MREQ_dly_r               : std_logic := '1';
  signal MREQ_dly28_r             : std_logic := '1';
  -- port FF registers
  signal screenmode_s             : std_logic_vector(2 downto 0);
  signal hirescolor_s             : std_logic_vector(2 downto 0);
  signal disableint_s             : std_logic;
  signal bank_s                   : std_logic; -- 0: dock, 1: exrom.

  -- port FE registers
  signal border_s                 : std_logic_vector(2 downto 0);
  signal ay128_en_s               : std_logic := '0';  -- porto F3 bit 0
  signal blackfix_en_s            : std_logic := '0';  -- porto F3 bit 1
  signal ear_s                    : std_logic;

  -- port F4 registers
  signal banksel_s                : std_logic_vector(7 downto 0) := (others => '0'); -- '0': HOME, '1': DOCK/EXROM


  signal shreg_data_in_s          : std_logic_vector(7 downto 0);
  signal attr_r                   : std_logic_vector(7 downto 0); -- Current attribute being used
  signal attr_q_r                 : std_logic_vector(7 downto 0); -- Latched attribute for odd positions


  signal R_r                      : std_logic;
  signal G_r                      : std_logic;
  signal B_r                      : std_logic;
  signal BRIGHT_r                 : std_logic;



  signal aload_s                  : std_logic;
  signal dload_s                  : std_logic;

  signal hdisplay_s               : std_logic;
  signal nrequest_rd_s            : std_logic;

  signal RDN_s                    : std_logic;

  signal CASCPU_s                 : std_logic;
  signal current_banksel_s        : std_logic;
  signal refresh_ras_s            : std_logic;
  signal refresh_en_r             : std_logic := '1';
  
  signal EXROM_r  : std_logic := '1';
signal ROMCS_r  : std_logic := '1';  
signal ROSCS_r  : std_logic := '1';
  
  signal refresh_ras_dly            : std_logic;
	 
  signal bdir_s                   : std_logic;
  signal bc1_s                    : std_logic;
  signal bank_index_s             : std_logic_vector(2 downto 0);
  signal internal_io_port_s       : std_logic;

  -- modo 128K (scld_128.vhd)
  signal BE_i                     : std_logic;  -- o pino agora e' o BNK; BE sempre inactivo
  signal modo128_s                : std_logic;
  signal tempo128_s               : std_logic;  -- porto F3 bit 2
  signal t128_s                   : std_logic;  -- tempos do 128K activos
  signal pentaf3_s                : std_logic;  -- porto F3 bit 7
  signal penta_s                  : std_logic;  -- tempos do Pentagon activos
  signal cont13_s                 : std_logic;  -- porto F3 bit 3
  signal contended_s              : std_logic;  -- acesso com contencao
  signal specf3_s                 : std_logic;  -- porto F3 bit 4
  signal floatbus_s               : std_logic;  -- porto F3 bit 5: FF = barramento flutuante
  signal fbus_s                   : std_logic;  -- FF = barramento flutuante (bit 5 do F3)
  -- barramento flutuante (modo -float): os 4 bytes que o video leu no ultimo grupo
  signal fb_ok_r                  : std_logic := '0';
  signal fb_byte_s                : std_logic_vector(7 downto 0);
  signal spec_s                   : std_logic;  -- contencao como num Spectrum (so' no modo 128K)
  signal ioport_s                 : std_logic;  -- porta de E/S que o SCLD le
  signal bank128_s                : std_logic_vector(2 downto 0);
  signal ext128_s                 : std_logic;  -- 7FFD bit 6: com o F3 bit 7, bancos 8-15 (Pentagon 256)
  signal screen128_s              : std_logic;
  signal vram128_s                : std_logic;  -- acesso do CPU ao banco 5 ou 7 em C000h
  -- modo sombra (porto F3 bit 6): leituras da RAM de video servidas pela SRAM do DivTIESUS
  signal sombra_s                 : std_logic;  -- porto F3 bit 6
  -- Pentagon intercalado (F3 bits 6 e 7, sem hi-res): T pares do grupo de 8 para o
  -- video, T impares para as escritas do CPU na 4464. Ver o bloco "INTERCALADO".
  signal inter_s                  : std_logic;
  signal inter_r                  : std_logic := '0';
  signal vreg_s                   : std_logic;  -- zona de leitura do video (192 linhas, 128 T)
  signal nreg_s                   : std_logic;  -- a zona no ciclo seguinte
  signal fase_s                   : std_logic_vector(1 downto 0); -- ciclo dentro do T (0..3)
  signal F_r                      : std_logic := '0';  -- ciclos 0-2 do T (flanco descendente)
  signal Rr_r                     : std_logic := '0';  -- ciclos 0,5-3,5 (flanco ascendente)
  signal Cr_r                     : std_logic := '0';  -- ciclos 1,5-3,5 (flanco ascendente)
  signal vslot_s                  : std_logic;  -- T do video (T par na zona do video)
  signal wslot_r                  : std_logic := '0';  -- T de escrita do CPU na 4464
  signal wdone_r                  : std_logic := '0';  -- a escrita deste ciclo do CPU ja' foi feita
  signal wpend_s                  : std_logic;
  signal vramint_s                : std_logic;
  signal tsr_r                    : std_logic := '0';
  signal Cw_r                     : std_logic := '0';  -- escrita: CAS 2,5 - 4,0
  signal M_r                      : std_logic := '0';  -- escrita: MUX na coluna 1,0 - 4,0
  signal muxint_s                 : std_logic;
  -- v5: o dono de cada T decide-se no fim do T anterior
  signal vid_r                    : std_logic := '0';   -- este T e' do video
  signal typ_r                    : std_logic_vector(1 downto 0) := "00"; -- 0 bmp n+1, 1 bmp n, 2 atr n, 3 atr n+1
  signal pb1_r, pb0_r             : std_logic := '0';   -- bitmap n+1 / n ainda por ler neste grupo
  signal kn_s                     : std_logic_vector(2 downto 0);  -- o T seguinte (0-7)
  signal wnext_s, vnext_s         : std_logic;
  signal tnext_s                  : std_logic_vector(1 downto 0);
  signal ayext_s                  : std_logic;
  signal ayw_s                    : std_logic;
  signal tsf_r                    : std_logic := '0';
  signal tsint_s                  : std_logic;  -- 245 fechado: ciclos 0,5-4 do T do video
  signal rasint_s                 : std_logic;
  signal Kc_r                     : std_logic := '0';
  signal pa0_r, pa1_r, aced_r      : std_logic := '0';
  signal attr_n_r                 : std_logic_vector(7 downto 0);
  signal rf_s                     : std_logic;
  signal cv0_s                    : std_logic;
  signal casint_s                 : std_logic;
  signal MAint_s                  : std_logic_vector(7 downto 0);
  signal v_bmp0_r                 : std_logic_vector(7 downto 0) := (others => '0');
  signal v_atr0_r                 : std_logic_vector(7 downto 0) := (others => '0');
  signal hold_s                   : std_logic;
  signal io_cnt_r                 : unsigned(1 downto 0) := "00";
  signal contention_t_s           : std_logic;
  signal TSold_s                  : std_logic;
  signal TSBUFold_s               : std_logic;
  -- O fitter (FB5 congestionado, >= 50 entradas) juntava o mux do MA todo no
  -- macrocell do pino. Com KEEP o MA de cada modo fica num macrocell proprio e o
  -- pino so' escolhe entre os dois (+1 passagem na matriz, ~5 ns; folga 36 ns).
  attribute KEEP : string;
  attribute KEEP of MAint_s : signal is "TRUE";
  attribute KEEP of pa0_r  : signal is "TRUE";
  attribute KEEP of pa1_r  : signal is "TRUE";
  attribute KEEP of aced_r : signal is "TRUE";
  attribute KEEP of MA_s    : signal is "TRUE";
  attribute KEEP of hold_s  : signal is "TRUE";
  -- (FB9 congestionado na v3) sinais com muitas entradas num macrocell proprio:
  attribute KEEP of nreg_s         : signal is "TRUE";
  attribute KEEP of vreg_s         : signal is "TRUE";
  attribute KEEP of wpend_s        : signal is "TRUE";
  attribute KEEP of vslot_s        : signal is "TRUE";
  attribute KEEP of vramint_s      : signal is "TRUE";  -- copia so' para o intercalado
  signal sv_s                     : std_logic;  -- modo sombra e endereco da RAM de video
  signal sombra_rd_s              : std_logic;  -- leitura da RAM de video no modo sombra
  signal sombra_wr_s              : std_logic;  -- '1' = no modo sombra ainda nao e' escrita (WR em cima)

  alias highresmode_s             : std_logic is screenmode_s(2);
  alias highcolor_s               : std_logic is screenmode_s(1);
  alias altscreen_s               : std_logic is screenmode_s(0);

  constant OPTIMIZE_MA            : boolean := true;

  -- AY_EXTERNO = true: o AY esta' numa placa de fora, do lado do Z80 (p.ex. TurboSound
  -- com 2 AY). O SCLD nunca responde ao FFFD/BFFD (sem BDIR/BC1 para o AY da placa) em
  -- nenhuma maquina, com ou sem o F3 bit 0; no Pentagon intercalado essas portas nao
  -- esperam. As portas do AY do Timex (F5/F6) ficam como estavam.
  -- Para voltar ao AY da placa: false.
  -- ---------------------------------------------------------------------------
  -- V3 da placa TC2048 (PCP4 com as fichas e pontes novas): 128K so' com a placa,
  -- sem DivTIESUS. Precisa de:
  --   * seis 4464 (U6..U11) e o U15 montado
  --   * ponte SJ1 em 2-3 (BNK -> U13 pino 14: bit 0 da coluna de todas as RAM)
  --   * ponte SJ2 em 2-3 (pino 38 do SCLD -> pino 27 da EPROM 27256: A14)
  --   * EPROM de 32K: primeiro a ROM 0 do 128K (editor), depois a ROM 1 (BASIC 48)
  -- Onde fica cada banco (bit 0 da coluna = BNK, bit 7 da coluna = A7RB):
  --   bancos 5 e 7     -> RAM de video U6/U7   (como no zx128-06)
  --   bancos 0,1,2,3   -> U8/U9   (CAS1), coluna (bit7,bit0) = numero do banco
  --   bancos 4 e 6     -> U10/U11 (CAS2), coluna (bit7,bit0) = (banco(1),0)
  -- M128_INTERNO = false: fica como o zx128-06 (128K so' com o F4 = F0 do DivTIESUS).
  constant M128_INTERNO           : boolean := true;
  -- Valor do porto F3 ao ligar (ver scld_regs). 1Dh = AY nos portos do 128K,
  -- tempos do 128K, contencao nos bancos 1/3 e contencao como num Spectrum.
  constant F3_AO_LIGAR            : std_logic_vector(7 downto 0) := x"1D";
  signal rom128_s                 : std_logic;                      -- 7FFD bit 4
  signal eb_s                     : std_logic_vector(2 downto 0);   -- banco do acesso 'a RAM alta
  signal c7_s                     : std_logic;                      -- bit 7 da coluna
  signal muxsel_s                 : std_logic;                      -- o MUX que sai no pino
  constant AY_EXTERNO             : boolean := false;  -- AY da placa por omissao; o .go128 -ayext poe o F3 bit 0 a 0 (AY de fora)
  signal ay128_ef_s               : std_logic;
  signal ayt_s                    : std_logic;
  -- v10: mais KEEP para o fitter (FB congestionado com >= 50 entradas)
  attribute KEEP of rasint_s       : signal is "TRUE";
  attribute KEEP of casint_s       : signal is "TRUE";
  attribute KEEP of muxint_s       : signal is "TRUE";
  attribute KEEP of rf_s           : signal is "TRUE";
  attribute KEEP of cv0_s          : signal is "TRUE";
  attribute KEEP of ayext_s        : signal is "TRUE";
  attribute KEEP of ayw_s          : signal is "TRUE";
  attribute KEEP of ay128_ef_s     : signal is "TRUE";

  -- Declaracao do componente: assim a ordem de compilacao dos ficheiros
  -- no ISE nao interessa (com "entity work.scld_128" o scld_128.vhd tinha
  -- de ser compilado antes deste ficheiro).
  component scld_128 is
    generic (
      INTERNO       : boolean := false
    );
    port (
      clk_i         : in std_logic;
      hcounter_i    : in std_logic_vector(1 downto 0);
      D_i           : in std_logic_vector(7 downto 0);
      A_i           : in std_logic_vector(15 downto 0);
      IORQ_i        : in std_logic;
      MREQ_i        : in std_logic;
      WR_i          : in std_logic;
      TS_i          : in std_logic;
      banksel_i     : in std_logic_vector(7 downto 0);
      modo128_o     : out std_logic;
      bank_o        : out std_logic_vector(2 downto 0);
      screen_o      : out std_logic;
      rom_o         : out std_logic;
      ext_o         : out std_logic
    );
  end component;

begin

  BE_i <= '1';

  mreq_active_s <= '1' when MREQ_i='0' and contention_s='0' else '0';

  -- Cadeia de delay combinacional MREQ (~10ns por nível)
  MREQ_d1_s <= MREQ_i OR (MREQ_i AND VRAM_address_s);
  MREQ_d2_s <= MREQ_d1_s OR (MREQ_d1_s AND VRAM_address_s);
  MREQ_d3_s <= MREQ_d2_s OR (MREQ_d2_s AND VRAM_address_s);

  -- -----------------------
  -- MISSING: flash support
  -- -----------------------

  -- 128K: banco 5 (101) ou 7 (111) em C000h vai para a RAM de video.
  -- Pentagon 256 (F3 bit 7, sem olhar ao P5060, como a DivTIESUS): com o 7FFD bit 6
  -- os bancos 13 e 15 sao da SRAM da DivTIESUS, nao da RAM de video.
  vram128_s <= '1' when modo128_s='1' and A_i(15 downto 14)="11"
                        and bank128_s(2)='1' and bank128_s(0)='1'
                        and not (pentaf3_s='1' and cont13_s='1' and ext128_s='1') else '0';
  -- (v7) o Pentagon 256 so' com o F3 bit 3 (.go256). No Pentagon o bit 3 nao fazia nada
  -- (a contencao dos bancos 1/3 esta' desligada). Sem ele (.go128 -penta, menu do NAV)
  -- e' um Pentagon 128: o 7FFD bit 6 e' ignorado, como num Pentagon 128 verdadeiro
  -- (ha' programas que escrevem o 7FFD com o bit 6 a 1, p.ex. 50h).

  process(A_i(15 downto 14), vram128_s)
  begin
    VRAM_address_s <= '0';
    EXTRAM_address_s <= '0';

    case A_i(15 downto 14) is
      when "00" => -- ROM  access  0x0000 -> 0x3FFF
      when "01" => -- VRAM access  0x4000 => 0x7FFF
        VRAM_address_s <= '1';
      when "10" => -- External RAM 0x8000 -> 0xBFFF
        EXTRAM_address_s <= '1';
      when "11" => -- External RAM 0xC000 -> 0xFFFF, ou banco 5/7 no modo 128K
        if vram128_s='1' then
          VRAM_address_s <= '1';
        else
          EXTRAM_address_s <= '1';
        end if;
      when others =>
    end case;
  end process;

  -- Contencao: RAM de video (4000h-7FFFh e bancos 5/7) e, com o bit 3 do F3,
  -- tambem os bancos 1 e 3 em C000h (num 128K/+2 todos os bancos impares tem contencao).
  -- Modo sombra: a RAM de video so' tem contencao nas escritas. No T1 o CPU ainda
  -- nao mostrou se e' leitura ou escrita (o MREQ e o RD/WR descem no fim do T1), por
  -- isso a contencao so' entra com o MREQ em baixo e o RD em cima (escrita), e o
  -- relogio fica parado em T2, antes de o WR descer. O refresh (RFSH em baixo) nao conta.
  contended_s <= '1' when (VRAM_address_s='1' and sombra_s='0')
                       or (sv_s='1' and MREQ_i='0' and RD_i='1' and RFSH_i='1' and inter_r='0')
                       or (modo128_s='1' and cont13_s='1' and penta_s='0' and A_i(15 downto 14)="11" and bank128_s(0)='1')
                 else '0';

  sv_s        <= sombra_s and VRAM_address_s;
  sombra_rd_s <= '1' when sv_s='1' and MREQ_i='0' and RD_i='0' else '0';
  -- No modo sombra o SCLD so' mexe na 4464 quando o WR desce: RAS e MUX ficam a
  -- espera do WR em vez do MREQ (o mesmo atraso do Z80, por isso os tempos RAS->MUX->CAS
  -- ficam como numa leitura normal).
  sombra_wr_s <= sv_s and WR_i;

  -- BNK: so' conta nos acessos do CPU a' RAM de video (o 157 pe-lo na coluna
  -- do MA0, o 244 leva-o 'as 4464). 0 = banco 5, 1 = banco 7.
  -- V3: tambem escolhe o banco dentro das 4464 da RAM alta (bit 0 do banco).
  -- Banco do acesso: 8000h-BFFFh e' sempre o 2; em C000h-FFFFh e' o do 7FFD
  -- (fora do modo 128K conta como o 4, que fica no par do CAS2 como no original).
  eb_s  <= "010" when A_i(14)='0' else
           bank128_s when modo128_s='1' else
           "100";
  BNK_o <= (vram128_s and bank128_s(1)) or (EXTRAM_address_s and eb_s(0));
  -- Bit 7 da coluna (sai pelo A7RB, ver em baixo): na RAM de video e' sempre 1,
  -- como na leitura do video; na RAM alta e' o bit 1 do banco.
  c7_s  <= '1' when VRAM_address_s='1' else eb_s(1);

  bank_index_s <= A_i(15 downto 13);

  current_banksel_s <= banksel_s( to_integer(unsigned(bank_index_s)) );

  -- CONTENTION module.
  contention_inst: entity work.scld_contention
  port map (
    clk_i         => SCLD_CLK,
    arst_i        => '0',--arst_s,
    hcounter_i    => hcounter_s,
    IORQ_i        => IORQ_i,

    MREQ_i        => MREQ_i,
    RD_i          => RD_i,
    WR_i          => WR_i,
    A_i           => A_i(15 downto 0),
    vram_i        => contended_s,
    spec_i        => spec_s,
    vdisplay_i    => vdisplay_s,
    ioport_i      => ioport_s,
    inter_i       => inter_r,
    contention_o  => contention_s,
    nrequest_rd_o => nrequest_rd_s
  );

  -- Timing
  timing_inst: entity work.scld_timing
  generic map (
    ENABLE_FLASH => true,
    FLASH_BIT => 4
  )
  port map (
    scldclk_i       => SCLD_CLK,
    p5060_i         => P5060_i,
    contention_i    => contention_t_s, -- For CPU clock generation (+ hold do intercalado)
    modo128_i       => t128_s,
    penta_i         => penta_s,

    vdisplay_o      => vdisplay_s,
    hdisplay_o      => hdisplay_s,
    hblank_o        => hblank_s,
    hcounter_o      => hcounter_s,
    vcounter_o      => vcounter_s,
    csync_o         => csync_s,
    prevsync_o      => prevsync_s,
    flash_o         => flash_s,

    cpuclk_o        => CPUCLK_s,
    cpuclkb_o       => CPUCLKB_s,
    ayclk_o         => ayclk_s
  );

  -- Regs
  regs_inst: entity work.scld_regs
  generic map (
    F3_INI        => F3_AO_LIGAR
  )
  port map (

    clk_i         => SCLD_CLK,
    cpuclk_i      => CPUCLK_s,
    hcounter_i    => std_logic_vector(hcounter_s(1 downto 0)),
    D_i           => D_i,
    A_i           => A_i(15 downto 0),
    IORQ_i        => IORQ_i,
    WR_i          => WR_i,
    TS_i          => TS_s,
    screenmode_o  => screenmode_s,
    hirescolor_o  => hirescolor_s,
    disableint_o  => disableint_s,
    bank_o        => bank_s,
    border_o      => border_s,
    ear_o         => ear_s,
	 MREQ_i       => MREQ_i,
    banksel_o     => banksel_s,
    ay128_en_o    => ay128_en_s,
    blackfix_en_o => blackfix_en_s,
    tempo128_o    => tempo128_s,
    cont13_o      => cont13_s,
    spec_o        => specf3_s,
    floatbus_o    => floatbus_s,
    sombra_o      => sombra_s,
    penta_o       => pentaf3_s
  );

  spec_s   <= modo128_s and specf3_s;
  -- Bit 5 do F3 (.go128 -float): a porta FF deixa de ser o registo do Timex e da' o
  -- barramento flutuante, como num Spectrum.
  fbus_s   <= floatbus_s;
  -- float6: a contencao das portas fica como no SCLD sem -float (as portas impares,
  -- e as do AY FFFD/BFFD, continuam com contencao). Com -float so' muda a leitura da FF.
  -- O SCLD so' ve os dados do CPU atraves do buffer, que fecha durante a leitura de video:
  -- as portas que ele le tem de esperar (pares, A1=0 -> 7FFD/FFFD/BFFD/F5, F3, FF).
  ioport_s <= '1' when A_i(0)='0' or A_i(1)='0' or A_i(7 downto 0)=x"F3" or A_i(7 downto 0)=x"FF" else '0';

  -- Pentagon (F3 bit 7, so' no modo 128K e a 50 Hz): ganha aos tempos do 128K
  penta_s <= modo128_s and pentaf3_s and P5060_i;
  t128_s  <= modo128_s and tempo128_s and not penta_s;

  -- Modo 128K: porto 7FFD e bancos 5/7 na RAM de video
  m128_inst: scld_128
  generic map (
    INTERNO       => M128_INTERNO
  )
  port map (
    clk_i         => SCLD_CLK,
    hcounter_i    => std_logic_vector(hcounter_s(1 downto 0)),
    D_i           => D_i,
    A_i           => A_i(15 downto 0),
    IORQ_i        => IORQ_i,
    MREQ_i        => MREQ_i,
    WR_i          => WR_i,
    TS_i          => TS_s,
    banksel_i     => banksel_s,
    modo128_o     => modo128_s,
    bank_o        => bank128_s,
    screen_o      => screen128_s,
    rom_o         => rom128_s,
    ext_o         => ext128_s
  );





  process(SCLD_CLK)
  begin
    if rising_edge(SCLD_CLK) then
      if hcounter_s(4)='0' or hcounter_s(9)='1' or vdisplay_s='0' then
        RAS_r <= '1';
      else
        case hcounter_s(2 downto 0) is
            when "001" | "010" | "011" | "100" | "101" | "110" => RAS_r <='0';
          when others => RAS_r <= '1';
        end case;
      end if;
    end if;
  end process;

  process(SCLD_CLK)
  begin
    if rising_edge(SCLD_CLK) then
      if hcounter_s(4)='0' or hcounter_s(9)='1' or vdisplay_s='0' then
        CAS_r <= '1';
      else
        case hcounter_s(2 downto 0) is
          when  "010" | "011" | "101" | "110" => CAS_r <='0';
          when others => CAS_r <= '1';
        end case;
      end if;
    end if;
  end process;

process(hcounter_s, VRAM_address_s, MREQ_i, RD_i, WR_i, MUXDLY_r, spec_s, vdisplay_s, sombra_rd_s)
begin
  -- ✅ CPU quer VRAM + MUX estável?
  if VRAM_address_s='1' and MREQ_i='0' and (RD_i='0' or WR_i='0') and MUXDLY_r='0'
     and sombra_rd_s='0' then
    TSold_s <= '0';  -- Buffers ativos APÓS MUX estável ✅
  -- ✅ Timing normal de vídeo (na borda de cima e de baixo nao ha leitura de video: buffers abertos)
  elsif hcounter_s(9)='1' or vdisplay_s='0' then
    TSold_s <= '0';  -- Buffers ativos
  else
    if hcounter_s(4)='1' then
      TSold_s<='1';  -- Buffers tri-state  
    else
      case hcounter_s(3 downto 1) is
        when "111" => TSold_s<='1';
        when others => TSold_s<='0';  -- Buffers ativos para ULA
      end case;
    end if;
  end if;
end process;

-- TSBUF_s controla APENAS o buffer externo (74LS245), pelo pino TS_o.
-- E' identico ao TS_s excepto na janela de fetch de video (hcounter 3..1
-- = "111"), onde o override do acesso do CPU nao deve abrir o buffer por
-- cima do caminho de video -- e' isso que provoca os pontos no ecra.
-- O TS_s fica intacto porque tambem escolhe a origem do RAS/CAS/MWE e
-- qualifica o D_oe_o e o scld_regs: altera-lo afecta a DRAM mesmo em
-- placas montadas sem 245.
process(hcounter_s, VRAM_address_s, MREQ_i, RD_i, WR_i, MUXDLY_r, spec_s, vdisplay_s, sombra_rd_s)
begin
  -- Modo sombra: numa leitura da RAM de video quem responde e' a SRAM do DivTIESUS;
  -- o buffer fica fechado para a 4464 nao chegar ao barramento do CPU.
  if sombra_rd_s='1' then
    TSBUFold_s <= '1';
  elsif VRAM_address_s='1' and MREQ_i='0' and (RD_i='0' or WR_i='0')
     and MUXDLY_r='0' and hcounter_s(3 downto 1)/="111" then
    TSBUFold_s <= '0';
  elsif hcounter_s(9)='1' or vdisplay_s='0' then
    TSBUFold_s <= '0';
  else
    if hcounter_s(4)='1' then
      TSBUFold_s <= '1';
    else
      case hcounter_s(3 downto 1) is
        when "111" => TSBUFold_s <= '1';
        when others => TSBUFold_s <= '0';
      end case;
    end if;
  end if;
end process;

  -- Bitmap data latching for 'odd' columns
  dlatch_s <= '1' when hcounter_s(4 downto 0) = "11011" else '0';
  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if dlatch_s='1' and inter_r='0' then
        bitmap_data_r <= D_i;
      end if;
      -- intercalado: bitmap n+1 no T 4 (fim do ciclo 18)
      if inter_r='1' and vid_r='1' and typ_r="00" and fase_s="10" then   -- v5: no T em que foi lido
        bitmap_data_r <= D_i;
      end if;
    end if;
  end process;

  -- Barramento flutuante para o modo -float (F3 bit 5), versao leve.
  -- O 245 (TS) separa o CPU durante as leituras do video, por isso o CPU so'
  -- pode ler o SCLD na metade seguinte (hcounter(4)='0'). Nessa metade o SCLD
  -- devolve o ultimo atributo lido (attr_q_r, que ja' existe para o video):
  -- nao gasta registos novos, nao tem mux e o byte nao muda durante a
  -- leitura (so' muda em hcounter=1E, com o buffer fechado).
  -- fb_ok_r: o grupo que acabou de ser lido era do paper.
  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if alatch_s='1' then
        fb_ok_r <= vdisplay_s and not hcounter_s(9);
      end if;
    end if;
  end process;
  fb_byte_s <= attr_q_r when fb_ok_r='1' and hcounter_s(4)='0' else x"FF";

  -- Attribute data latching for 'odd' columns
  alatch_s <= '1' when hcounter_s(4 downto 0) = "11110" else '0';
  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if inter_r='0' then
        if alatch_s='1' then attr_q_r <= D_i; end if;
      else
        -- v12: atributo n+1 no fim da fase 2 do T em que foi lido (T6 ou T7)
        if vid_r='1' and typ_r="11" and fase_s="10" then attr_q_r <= D_i; end if;
        -- atributo n lido cedo (T4): guardado ate' ao ciclo 22
        if vid_r='1' and typ_r="10" and fase_s="10" and hcounter_s(4 downto 2)="100" then attr_n_r <= D_i; end if;
      end if;
      -- intercalado: atributo n+1 no T 6 (fim do ciclo 26)
      if false then
        attr_q_r  <= D_i;
      end if;
    end if;
  end process;

  aload_s <= '1' when hcounter_s(3)='0' and hcounter_s(2 downto 0) = "110"  else '0';
  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if aload_s='1' then
        if hcounter_s(4)='1' and inter_r='1' and aced_r='1' then
          attr_r <= attr_n_r;               -- v12: atributo n lido no T4
        elsif hcounter_s(4)='1' then
          attr_r <= D_i;                    -- v4: no intercalado o atributo n chega no T5, como no antigo
        else
          attr_r <= attr_q_r;
        end if;
      end if;
    end if;
  end process;


  -- Pixel data output
  dload_s <= '1' when (hcounter_s(3)='0' or highresmode_s='1') and hcounter_s(2 downto 0) = "011"  else '0';


  process(D_i, bitmap_data_r, hcounter_s, highresmode_s, attr_r, inter_r, v_bmp0_r)
  begin
    if highresmode_s='1' then
      case hcounter_s(4 downto 3) is
        when "10" =>
          shreg_data_in_s <= D_i;
        when "11" =>
          shreg_data_in_s <= attr_r;
        when "00" =>
          shreg_data_in_s <= bitmap_data_r;
        when others =>
          shreg_data_in_s <= attr_r;
      end case;
    else
      if hcounter_s(4)='1' and inter_r='1' then
        shreg_data_in_s <= v_bmp0_r;
      elsif hcounter_s(4)='1' then
        shreg_data_in_s <= D_i;
      else
        shreg_data_in_s <= bitmap_data_r;
      end if;
    end if;
  end process;
  


  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if dload_s='1' then

        shreg_r(7 downto 0) <= shreg_data_in_s;

      elsif (hcounter_s(0)='0' or highresmode_s='1') then
        shreg_r(7 downto 0) <= shreg_r(6 downto 0) & '0';
      end if;

      if highresmode_s='1' then
        shreg_r(11 downto 8) <= shreg_r(10 downto 7);
      elsif hcounter_s(0)='0' then
        shreg_r(11 downto 10) <= shreg_r(10) & shreg_r(7);
        shreg_r(9 downto 8) <= (others => 'X');--shreg_r(8 downto 7);
      end if;

    end if;
  end process;

  process(SCLD_CLK)
    variable attr: std_logic_vector(7 downto 0);
    variable pixel: std_logic;
  begin
    if falling_edge(SCLD_CLK) then

      if highresmode_s='1' then
        attr(2 downto 0) := hirescolor_s;
        attr(5 downto 3) := not hirescolor_s;
        attr(6) := '0'; -- Bright
        attr(7) := '0'; -- Flash
        pixel := shreg_r(11);
      else
        attr := attr_r(7 downto 0);
        pixel := shreg_r(11);
      end if;

      if hcounter_s(0)='0' or highresmode_s='1' then
        if hdisplay_s='1' and vdisplay_s='1' then
          if (pixel xor (attr(7) and flash_s))='1'  then
            B_r <= attr(0);
            R_r <= attr(1);
            G_r <= attr(2);
          else
            B_r <= attr(3);
            R_r <= attr(4);
            G_r <= attr(5);
          end if;
          BRIGHT_r <= attr(6);
        else
          -- Check blanking
          --if hblank_s='1' then
          --  B_r <= '0';
          --  R_r <= '0';
          --  G_r <= '0';
          --else
            if highresmode_s='1' then
              B_r <= not hirescolor_s(0);
              R_r <= not hirescolor_s(1);
              G_r <= not hirescolor_s(2);
            else
              B_r <= border_s(0);
              R_r <= border_s(1);
              G_r <= border_s(2);
            end if;
          --end if;
          BRIGHT_r <= '0';
        end if;
      end if;
      -- Blank if vsync
      if prevsync_s='1' or hblank_s='1' then
        B_r <= '0';
        R_r <= '0';
        G_r <= '0';
        BRIGHT_r <='0';
      end if;
    end if;
  end process;


  --ras_address_s             <= std_logic_vector(vcounter_s(5 downto 3) & hcounter_s(8 downto 5) &
  --                                      (hcounter_s(3) or hcounter_s(2) or hcounter_s(1))); -- THIS IS SO UNCLEAR. There's no apparent reason
  --                                                                                          -- for not using only hcounter(3)

  ras_address_s             <= std_logic_vector(vcounter_s(5 downto 3) & hcounter_s(8 downto 5) & hcounter_s(3));

  cas_bitmap_address_s      <= std_logic_vector(altscreen_s & vcounter_s(7 downto 6) & vcounter_s(2 downto 0)); -- CAS bitmap MSB is dependent of AltScreen mode

  process(vcounter_s, highcolor_s, altscreen_s)
  begin
    if highcolor_s='0' then
      cas_attribute_address_s   <= std_logic_vector(altscreen_s & "110" & vcounter_s(7 downto 6)); -- CAS bitmap MSB is dependent of AltScreen mode
    else
      cas_attribute_address_s   <= std_logic_vector('1' & vcounter_s(7 downto 6) & vcounter_s(2 downto 0));
    end if;
  end process;

  process(hcounter_s, cas_bitmap_address_s, cas_attribute_address_s, ras_address_s, screen128_s)
  begin
    if OPTIMIZE_MA then
      MA_s <= (others => 'X');
    else
      MA_s <= ras_address_s;
    end if;

    if (hcounter_s(4)='1' and hcounter_s(9)='0') OR OPTIMIZE_MA then
      case hcounter_s(3 downto 1) is
        when "000" | "100" =>  -- RAS
          MA_s <= ras_address_s;
        when "001" | "101"=>
          MA_s(6 downto 1) <= cas_bitmap_address_s;
          MA_s(0) <= screen128_s;  -- coluna: banco 5 ou 7 (como o BNK do CPU)
          MA_s(7) <= '1';          -- coluna: o CPU poe o A14, que e' 1
        when "010" | "011" | "110" | "111"=>
          MA_s(6 downto 1) <= cas_attribute_address_s;
          MA_s(0) <= screen128_s;
          MA_s(7) <= '1';
        when others =>

      end case;
    end if;
  end process;


process(SCLD_CLK, MREQ_i)
begin
  if MREQ_i='1' then
    MUX_r <= '1';
  elsif rising_edge(SCLD_CLK) then
    if mreq_active_s='1' and sombra_wr_s='0' then
      MUX_r <= '0';
    end if;
  end if;
end process;


  process(SCLD_CLK, MREQ_i)
  begin
    if MREQ_i='1' then
      MREQ_dly_r   <= '1';
    elsif rising_edge(SCLD_CLK) then
      if mreq_active_s='1' then
        MREQ_dly_r <= '0';
      end if;
    end if;
  end process;

  -- Atraso de 1 ciclo de SCLD_CLK no MREQ, para o CAS1/CAS2 da RAM alta
  -- nao libertar cedo demais no fim do ciclo (vem da versao 28 MHz).
  process(SCLD_CLK)
  begin
    if rising_edge(SCLD_CLK) then
      MREQ_dly28_r <= MREQ_i;
    end if;
  end process;

  process(SCLD_CLK, RD_i, WR_i, MREQ_dly28_r)
  begin
    if (RD_i AND WR_i)='1' or MREQ_dly28_r='1' then
      CAS1_r  <= '1';
      CAS2_r  <= '1';
    elsif falling_edge(SCLD_CLK) then
      IF BE_i='0' THEN
        CAS1_r <= '1';
        CAS2_r <= '1';
      ELSE
      if EXTRAM_address_s='1' then
     -- original: CAS1_r <= MUX_r or A_i(14);
     -- 128K: o banco 2 em 8000-BFFF tambem vem da SRAM do DivTIESUS (F4 = F0).
        CAS1_r <= MUX_r or eb_s(2) or current_banksel_s;       -- V3: bancos 0..3
        
        
     -- original: CAS2_r <= MUX_r or not A_i(14);
     -- 128K: com o bit do bloco a 1 no F4 (current_banksel_s), a RAM interna nao
     -- responde em C000-FFFF; o bloco e servido pela SRAM do DivTIESUS.
      CAS2_r <= MUX_r or not eb_s(2) or current_banksel_s;   -- V3: bancos 4 e 6
        
        
      end if;
      END IF;
    end if;
  end process;


  process(SCLD_CLK, MREQ_i)
  begin
    if MREQ_i='1' then
      MUXDLY_r <= '1';
    elsif falling_edge(SCLD_CLK) then
      MUXDLY_r <= MUX_r;
    end if;
  end process;

  -- OE control for Data

  process(IORQ_i, RD_i, TS_s, A_i, fbus_s)
  begin
    D_oe_o <= '0';
    if IORQ_i='0' and RD_i='0' and TS_s='0' then
      case A_i(7 downto 0) is
		--------------------
when x"FE" | x"F4"  =>
  D_oe_o <= '1';
-- Com o bit 5 do F3 a leitura da porta FF da' o barramento flutuante
-- (fb_byte_s) em vez do registo do Timex.
when x"FF" =>
  D_oe_o <= '1';
  ------------------------------
        when others =>
      end case;
    end if;
  end process;

  internal_io_port_s <= '1' when A_i(7 downto 0)=x"FF"
                              or A_i(7 downto 0)=x"F4"
                              or A_i(7 downto 0)=x"FE"
                            else '0';

  process(MREQ_i, VRAM_address_s, RD_i, IORQ_i, nrequest_rd_s, A_i, sombra_s)
  begin
    if MREQ_i='0' and IORQ_i='1' then
      -- If bank is not mapped to HOME, do not enable RDN
      -- Modo sombra: a leitura vem da SRAM, o RDN fica em cima.
      RDN_s <= (not VRAM_address_s) OR RD_i OR sombra_s;
    else
      RDN_s <= nrequest_rd_s OR not internal_io_port_s;
    end if;
  end process;

  process(VRAM_address_s, MREQ_i, RD_i, WR_i, MUXDLY_r)
  begin
    if VRAM_address_s='0' OR MREQ_i='1' then
      CASCPU_s <='1';
    else
      if (RD_i and WR_i)='1' then
        CASCPU_s <= '1';
      else
        CASCPU_s <= MUXDLY_r;
      end if;
    end if;
  end process;

  -- INT: 48K 32 T (ciclos 64-191). 128K 36 T (ciclos 72-215): 2 T mais tarde,
  -- para a primeira contencao ficar a 14361 T do INT, como no 128K.
  -- Pentagon (penta_s): o pixel de cima a' esquerda fica a 17988 T do INT (libspectrum:
  -- top_left_pixel 17988, interrupt_length 36). Com o INT no sitio do 48K seriam
  -- 80 x 224 = 17920 T: o INT vem 68 T mais cedo, na linha 239 a partir do T 172
  -- (ciclo 688), e dura 36 T (ate' ao ciclo 832). Fora do Pentagon nada muda.
  process(csync_s, hcounter_s, vcounter_s, disableint_s, t128_s, penta_s)
  begin
    INT_oe_o  <= '0';
    if penta_s='1' then
      if disableint_s='0' and vcounter_s=239 and hcounter_s>=688 and hcounter_s<832 then
        INT_oe_o <= '1';
      end if;
    elsif csync_s='0' and disableint_s='0' then
      if vcounter_s(1 downto 0)="00" then
        if t128_s='1' then
          if hcounter_s>=72 and hcounter_s<216 then
            INT_oe_o <= '1';
          end if;
        elsif hcounter_s(9 downto 6)="0001" or hcounter_s(9 downto 6)="0010" then
          INT_oe_o <= '1';
        end if;
      end if;
    end if;
  end process;

  process(MREQ_i)
  begin
    if rising_edge(MREQ_i) then
      if RFSH_r='0' then
        if A6_r='1' and A_i(6)='0' then
          A7RB_r <= not A7RB_r;
        end if;
      end if;
    end if;
  end process;

  process(MREQ_i)
  begin
    if rising_edge(MREQ_i) then
      if RFSH_r='0' then
        A6_r <= A_i(6);
      end if;
    end if;
  end process;

  process(MREQ_i, RFSH_i)
  begin
    if RFSH_i='1' then
      RFSH_r <= '1';
    elsif falling_edge(MREQ_i) then
      RFSH_r <= '0';
    end if;
  end process;

  ay128_ef_s <= '0' when AY_EXTERNO else ay128_en_s;
  -- v12c: o AY do Timex (F5/F6) so' nos modos Timex. Nos modos Sinclair (F3 bit 5: ZX 48K /
  -- ZX 128K, ou bit 7: Pentagon) o SCLD nao responde ao F5/F6, como num Spectrum.
  ayt_s <= not (floatbus_s or pentaf3_s);
  process(IORQ_i, A_i, RD_i, WR_i, ay128_ef_s, ayt_s)
  begin
    if IORQ_i='1' then
      bdir_s <= '0';
      bc1_s  <= '0';
    else
      case A_i(7 downto 0) is
        -- ---- portos TC2068 ----
        when x"F5" =>                     -- selecciona registo
          bdir_s <= NOT (RD_i AND WR_i) and ayt_s;
          bc1_s  <= NOT (RD_i AND WR_i) and ayt_s;
        when x"F6" =>                     -- dados
          bdir_s <= NOT WR_i and ayt_s;
          bc1_s  <= NOT RD_i and ayt_s;

        -- ---- portos Spectrum 128 ----
        -- 0FFFDh (A15=1, A14=1) : selecciona registo no OUT, le no IN
        -- 0BFFDh (A15=1, A14=0) : escreve dados
        when x"FD" =>
          if ay128_ef_s='1' and A_i(15)='1' then
            if A_i(14)='1' then
              bdir_s <= NOT WR_i;                 -- OUT: 1 1 latch
              bc1_s  <= NOT (RD_i AND WR_i);      -- IN : 0 1 leitura
            else
              bdir_s <= NOT WR_i;                 -- OUT: 1 0 escrita
              bc1_s  <= '0';
            end if;
          else
            bdir_s <= '0';
            bc1_s  <= '0';
          end if;

        when others =>
          bdir_s <= '0';
          bc1_s  <= '0';
      end case;
    end if;
  end process;

-- O refresh do Z80 so' gera RAS fora da janela do video (hcounter(9)='1'). A
-- autorizacao so' muda entre ciclos de refresh (com o RFSH alto): um refresh que
-- comeca de um lado da fronteira 511/512 ou 895/0 acaba como comecou, sem RAS
-- cortado a meio nem RAS que comeca a meio do ciclo.
process(SCLD_CLK)
begin
  if falling_edge(SCLD_CLK) then
    if RFSH_i='1' then
      -- intercalado: o video comeca logo no ciclo 0 (no SCLD antigo so' no 16). Um
      -- refresh que comece nos ultimos 16 ciclos da linha ainda tinha o RAS em baixo
      -- quando o primeiro T do video descia o RAS: lia-se a linha do refresh. No
      -- intercalado o refresh so' comeca ate' ao ciclo 879.
      if inter_r='1' and hcounter_s>=880 then
        refresh_en_r <= '0';
      else
        refresh_en_r <= hcounter_s(9);
      end if;
    end if;
  end if;
end process;
refresh_ras_s <= RFSH_i OR NOT refresh_en_r;

process(SCLD_CLK)
begin
  if falling_edge(SCLD_CLK) then
    refresh_ras_dly <= refresh_ras_s;
  end if;
end process;

-- Usar versão com atraso
RAS_o <= (rasint_s AND refresh_ras_dly) when inter_r='1' else
         RAS_r when TS_s='1' else
         (MREQ_d1_s or not VRAM_address_s or sombra_wr_s) AND refresh_ras_dly;


  CAS_o     <= casint_s when inter_r='1' else CAS_r when TS_s='1' else CASCPU_s;

  CPUCLK_o  <= CPUCLK_s;
  CPUCLKB_o <= CPUCLKB_s;
  MUX_o     <= muxint_s when inter_r='1' else MUX_r;

-- 1. MWE_o - Remove current_banksel_s
MWE_o <= (not wslot_r) or NOT BE_i when inter_r='1' else
         (not VRAM_address_s) or TS_s or WR_i or MREQ_i or NOT BE_i;

  MA_o      <= MAint_s when inter_r='1' else MA_s;
  RDN_o     <= RDN_s OR NOT BE_i;
  TS_o      <= TSBUF_s;   -- so o buffer externo; o TS_s interno fica intacto

  -- V3: na placa do TC2048 as duas entradas do 157 para o MA7 vem do A7RB, por
  -- isso e' o SCLD que troca o A7 (linha) pelo bit 7 da coluna quando o MUX muda.
  muxsel_s  <= muxint_s when inter_r='1' else MUX_r;
  A7RB_o    <= A7RB_r when RFSH_i='0' else
               A_i(7) when muxsel_s='1' else
               c7_s;

  CSYNC_o   <= csync_s;

  -- CAS only active if a read or write is active

  CAS2_o    <= CAS2_r;
  CAS1_o    <= CAS1_r;

  MA_oe_o   <= vslot_s when inter_r='1' else vdisplay_s AND ( (AND_REDUCE(std_logic_vector(hcounter_s(3 downto 0)))
        xor hcounter_s(4)) AND NOT hcounter_s(9));

  -- RGB output

  R_o       <= R_r;-- AND not VSYNC_s;
  G_o       <= G_r;-- AND not VSYNC_s;
  B_o       <= B_r;-- AND not VSYNC_s;
  -- BRIGHT so' sai se a cor final nao for preta. Usa o R/G/B ja' resolvido,
  -- portanto cobre INK, PAPER, border e alta resolucao sem os distinguir,
  -- e nao acrescenta logica ao caminho critico do video.
  -- porto F3 bit 1: '0' = dois pretos (SCLD original), '1' = preto unico.
  BRIGHT_o  <= BRIGHT_r and (R_r or G_r or B_r or not blackfix_en_s);

  -- AY
  AYCLK_o   <= ayclk_s;

D_o <= fb_byte_s when (IORQ_i='0' AND RD_i='0' AND A_i(7 downto 0)=x"FF" AND fbus_s='1')
  else (bank_s & disableint_s & hirescolor_s & screenmode_s) when (IORQ_i='0' AND RD_i='0' AND A_i(7 downto 0)=x"FF")
  else banksel_s when (IORQ_i='0' AND RD_i='0' AND A_i(7 downto 0)=x"F4")
  else '0' & TPIN_i & '0' & KB_i;


--ROSCS_s   <= (not current_banksel_s OR NOT BE_i) when bank_s='0' else '1';
ROSCS_s <= (not current_banksel_s OR NOT BE_i) when (bank_s='0' AND MREQ_i='0') else '1';



ROMCS_s <= '0' when ( MREQ_i='0' AND BE_i='1' AND
                      A_i(15 downto 13)="000" AND banksel_s(0)='0' ) else
           '0' when ( MREQ_i='0' AND BE_i='1' AND
                      A_i(15 downto 13)="001" AND banksel_s(1)='0' ) else
           '1';


  
EXROM_s <= '0' when ( MREQ_i='0' AND bank_s='1' AND current_banksel_s='1' ) else '1';
			  
  TPOUT_o   <= ear_s;





ROMCS_o <= ROMCS_s;
EXROM_o <= EXROM_s;
-- V3: o pino do ROSCS (sem pista no TC2048) leva o A14 da EPROM de 32K.
ROSCS_o <= rom128_s when M128_INTERNO else ROSCS_s;

  -- Adicionar apenas esta linha no final da arquitetura

  -- Adicionar apenas esta linha no final da arquitetura+++++++++
  
  

  
--EPROM_CE_o <= '0' when IORQ_i='0' 
 --else ROMCS_s and EXROM_s;

  BDIR_o    <= bdir_s;
  BC1_o     <= bc1_s;

  -- Other outputs

  --HSYNC_o   <= hsync_r;
  --VSYNC_o   <= prevsync_s;


  -- =========================================================================
  -- INTERCALADO (Pentagon + sombra, sem hi-res): sem contencao nas escritas.
  -- Grupo de 8 T = 32 ciclos de 71 ns. Em cada T (4 ciclos, fase 0-3):
  --   T par  (hcounter(2)='0') = video: T0 bitmap n, T2 atributo n, T4 bitmap n+1,
  --                                     T6 atributo n+1 (so' na zona do video)
  --   T impar (hcounter(2)='1') = escrita do CPU na 4464 (na borda: qualquer T)
  -- Cada acesso (tempos da 4464-10: tRAS 100, tRP 65-90, tCAC 35, tRAC 100):
  --   RAS  em baixo 0,5 - 3,5    (214 ns)    precarga 3,5 - 4,5 (71 ns)  [v2]
  --   MA   linha no ciclo 0, coluna desde o ciclo 1 (tRAH 36 ns)
  --   CAS  em baixo 1,5 - 3,5    (CAS depois do RAS subir: dados ate' 3,5)
  --   video: o byte e' guardado no fim do ciclo 2 (3,0), com o CAS ainda em baixo
  --   245  fechado 0,5 - 4 no T do video (a 4464 larga o barramento a 3,5 + 25 ns)
  --   CPU: MWE em baixo 0 - 4; o SCLD da' o endereco do CPU no MA (linha A7-A0,
  --        coluna A13-A8, MA7 = A14, MA0 = BNK), sem esperar pelos 157.
  -- Uma escrita na RAM de video faz-se no T de CPU que comeca no flanco descendente
  -- do T3 (o WR ja' esta' em baixo). Os dados e o endereco do Z80 so' mudam 0,5 T
  -- depois (ciclo 2), e o CAS desce a 1,5 (tDH 20 ns: folga ~15 ns). Se esse flanco
  -- cair no inicio de um T de video, o relogio do CPU espera 1 T (no maximo 1 T).
  -- As portas do SCLD: o flanco de amostragem do T3 nao pode cair no inicio de um T
  -- de CPU (o 245 so' abre ai'): nesse caso o relogio espera 1 T.
  -- Fora deste modo nada disto actua (inter_r = 0).
  -- =========================================================================
  inter_s <= penta_s and sombra_s and not highresmode_s;
  fase_s  <= std_logic_vector(hcounter_s(1 downto 0));
  vreg_s  <= vdisplay_s and not hcounter_s(9);
  nreg_s  <= vdisplay_s when (hcounter_s(9)='0' and hcounter_s/=511) or hcounter_s=895 else '0';
  vslot_s <= vid_r;

  -- o modo so' muda no fim de um grupo (ciclo 31): ai' o RAS antigo e o novo estao em cima
  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if hcounter_s(4 downto 0)="11111" then
        inter_r <= inter_s;
      end if;
    end if;
  end process;

  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if fase_s="10" then F_r <= '0'; else F_r <= '1'; end if;   -- alto nas fases 0,1,2
      if fase_s="11" then M_r <= '0'; else M_r <= '1'; end if;   -- alto nas fases 1,2,3
    end if;
  end process;

  process(SCLD_CLK)
  begin
    if rising_edge(SCLD_CLK) then
      if fase_s="11" then Rr_r <= '0'; else Rr_r <= '1'; end if;  -- alto de 0,5 a 3,5
      if fase_s="01" or fase_s="10" then Cr_r <= '1'; else Cr_r <= '0'; end if;  -- 1,5 a 3,5
      if fase_s="10" or fase_s="11" then Cw_r <= '1'; else Cw_r <= '0'; end if;  -- 2,5 a 4,5
      -- v10: coluna no MA (video) e no MUX (escrita) so' a partir de 1,5 (o RAS desce a 1,0)
      if fase_s="00" then Kc_r <= '0'; else Kc_r <= '1'; end if;              -- 1,5 a 4,5
      tsr_r <= vid_r;                                           -- 245/TS interno: 0,5 - 4,5
    end if;
  end process;
  tsint_s <= tsr_r and vid_r;                                   -- TS interno: 0,5 - 4,0

  -- v5: dono de cada T (grupo de 8 T, na zona do video):
  --   T5 = atributo n e T7 = atributo n+1: sempre do video (ciclos 22 e 30, como no antigo)
  --   T1 = bitmap n+1 e T3 = bitmap n: do video, mas se houver uma escrita do CPU nesse
  --        flanco o T passa para o CPU e o bitmap e' lido no T seguinte (T2 / T4, antes do
  --        prazo: o bitmap n+1 so' se usa no grupo seguinte, o bitmap n no ciclo 19)
  --   restantes: do CPU. Uma escrita que caia no T5 ou T7 espera 1 T.
  vramint_s <= VRAM_address_s;
  wpend_s <= '1' when inter_r='1' and MREQ_i='0' and vramint_s='1' and RD_i='1'
                      and RFSH_i='1' and BE_i='1' and wdone_r='0' else '0';
  kn_s <= std_logic_vector(hcounter_s(4 downto 2) + 1);
  -- v12: o CPU nunca espera. As escritas tem pelo menos 3 T entre si; cada leitura do
  -- video tem dois T possiveis: bitmap n+1 T1/T2, bitmap n T3/T4, atributo n T4/T5,
  -- atributo n+1 T6/T7. O atributo e' lido no T4/T6 se esse T estiver livre (1 T antes
  -- do antigo T5/T7): uma escrita que caia no T5/T7 ja' o encontra lido.
  process(nreg_s, kn_s, wpend_s, wslot_r, pb1_r, pb0_r, pa0_r, pa1_r)
    variable w : boolean;
  begin
    wnext_s <= '0'; vnext_s <= '0'; tnext_s <= "00";
    w := wpend_s='1' and wslot_r='0';
    if nreg_s='0' then
      if w then wnext_s <= '1'; end if;
    else
      case kn_s is
        when "001" =>
          if w then wnext_s <= '1'; else vnext_s <= '1'; tnext_s <= "00"; end if;
        when "010" =>
          if w then wnext_s <= '1'; elsif pb1_r='1' then vnext_s <= '1'; tnext_s <= "00"; end if;
        when "011" =>
          if w then wnext_s <= '1'; else vnext_s <= '1'; tnext_s <= "01"; end if;
        when "100" =>
          if w then wnext_s <= '1';
          elsif pb0_r='1' then vnext_s <= '1'; tnext_s <= "01";
          else vnext_s <= '1'; tnext_s <= "10"; end if;
        when "101" =>
          if pa0_r='1' then vnext_s <= '1'; tnext_s <= "10";
          elsif w then wnext_s <= '1'; end if;
        when "110" =>
          if w then wnext_s <= '1'; else vnext_s <= '1'; tnext_s <= "11"; end if;
        when "111" =>
          if pa1_r='1' then vnext_s <= '1'; tnext_s <= "11";
          elsif w then wnext_s <= '1'; end if;
        when others =>
          if w then wnext_s <= '1'; end if;
      end case;
    end if;
  end process;

  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if inter_r='0' then
        wslot_r <= '0'; vid_r <= '0'; pb1_r <= '0'; pb0_r <= '0'; pa0_r <= '0'; pa1_r <= '0'; aced_r <= '0';
      elsif fase_s="11" then
        wslot_r <= wnext_s;
        vid_r   <= vnext_s;
        typ_r   <= tnext_s;
        if kn_s="000" then
          pb1_r <= '1'; pb0_r <= '1';               -- grupo novo
          pa0_r <= '1'; pa1_r <= '1'; aced_r <= '0';
        else
          if vnext_s='1' and tnext_s="00" then pb1_r <= '0'; end if;
          if vnext_s='1' and tnext_s="01" then pb0_r <= '0'; end if;
          if vnext_s='1' and tnext_s="10" then
            pa0_r <= '0';
            if kn_s="100" then aced_r <= '1'; end if;   -- atributo n lido no T4
          end if;
          if vnext_s='1' and tnext_s="11" then pa1_r <= '0'; end if;
        end if;
      end if;
      if MREQ_i='1' or inter_r='0' then
        wdone_r <= '0';
      elsif wslot_r='1' and fase_s="11" then
        wdone_r <= '1';
      end if;
    end if;
  end process;

  -- RAS/CAS: video RAS 0,5-3,5 CAS 1,5-3,5; escrita RAS 0,5-3,5, MUX coluna 1,0-4,0, CAS 2,5-4,0
  -- v10: mais folga na 4464. O RAS desce a 1,0 (era 0,5) em todos os T: a pre-carga entre
  -- dois T seguidos passa de 71 para 107 ns, e numa escrita logo a seguir a um T de video o
  -- endereco do CPU (157/244/resistencias) tem 71 ns em vez de 36 para estabilizar depois de
  -- o SCLD largar o MA. Linha ate' 1,5, coluna desde 1,5. Video: CAS 2,0-3,5, byte a 3,0
  -- (tRAC 100 desde 1,0 = 171 ns, tCAC 35 desde 2,0 = 178 ns; guarda a 214 ns).
  -- Escrita: CAS 2,5-4,0 como antes. RAS ate' 3,5 como antes (tRAS 178 ns).
  rf_s     <= '0' when fase_s="00" else '1';
  rasint_s <= not (Rr_r and rf_s and (vid_r or wslot_r));
  casint_s <= not ((Cr_r and vid_r and not cv0_s) or (Cw_r and wslot_r));
  cv0_s    <= '1' when fase_s="01" else '0';
  muxint_s <= not (wslot_r and Kc_r);

  -- MA do video: linha na fase 0 (bit 0 = qual dos dois caracteres), coluna nas fases 1-3
  process(vid_r, typ_r, Kc_r, vcounter_s, hcounter_s,
          cas_bitmap_address_s, cas_attribute_address_s, screen128_s)
  begin
    MAint_s <= (others => '0');
    if vid_r='1' then
      if Kc_r='0' then                -- v10: linha ate' 1,5 (era ate' 1,0)
        MAint_s <= std_logic_vector(vcounter_s(5 downto 3) & hcounter_s(8 downto 5)) & (typ_r(0) xnor typ_r(1));
      else
        MAint_s(7) <= '1';
        MAint_s(0) <= screen128_s;
        if typ_r(1)='0' then
          MAint_s(6 downto 1) <= cas_bitmap_address_s;
        else
          MAint_s(6 downto 1) <= cas_attribute_address_s;
        end if;
      end if;
    end if;
  end process;

  -- bitmap n: guardado no fim do ciclo 2 do T em que foi lido (T3 ou T4)
  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if inter_r='1' and vid_r='1' and typ_r="01" and fase_s="10" then v_bmp0_r <= D_i; end if;
    end if;
  end process;

  -- relogio do CPU
  process(SCLD_CLK)
  begin
    if falling_edge(SCLD_CLK) then
      if IORQ_i='1' then
        io_cnt_r <= "00";
      elsif fase_s="11" and contention_t_s='0' and io_cnt_r/="11" then
        io_cnt_r <= io_cnt_r + 1;
      end if;
    end if;
  end process;
  -- escrita que caia num T de atributo; porta do SCLD com o T3 no fim de um T de video
  hold_s <= '1' when inter_r='1' and
                     ( (wpend_s='1' and wslot_r='0' and nreg_s='1' and ((kn_s="101" and pa0_r='1') or (kn_s="111" and pa1_r='1'))) or
                       (vid_r='1' and IORQ_i='0' and ioport_s='1' and ayext_s='0' and io_cnt_r="10"
                        and (RD_i='0' or (WR_i='0' and ayw_s='1'))) )
            else '0';
  -- AY de fora (do lado do Z80, F3 bit 0 = 0: o SCLD nao responde ao FFFD/BFFD): as
  -- portas do AY (xxFD) deixam de esperar. Com o AY da placa (bit 0 = 1) esperam como antes.
  ayext_s <= '1' when ay128_ef_s='0' and A_i(7 downto 0)=x"FD" and A_i(15)='1' else '0';  -- v12b: so' FFFD/BFFD (o 7FFD tem A15=0)
  -- v6: as escritas nas portas do SCLD (FE, FF, F3, F4, 7FFD...) nao esperam: o SCLD
  -- guarda-as no 1.o ciclo de um T de CPU, e o WR fica em baixo mais de 2 T (ha' sempre
  -- um). So' o AY da placa (F5/F6, e FFFD/BFFD com o AY da placa) apanha os dados no
  -- fim do OUT, com o 245 aberto: esses ainda esperam.
  ayw_s <= '1' when ((A_i(7 downto 0)=x"F5" or A_i(7 downto 0)=x"F6") and ayt_s='1') or
                    (A_i(7 downto 0)=x"FD" and A_i(15)='1' and ay128_ef_s='1') else '0';  -- v12b: o OUT ao 7FFD nao e' do AY
  contention_t_s <= contention_s or hold_s;

  TS_s    <= tsint_s when inter_r='1' else TSold_s;
  -- v3: o 245 fecha mais cedo, logo no inicio do T do video (0,0 em vez de 0,5), e
  -- reabre a 4,0 como antes. O TS interno (portas do SCLD) fica 0,5 - 4,0.
  TSBUF_s <= (vid_r or sombra_rd_s) when inter_r='1' else TSBUFold_s;   -- 245 fechado 0 - 4 nos T de video

end sim;
