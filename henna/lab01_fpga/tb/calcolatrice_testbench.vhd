library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity calcolatrice_testbench is
end calcolatrice_testbench;

architecture Behavioral of calcolatrice_testbench is
  signal clock, reset : std_logic := '0';
  signal SW           : std_logic_vector(15 downto 0) := (others => '0');
  signal LED          : std_logic_vector(15 downto 0);
  signal CA, CB, CC, CD, CE, CF, CG, DP : std_logic;
  signal AN           : std_logic_vector(7 downto 0);
  signal BTNC, BTNU, BTNL, BTNR, BTND : std_logic := '0';
begin

  dut : entity work.calcolatrice(Behavioral)
    port map (
      clock => clock,
      reset => reset,
      SW    => SW,
      LED   => LED,
      CA    => CA, CB => CB, CC => CC, CD => CD,
      CE    => CE, CF => CF, CG => CG, DP => DP,
      AN    => AN,
      BTNC  => BTNC, BTNU => BTNU, BTNL => BTNL, BTNR => BTNR, BTND => BTND
    );

  process
  begin
    clock <= '1'; wait for 5 ns;
    clock <= '0'; wait for 5 ns;
  end process;

  process
  begin
    reset <= '1'; wait for 130 ns;
    reset <= '0';
    wait;
  end process;

  process
  begin
    SW   <= (others => '0');
    BTNC <= '0';
    BTNU <= '0';
    BTNL <= '0';
    BTNR <= '0';
    BTND <= '0';
    wait for 156 ns;

    -- Set 41 on switches and initialize accumulator
    SW <= "0000000000101001"; -- 41
    wait for 10 ns;
    BTNC <= '1';
    wait for 11 ms;
    BTNC <= '0';
    wait for 100 ns;

    -- Add SW (41) to accumulator (0 -> 41) via BTNU
    BTNU <= '1';
    wait for 11 ms;
    BTNU <= '0';
    wait for 100 ns;

    -- Set 6 on switches and trigger operation via BTNR
    SW <= "0000000000000110"; -- 6
    wait for 10 ns;
    BTNR <= '1';
    wait for 11 ms;
    BTNR <= '0';

    wait;
  end process;

end Behavioral;