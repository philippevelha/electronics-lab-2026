library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity accumulator is
  Port (
    clk : in std_logic;
    rst : in std_logic;
    acc_init : in std_logic;
    acc_enable : in std_logic;
    acc_in : in signed(15 downto 0);
    acc_out : out signed(15 downto 0)
  );
end accumulator;

architecture Behavioral of accumulator is begin

  process ( clk, rst ) begin
    if rst = '1' then
      acc_out<=(others => '0');
    elsif rising_edge( clk ) then
      if acc_init='1'  then
        acc_out<= (others => '0');
      elsif acc_enable='1' then
        acc_out <= acc_in;
      end if;
    end if;
  end process;

end Behavioral;
