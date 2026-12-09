library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity debouncer is
  generic (
    counter_size : integer := 12
  );
  port (
    -- Enter port declarations here:
    clock : in std_logic;-- * A "clock" clock input
    reset : in std_logic;-- * A "reset" reset input
    bouncy : in std_logic;-- * An input for the "bouncy" button
    pulse : out std_logic-- * One output for the "pulse" pulse
  );
end debouncer;

architecture behavioral of debouncer is
    constant COUNTER_MAX : integer := 2**counter_size - 1;
  -- Definition of internal signals:
  signal counter : integer range 0 to COUNTER_MAX;-- * counter: keeps track of the time interval in which the signal is stable
  signal candidate_value : std_logic;-- * candidate_value: Keep track of the candidate stable value
  signal stable_value : std_logic;-- * stable_value: Keep track of the current stable value
  signal delayed_stable_value : std_logic;-- * delayed_stable_value: Delayed version of stable value to generate output
begin

  process ( clock, reset ) begin
    if reset = '0' then
      -- reset counter, stable and candidate value
      counter <= COUNTER_MAX;
      candidate_value <= '0';
      stable_value <= '0';
    elsif rising_edge( clock ) then
      -- Check whether the signal is stable
      if bouncy = candidate_value then
        -- Stable signal. Check for how long
        if counter = 0 then
          -- Update stable value
          stable_value <= candidate_value;
        else
         -- Decrement the counter
          counter <= counter - 1;
        end if;
      else
        -- Signal not stable. Update the candidate value and reset the counter
        candidate_value <= bouncy;
        counter <= COUNTER_MAX;
      end if;
    end if;
  end process;

  -- Process that creates a delayed version of the stable signal (delayed_stable_value)
  process ( clock, reset ) begin
    if reset = '0' then
      -- Assignment of reset value
      delayed_stable_value <= '0';
    elsif rising_edge( clock ) then
      -- Value assignment to each clock cycle
      delayed_stable_value <= stable_value;
    end if;
  end process;

  -- Generate output pulse
  pulse <= '1' when stable_value = '1' and delayed_stable_value = '0' else
           '0';

end behavioral;

