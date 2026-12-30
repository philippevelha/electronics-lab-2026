library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity accumulator is
  Port (
    clock       : in std_logic;
    reset       : in std_logic;
    acc_init    : in std_logic;                 -- input that reset the outputs (central button)
    acc_enable  : in std_logic;                 -- input that enables the out of the accumulator, stores the new value
    acc_in      : in signed(15 downto 0);       -- input of 16 bit signed = result from the ALU
    acc_out     : out signed(15 downto 0)       -- output of 16 bit signed = stored value
  );
end accumulator;

architecture Behavioral of accumulator is begin

-- At each rising edge one of three things happens: 
-- acc_init is 1 and it goes to 0; 
-- otherwise acc_enable is 1 and it stores acc_in; 
-- otherwise it keeps its value.

  process ( clock, reset ) begin
    if reset = '1' then
      acc_out <= (others => '0'); 
    elsif rising_edge( clock ) then  
      -- if acc_init is active reset the outputs 
      if acc_init = '1' then
        acc_out <= (others => '0');
      elsif acc_enable = '1' then   --otherwise acc_enable is enabled
      acc_out <= acc_in;            -- put the input accessible to the ouput.

      end if;
    end if;
  end process;

end Behavioral;
