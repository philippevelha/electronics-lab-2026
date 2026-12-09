library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;



entity Car_Parking_System_VHDL_TB is
end Car_Parking_System_VHDL_TB;

architecture rtl of Car_Parking_System_VHDL_TB is  

constant clk_period : time := 20 ns; --> clk freq = 50Mhz

component Car_Parking_System_VHDL is 
    port (
    clk          : in  std_logic;
    reset_n      : in  std_logic;
    front_sensor : in  std_logic;
    back_sensor  : in  std_logic;
    password_1   : in  std_logic_vector(1 downto 0);
    password_2   : in  std_logic_vector(1 downto 0);
    GREEN_LED    : out std_logic;
    RED_LED      : out std_logic;
    HEX_1        : out std_logic_vector(6 downto 0);
    HEX_2        : out std_logic_vector(6 downto 0)
    );
end component;

    -- input: by default, reset_n = 0, state idle.
  signal tb_clk          : std_logic                    := '0';
  signal tb_reset_n      : std_logic                    := '0';
  signal tb_front_sensor : std_logic                    := '0';
  signal tb_back_sensor  : std_logic                    := '0';
  signal tb_password_1   : std_logic_vector(1 downto 0) := "00";
  signal tb_password_2   : std_logic_vector(1 downto 0) := "00";

  -- Output signals
  signal tb_GREEN_LED : std_logic;
  signal tb_RED_LED   : std_logic;
  signal tb_HEX_1     : std_logic_vector(6 downto 0);
  signal tb_HEX_2     : std_logic_vector(6 downto 0);

begin
-- DUT = Device Under Test
DUT : Car_Parking_System_VHDL
    -- we map the input signals we want to send and the output
    -- signals we want to check to the inputs and outputs of the actual device.
    -- Those in the right are the testbench signals.
    port map (
    clk          => tb_clk,
    reset_n      => tb_reset_n,
    front_sensor => tb_front_sensor,
    back_sensor  => tb_back_sensor,
    password_1   => tb_password_1,
    password_2   => tb_password_2,
    GREEN_LED    => tb_GREEN_LED,
    RED_LED      => tb_RED_LED,
    HEX_1        => tb_HEX_1,
    HEX_2        => tb_HEX_2
    );


    -- We generate the clock

    clock : process 
    begin
        tb_clk <= '0';
        wait for clk_period / 2;
        tb_clk <= '1';
        wait for clk_period / 2;
    end process clock;

    dut_process : process
    begin
        -- scenario 1.
        wait for clk_period;
        -- remove reset
        tb_reset_n <= '1';
        wait for clk_period;


        -- scenario 1: normal entry
        tb_front_sensor <= '1';
        tb_password_1 <= "01";
        tb_password_2 <= "10";

        wait for clk_period * 11;


        assert (tb_HEX_1 = "0000010" and tb_HEX_2 = "1000000")
        report "Scenario 1 failed: the display did not show 'GO'"
        severity error;

        -- check that GREEN_LED is blinking by checking if it follows the clock.
        wait for clk_period / 4;
        assert (tb_GREEN_LED = '0')
        report "Scenario 1 failed: GREEN_LED did not follow clk low"
        severity error;

        wait for clk_period / 2;
        assert (tb_GREEN_LED = '1')
        report "Scenario 1 failed: GREEN_LED did not follow clk high"
        severity error;

        wait for clk_period / 4; -- one clock cycle in total.


        tb_front_sensor <= '0'; -- the car passes, we assume the sensors change istantaneously.
        tb_back_sensor <= '1';
        wait for clk_period;
        tb_back_sensor <= '0';
        wait for clk_period;

        -- We need to verify that the system goes back to IDLE.
        -- We need a state register and a state codiing to do it?
        -- no need for a state register: IDLE is the only state with both displays off and both LEDs = '0'
        assert (tb_HEX_1 = "1111111" and tb_HEX_2 = "1111111" and tb_GREEN_LED = '0' and tb_RED_LED = '0')
        report "Scenario 1 failed: the system did not go back to IDLE"
        severity error;


        -- Scenario 2: wrong password. 
        wait for clk_period;
        tb_reset_n <= '0';
        tb_front_sensor <= '0';
        tb_back_sensor <= '0';
        tb_password_1 <= "00";
        tb_password_2 <= "00";
        wait for clk_period * 2;
        tb_reset_n <= '1';
        wait for clk_period;

        -- Car arrives
        tb_front_sensor <= '1';
        tb_password_1 <= "00";
        tb_password_2 <= "00";
        wait for clk_period * 11;

        -- Check red LED blinking: recall it was already on.


        wait for clk_period / 4;
        assert (tb_RED_LED = '0')
        report "Scenario 2 failed: RED_LED did not follow clk low"
        severity error;
        
        wait for clk_period / 2;
        assert (tb_RED_LED = '1')
        report "Scenario 2 failed: RED_LED did not follow clk high"
        severity error;

        wait until falling_edge(tb_clk);

        assert (tb_HEX_1 = "0000110" and tb_HEX_2 = "0000110")
        report "Scenario 2 failed: the display did not show 'EE'"
        severity error;

        -- Wait the led to stop blinking and the state transition back to wait password to happen:
        tb_password_1 <= "01";
        tb_password_2 <= "10";
        wait for clk_period * 12;

        -- check if we are in right_pass:
        assert (tb_HEX_1 = "0000010" and tb_HEX_2 = "1000000")
        report "Scenario 2 failed: the system did not go to RIGHT_PASS"
        severity error;

        wait for clk_period;
        -- Assume the car goes! Otherwise we go back to wait pass
        tb_front_sensor <= '0';
        tb_back_sensor <= '1';
        wait for clk_period;

        -- Then it goes past back sensor
        tb_back_sensor <= '0';
        wait for clk_period * 2;

       -- Scenario 3: Multiple cars 
        wait for clk_period;
        tb_reset_n <= '0';
        tb_front_sensor <= '0';
        tb_back_sensor <= '0';
        tb_password_1 <= "00";
        tb_password_2 <= "00";
        wait for clk_period * 2;
        tb_reset_n <= '1';
        wait for clk_period;

        tb_front_sensor <= '1';
        tb_password_1 <= "01";
        tb_password_2 <= "10";
        wait for clk_period * 11;         

        -- car 1 goes and car 2 arrives.
        tb_front_sensor <= '1';
        tb_back_sensor <= '1';

        -- clear password
        tb_password_1 <= "00";
        tb_password_2 <= "00";
        wait for clk_period * 3;
        
        -- Verify system enters STOP state ("SP", RED_LED blinking)
        assert (tb_HEX_1 = "0100100" and tb_HEX_2 = "0001100" and tb_GREEN_LED = '0')
            report "Scenario 3 failed: system did not enter STOP state ('SP')"
            severity error;

        wait for clk_period / 4;
        assert (tb_RED_LED = '0')
        report "Scenario 3 failed: RED_LED did not follow clk low in STOP"
        severity error;

        wait for clk_period / 2;
        assert (tb_RED_LED = '1')
        report "Scenario 3 failed: RED_LED did not follow clk high in STOP"
        severity error;

        wait until falling_edge(tb_clk);

        -- car 1 goes away
        tb_back_sensor <= '0'; 

        -- car 2 enters right password
        tb_password_1 <= "01";
        tb_password_2 <= "10";
        wait for clk_period * 11;
        
        -- verify everything goes correctly.
        assert (tb_HEX_1 = "0000010" and tb_HEX_2 = "1000000")
        report "Scenario 3 failed: Car 2 did not reach RIGHT_PASS ('GO')"
        severity error;

        -- Car 2 clears front_sensor and passes back_sensor
        tb_front_sensor <= '0';
        tb_back_sensor  <= '1';
        wait for clk_period;
        -- car 2 goes away
        tb_back_sensor  <= '0';
        wait for clk_period * 2;

        assert (tb_HEX_1 = "1111111" and tb_HEX_2 = "1111111" and tb_GREEN_LED = '0' and tb_RED_LED = '0')
        report "Scenario 3 failed: system did not return to IDLE after both cars"
        severity error;
        
        -- Scenario 4: Reset.
        wait for clk_period;
        tb_reset_n      <= '0';
        tb_front_sensor <= '0';
        tb_back_sensor  <= '0';
        tb_password_1   <= "00";
        tb_password_2   <= "00";
        wait for clk_period * 2;
        tb_reset_n <= '1';
        wait for clk_period;

        -- Any state, we go to right pass
        tb_front_sensor <= '1';
        tb_password_1 <= "01";
        tb_password_2 <= "10";
        wait for clk_period * 11;


        -- Move to middle of clk high phase (5 ns after rising edge, where GREEN_LED = '1')
        wait for (clk_period * 3) / 4;
        assert (tb_GREEN_LED = '1')
        report "Scenario 4 setup failed: GREEN_LED expected high mid-cycle"
        severity error;

        --  Assert asynchronous reset
        tb_reset_n      <= '0';
        wait for 1 ns; -- Check before any clock edge occurs

        -- Verify IDLE 
        assert (tb_HEX_1 = "1111111" and tb_HEX_2 = "1111111" and tb_GREEN_LED = '0' and tb_RED_LED = '0')
        report "Scenario 4 failed: asynchronous reset did not immediately reset to IDLE and outputs are not reset."
        severity error;

        wait;

    end process dut_process;
end architecture;