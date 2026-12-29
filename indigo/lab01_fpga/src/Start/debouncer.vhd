library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity debouncer is
  generic (
    counter_size : integer := 12
  );
  port (
    -- Enter port declarations here:
    clk : in std_logic;
    rst : in std_logic;
    bouncy : in std_logic;
    pulse : out std_logic
  );
end debouncer;

architecture behavioral of debouncer is

  -- Definition of internal signals:
  signal counter : unsigned (counter_size-1 downto 0);
  signal candidate_value : std_logic;
  signal stable_value : std_logic;
  signal delayed_stable_value : std_logic;
begin

  process ( clk, rst ) begin
    if rst = '1' then
      counter <= (others => '1');
      stable_value <= '0';
      candidate_value <= '0';
    elsif rising_edge( clk ) then
      -- Check whether the signal is stable
      if bouncy = candidate_value then
        if counter = 0 then
        stable_value <= candidate_value;
        else
        counter <= counter - 1;
        end if;
        candidate_value <= bouncy;
        counter <= (others => '1');
      end if;
    end if;
  end process;

  -- Process that creates a delayed version of the stable signal (delayed_stable_value)
  process ( clk, rst ) begin
    if rst = '1' then
      delayed_stable_value <='0';
    elsif rising_edge( clk ) then
      delayed_stable_value <= stable_value;
      -- Value assignment to each clock cycle
    end if;
  end process;

  -- Generate output pulse
  pulse <= '1' when stable_value = '1' and delayed_stable_value = '0' else
           '0';

end behavioral;

