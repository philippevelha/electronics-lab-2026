library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;



entity calcolatrice is
  Port (
-- Enter port declarations here:
    clock : in  std_logic;
    reset : in  std_logic;
    sw    : in  std_logic_vector(15 downto 0);
    led   : out std_logic_vector(15 downto 0);
    BTNC  : in  std_logic;
    BTNU  : in  std_logic;
    BTNL  : in  std_logic;
    BTNR  : in  std_logic;
    BTND  : in  std_logic;
    CA, CB, CC, CD, CE, CF, CG, DP : out std_logic; --! modify the constraint file accordingly
    AN    : out std_logic_vector(3 downto 0)

  );
end calcolatrice;

architecture Behavioral of calcolatrice is

-- Internal signals for debouncers
  signal center_edge, up_edge, left_edge, right_edge, down_edge : std_logic;
  -- Input/output signals for accumulator
  signal acc_in, acc_out : signed( 15 downto 0 );
  -- Init and load signals for accumulator
  signal acc_init, acc_enable : std_logic;
  -- Control signals for ALU
  signal do_add, do_sub, do_mult, do_div : std_logic;
  -- The accumulator output should be converted to std_logic_vector
  signal display_value : std_logic_vector( 15 downto 0 );
  -- Signals for input switches
  signal sw_input : std_logic_vector( 15 downto 0 );
 
begin

  -- Buttons Declaration:
  center_detect : entity work.debouncer(Behavioral)
  port map (
    clock   => clock,
    reset   => reset,
    bouncy  => BTNC,
    pulse   => center_edge
  );

  up_detect : entity work.debouncer(Behavioral)
  port map (
    clock   => clock,
    reset   => reset,
    bouncy  => BTNU,
    pulse   => up_edge
  );

  down_detect : entity work.debouncer(Behavioral)
  port map (
    clock   => clock,
    reset   => reset,
    bouncy  => BTND,
    pulse   => down_edge
  );

  left_detect : entity work.debouncer(Behavioral)
  port map (
    clock   => clock,
    reset   => reset,
    bouncy  => BTNL,
    pulse   => left_edge
  );

  right_detect : entity work.debouncer(Behavioral)
  port map (
    clock   => clock,
    reset   => reset,
    bouncy  => BTNR,
    pulse   => right_edge
  );

  -- Instantiate the seven segment display driver
  thedriver : entity work.seven_segment_driver(Behavioral)
  generic map (
    size => 21
  )
  port map (
    clock  => clock,
    reset  => reset,
    digit0 => display_value(3 downto 0),
    digit1 => display_value(7 downto 4),
    digit2 => display_value(11 downto 8),
    digit3 => display_value(15 downto 12),
    CA     => CA,
    CB     => CB,
    CC     => CC,
    CD     => CD,
    CE     => CE,
    CF     => CF,
    CG     => CG,
    DP     => DP,
    AN     => AN
  );

  LED <= SW;

  -- transfer switch input to signal
  sw_input <= SW;

  -- Instantiate the ALU
  the_alu : entity work.alu(Behavioral)
  port map (
    a        => signed(sw_input),
    b        => acc_out,
    add      => do_add,
    subtract => do_sub,
    multiply => do_mult,
    divide   => do_div,
    r        => acc_in
  );

  -- Assigns the output of the corresponding debouncers to the internal signals
  do_add  <= up_edge;
  do_sub  <= down_edge;
  do_mult <= left_edge;
  do_div  <= right_edge;

  -- Declaration accumulator
  the_accumulator : entity work.accumulator(Behavioral)
  port map (
    clock      => clock,
    reset      => reset,
    acc_init   => acc_init,
    acc_enable => acc_enable,
    acc_in     => acc_in,
    acc_out    => acc_out
  );

  -- Assigns the output value to display value
  display_value <= std_logic_vector(acc_out);

  -- Assign acc_enable and acc_init as delivered
  acc_enable <= do_add or do_sub or do_mult or do_div;
  acc_init   <= center_edge;

end Behavioral;
