library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity accumulator is
  Port (
   clock : in std_logic;
   reset : in std_logic;
   acc_init : in std_logic;
   acc_enable : in std_logic;
   acc_in : in signed(15 downto 0);
   acc_out : out signed(15 downto 0)
  );
end accumulator;

architecture Behavioral of accumulator is 
    signal acc_reg: signed(15 downto 0) := (others => '0');
begin

  process ( clock, reset ) 
  begin
    if reset = '1' then
        acc_reg <= (others => '0');
    elsif rising_edge( clock ) then
        if acc_init = '1' then
        acc_reg <= (others => '0');
        
      elsif acc_enable = '1' then
        acc_reg <= acc_in;
      end if;
    end if;
  end process;

   acc_out <= acc_reg;
end Behavioral;
