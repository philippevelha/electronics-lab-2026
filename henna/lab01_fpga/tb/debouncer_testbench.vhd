library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity debouncer_testbench is
end debouncer_testbench;

architecture Behavioral of debouncer_testbench is

  component debouncer
    generic (
      counter_size : integer := 12
    );
    port (
      clock, reset : in  std_logic;
      bouncy       : in  std_logic;
      pulse        : out std_logic
    );
  end component;

  signal clock  : std_logic := '0';
  signal reset  : std_logic := '1';
  signal bouncy : std_logic := '0';
  signal pulse  : std_logic := '0';

begin

  dut : debouncer
    generic map (
      counter_size => 12
    )
    port map (
      clock  => clock,
      reset  => reset,
      bouncy => bouncy,
      pulse  => pulse
    );

  clock <= not clock after 5 ns;

  dut_test_proc : process
  begin
    reset <= '0';
    wait for 20 ns;
    reset <= '1';
    wait for 20 ns;

    -- Short bounces (shorter than 2^12 * 10 ns = 40.96 us)
    bouncy <= '1'; wait for 10 ns;
    bouncy <= '0'; wait for 10 ns;
    bouncy <= '1'; wait for 15 us;

    -- Brief glitch then long stable press (> 40.96 us)
    bouncy <= '0'; wait for 10 ns;
    bouncy <= '1'; wait for 50 us;

    -- Release
    bouncy <= '0';
    wait for 50 us;

    wait;
  end process;

end Behavioral;