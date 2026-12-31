--
-- TIMEX(tm) SCLD contention control
--
--  (c) by Load ZX Museum <curator@loadzx.com>
--  (c) by Alvaro Lopes <alvieboy@alvie.com>
--  (c) by Paulo Cortesao <cortesao.paulo@outlook.pt>
--  (c) by Antonio Vitor <nao tenho email nem telefone>
--
-- This VHDL Model is licensed under a
-- Creative Commons Attribution-ShareAlike 4.0 International License.
--
-- You should have received a copy of the license along with this
-- work. If not, see <https://creativecommons.org/licenses/by-sa/4.0/>.
--
-- TIMEX is a trademark of TIMEX GROUP USA, INC
--
-- The authors of this work are not affiliated, sponsored or have any
-- partnership with the trademark holders. The trademark holders do not
-- sponsor or endorse this work or any of its authors.
--

library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.numeric_std.all;
library work;


entity scld_regs is
  generic (
    F3_INI        : std_logic_vector(7 downto 0) := x"00"   -- valor do porto F3 ao ligar
  );
  port (
    -- synthesis translate_off
    simcontrol    : in simcontrol_in_type;
    -- synthesis translate_on
    clk_i         : in std_logic;
    cpuclk_i      : in std_logic;
    hcounter_i    : in std_logic_vector(1 downto 0);
    D_i           : in std_logic_vector(7 downto 0);
    A_i           : in std_logic_vector(15 downto 0);
    IORQ_i        : in std_logic;
	 MREQ_i          : in std_logic;
    WR_i          : in std_logic;
    TS_i          : in std_logic;
    screenmode_o  : out std_logic_vector(2 downto 0);
    hirescolor_o  : out std_logic_vector(2 downto 0);
    disableint_o  : out std_logic;
    bank_o        : out std_logic; -- 0: dock, 1: exrom.
    border_o      : out std_logic_vector(2 downto 0);
    ear_o         : out std_logic;
    banksel_o     : out std_logic_vector(7 downto 0);
    ay128_en_o    : out std_logic;
    blackfix_en_o : out std_logic;
    tempo128_o    : out std_logic;
    cont13_o      : out std_logic;
    spec_o        : out std_logic;
    floatbus_o    : out std_logic;
    sombra_o      : out std_logic;
    penta_o       : out std_logic
  );

end entity scld_regs;

architecture beh of scld_regs is

  -- port F3 register (configuracao, escrito por OUT 243,n)
  --  bit 0 : '0' = AY interno so' responde a F5/F6 (Timex)      [por omissao]
  --          '1' = responde tambem a 0FFFDh / 0BFFDh (Spectrum 128)
  --  bit 1 : '0' = dois pretos, BRIGHT afecta o preto (SCLD original)
  --          '1' = preto unico, BRIGHT nao afecta o preto (Spectrum)
  --  bit 2 : '0' = tempos do 48K sempre (224 T x 312 linhas)       [por omissao]
  --          '1' = no modo 128K (F4 = F0) tempos do 128K (228 T x 311 linhas)
  --  bit 3 : '0' = contencao so' nos bancos 5 e 7 (os que estao na RAM de video) [por omissao]
  --          '1' = no modo 128K tambem nos bancos 1 e 3, como num 128K/+2
  --  bit 4 : '0' = contencao como o SCLD da Timex (todas as linhas, todas as portas) [por omissao]
  --          '1' = no modo 128K, contencao como num Spectrum: so' nas 192 linhas de imagem,
  --                e nas portas so' as que o SCLD tem de ler (pares, A1=0, F3 e FF)
  --  bit 5 : '0' = ler a porta FF devolve o registo do Timex          [por omissao]
  --          '1' = ler a porta FF devolve o barramento flutuante, como num Spectrum
  --                (escrever na FF continua a mudar o modo de ecra)
  --                (o SCLD nao responde; vem o byte que o video esta' a ler, ou FFh)
  --  bit 6 : '0' = normal                                           [por omissao]
  --          '1' = modo sombra: a SRAM do DivTIESUS tem uma copia da RAM de video e
  --                serve as leituras do CPU de 4000h-7FFFh (e dos bancos 5/7 em C000h).
  --                Nessas leituras o SCLD nao faz nada: buffer (TS) fechado, sem RAS/CAS,
  --                sem contencao. As escritas vao as duas (SRAM e 4464) e continuam com
  --                contencao, mas so' depois de o CPU mostrar que e' escrita (MREQ em
  --                baixo com RD em cima): o relogio fica parado em T2 em vez de T1.
  --                So' ligar depois de a SRAM ter a copia (SOMBRA.TAP).
  signal ay128_en_r               : std_logic := F3_INI(0);
  signal blackfix_en_r            : std_logic := F3_INI(1);
  signal tempo128_r               : std_logic := F3_INI(2);
  signal cont13_r                 : std_logic := F3_INI(3);
  signal spec_r                   : std_logic := F3_INI(4);
  signal floatbus_r               : std_logic := F3_INI(5);
  signal sombra_r                 : std_logic := F3_INI(6);
  --  bit 7 : '1' = no modo 128K, tempos do Pentagon 128: 224 T x 320 linhas (71680 T),
  --                INT 80 linhas antes do ecra, sem contencao nos bancos 1 e 3
  signal penta_r                  : std_logic := F3_INI(7);

  -- port FF registers
  signal screenmode_r             : std_logic_vector(2 downto 0) := "000";
  signal hirescolor_r             : std_logic_vector(2 downto 0) := "000";
  signal disableint_r             : std_logic := '0';
  signal bank_r                   : std_logic := '0'; -- 0: dock, 1: exrom.

  -- port FE registers
  signal border_r                 : std_logic_vector(2 downto 0) := "000";
  signal ear_r                    : std_logic := '0';

  -- port F4 registers
  signal banksel_r                : std_logic_vector(7 downto 0) := (others => '0'); -- '0': HOME, '1': DOCK/EXROM

begin

  process(
    -- synthesis translate_off
    simcontrol,
    -- synthesis translate_on
    clk_i)
  begin
    if falling_edge(clk_i) then
      if hcounter_i(1 downto 0)="00" then
        if IORQ_i='0' and WR_i='0' and TS_i='0' and MREQ_i='1' then
          -- A porta FF aceita sempre a escrita (os modos do Timex ficam tambem nas
          -- maquinas ZX); com o bit 5 do F3 so' a leitura da' o barramento flutuante.
          if A_i(7 downto 0)=x"FF" then
            screenmode_r  <= D_i(2 downto 0);
            hirescolor_r  <= D_i(5 downto 3);
            disableint_r  <= D_i(6);
            bank_r        <= D_i(7);
          end if;

          if A_i(7 downto 0)=x"F4" then
            banksel_r     <= D_i;
          end if;

          if A_i(7 downto 0)=x"F3" then
            ay128_en_r    <= D_i(0);
            blackfix_en_r <= D_i(1);
            tempo128_r    <= D_i(2);
            cont13_r      <= D_i(3);
            spec_r        <= D_i(4);
            floatbus_r    <= D_i(5);
            sombra_r      <= D_i(6);
            penta_r       <= D_i(7);
          end if;

          if A_i(7 downto 0)=x"FE" then
            border_r <= D_i(2 downto 0);
            ear_r    <= D_i(4);
          end if;

        end if;
      end if;
    end if;

  end process;

  screenmode_o  <= screenmode_r;
  hirescolor_o  <= hirescolor_r;
  disableint_o  <= disableint_r;
  bank_o        <= bank_r;
  border_o      <= border_r;
  ear_o         <= ear_r;
  banksel_o     <= banksel_r;
  ay128_en_o    <= ay128_en_r;
  blackfix_en_o <= blackfix_en_r;
  tempo128_o    <= tempo128_r;
  cont13_o      <= cont13_r;
  spec_o        <= spec_r;
  floatbus_o    <= floatbus_r;
  sombra_o      <= sombra_r;
  penta_o       <= penta_r;

end beh;
