library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
entity accumulator is
  port (
    -- Put here the different ports needed:
    -- * One input for the clock                           "clock"
    -- * One input for the reset                           "reset"
    -- * The input that reset the outputs (Central Button) "acc_init".
    -- * An input that enables the out of the accumulator  "acc_enable"
    -- * An ipunt of a 16 bit signed                        "acc_in"
    -- * An output of a 16 bit signed                       "acc_out"
    clock      : in std_logic;
    reset      : in std_logic;
    acc_init   : in std_logic;
    acc_enable : in std_logic;
    acc_in     : in signed(15 downto 0);
    acc_out    : out signed(15 downto 0)
  );
end accumulator;

architecture Behavioral of accumulator is begin

  process (clock, reset) begin
    if reset = '1' then
      -- put the reset values
      acc_out <= (others => '0');
    elsif rising_edge(clock) then
      -- if acc_init is active reset the outputs otherwise acc_enable is enable
      -- put the input accessible to the ouput.
      if acc_init = '1' then
        acc_out <= (others => '0');
      elsif acc_enable = '1' then
        acc_out <= acc_in;
      end if;
    end if;
  end process;

end Behavioral;
