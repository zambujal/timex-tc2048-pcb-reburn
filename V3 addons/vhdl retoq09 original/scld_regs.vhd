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
    blackfix_en_o : out std_logic
  );

end entity scld_regs;

architecture beh of scld_regs is

  -- port F3 register (configuracao, escrito por OUT 243,n)
  --  bit 0 : '0' = AY interno so' responde a F5/F6 (Timex)      [por omissao]
  --          '1' = responde tambem a 0FFFDh / 0BFFDh (Spectrum 128)
  --  bit 1 : '0' = dois pretos, BRIGHT afecta o preto (SCLD original)
  --          '1' = preto unico, BRIGHT nao afecta o preto (Spectrum)
  signal ay128_en_r               : std_logic := '0';
  signal blackfix_en_r            : std_logic := '0';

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

end beh;
