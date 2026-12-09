library ieee;
use ieee.std_logic_1164.all;

library work;
use work.all;

entity ParkingSystemTB is 
end ParkingSystemTB;

architecture sim of ParkingSystemTB is

--inputs 
    signal clk_tb          : std_logic := '0';
    signal reset_n_tb      : std_logic := '0';
    signal front_sensor_tb : std_logic := '0';
    signal back_sensor_tb  : std_logic := '0';
    signal password_1_tb   : std_logic_vector(1 downto 0) := (others => '0');
    signal password_2_tb   : std_logic_vector(1 downto 0) := (others => '0');
--outputs 
    signal GREEN_LED_tb : std_logic;
    signal RED_LED_tb   : std_logic;
    signal HEX_1_tb     : std_logic_vector(6 downto 0);
    signal HEX_2_tb     : std_logic_vector(6 downto 0);
    
-- 2. Added clock period constant
    constant clk_period : time := 20 ns;

begin

    DUT: entity work.Car_Parking_System_VHDL
        port map (
            clk          => clk_tb,
            reset_n      => reset_n_tb,
            front_sensor => front_sensor_tb,
            back_sensor  => back_sensor_tb,
            password_1   => password_1_tb,
            password_2   => password_2_tb,
            GREEN_LED    => GREEN_LED_tb,
            RED_LED      => RED_LED_tb,
            HEX_1        => HEX_1_tb,
            HEX_2        => HEX_2_tb
        );


    clk_tb <= not clk_tb after clk_period / 2;

    stimulus: process
    begin
        -- reset asserted 
        report "Starting Testbench - Applying Reset";
                reset_n_tb <= '0';
                front_sensor_tb <= '0';
                back_sensor_tb  <= '0';
                password_1_tb   <= "00";
                password_2_tb   <= "00";
                wait for 100 ns;   
        -- de asset reset 
        reset_n_tb <= '1';
        report "reset released; System should go in IDLE state";
        wait for clk_period; 


    -- scenario 1: normal entry
        report "Starting Scenario : normal entry";     
            -- 1. Car arrives at front sensor
            front_sensor_tb <= '1';
            wait for clk_period;
            -- System should move to WAIT_PASSWORD
            report "  Car at front sensor. State should be WAIT_PASSWORD.";
            --Password entered so it is stable during the 10+ clock cycle
            password_1_tb <= "01";
            password_2_tb <= "10";

            -- 2. Wait 10 clock cycles 
            report "  Waiting 10 cycles for password delay...";
            wait for 10 * clk_period;

            -- 3. Input correct password 
            report " Correct password is read (0110).";
            
            wait for clk_period;
            -- System should transition to RIGHT_PASS

            -- 4. Verify: GREEN LED blinks and display "GO"
            report "  Password entered. State should be RIGHT_PASS (Green LED, 'GO').";
            wait for 20 * clk_period; -- Wait for car to move
            
            -- 5. Car moves off front sensor and onto back sensor
            report "  Car moving through. Front sensor '0', Back sensor '1'.";
            front_sensor_tb <= '0';
            back_sensor_tb  <= '1';
            wait for clk_period;

            -- 6. Car passes back sensor. System returns to IDLE.
            report "  Car passed. Back sensor '0'.";
            back_sensor_tb  <= '0'; 
            password_1_tb   <= "00"; -- Reset password inputs
            password_2_tb   <= "00";
            wait for clk_period;
            report "  Scenario 1 Complete. System should be IDLE.";
            wait for 10 * clk_period; -- Wait for signals to settle

            



        --scenario 2 Wrong Password
            report "Starting scenario: Wrong Password";

            --reset so the scenario starts from IDLE with all outputs off
            reset_n_tb <= '0';
            front_sensor_tb <= '0';
            back_sensor_tb  <= '0';
            password_1_tb   <= "00";
            password_2_tb   <= "00";
            wait for 100 ns;
            reset_n_tb <= '1';
            report "Reset released, system should go in IDLE state";
            wait for clk_period;

            --1 Car arrives at the front sensor
            front_sensor_tb<='1';
            report "Car at the front sensor. State should be WAIT_PASS";
            wait for clk_period;

            --Wrong password typed  
            password_1_tb<="10";
            password_2_tb<="01";
            report "Wrong password typed";
            wait for 11*clk_period;

            report "State should be WRONG_PASS (Red led blinks, 'EE')";
            assert HEX_1_tb = "0000110" and HEX_2_tb = "0000110"
            report "ERROR: display should show EE";
            wait for 5*clk_period; --stay a while in WRONG_PASS

            --Correct password typed
            report "Correct passord entered";
            password_1_tb<="01";
            password_2_tb<="10";
            wait for 3*clk_period;

            report "State should be RIGHT_PASS";
            assert HEX_1_tb = "0000010" and HEX_2_tb = "1000000"
            report "ERROR: display should show GO" severity error;
            wait for 10*clk_period;


        -- * Scenario 3: Multiple Cars  *
            report "Starting Scenario : Multiple Cars";

            --reset so the scenario starts from IDLE with all outputs off
            reset_n_tb <= '0';
            front_sensor_tb <= '0';
            back_sensor_tb  <= '0';
            password_1_tb   <= "00";
            password_2_tb   <= "00";
            wait for 100 ns;
            reset_n_tb <= '1';
            report "Reset released, system should go in IDLE state";
            wait for clk_period;
            
            -- 1. Car 1 enters with correct password -> RIGHT_PASS
            report "  Car 1 at front sensor.";
            front_sensor_tb <= '1';
            wait for clk_period;
            password_1_tb <= "01";
            password_2_tb <= "10";

            wait for 11 * clk_period;
            
            wait for clk_period;
            report "  Car 1 accepted. State should be RIGHT_PASS.";
            
            -- 2. Car 1 is passing: front='1' (Car 2 is immediately behind), back='1' 
            report "  Car 1 passing, Car 2 arrives (front='1', back='1').";
            front_sensor_tb <= '1'; -- Car 2 arrives
            back_sensor_tb  <= '1'; -- Car 1 is passing
            wait for clk_period;
            
            -- 3. Verify: System enters STOP state
            report "  State should be STOP (Red LED, 'SP').";
            wait for 20 * clk_period;
            
            -- 4. Car 1 clears the gate (back='0') and Car 2 is still at the front (front='1')
            --    This should transition from STOP -> WAIT_PASSWORD
            report "  Car 1 clears. Car 2 at front. (front='1', back='0').";
            back_sensor_tb <= '0';
            password_1_tb <= "00"; -- Clear password
            password_2_tb <= "00";
            wait for clk_period;
            report "  State should be WAIT_PASSWORD for Car 2.";

            -- 5. Process Car 2 normally
            report "  Entering correct password for Car 2.";
            password_1_tb <= "01";
            password_2_tb <= "10";
            wait for 11 * clk_period;
            
            report "  Car 2 accepted. State should be RIGHT_PASS.";
            wait for 10*clk_period;

            -- Pass Car 2 through
            report "  Passing Car 2.";
            front_sensor_tb <= '0';
            back_sensor_tb  <= '1';
            wait for clk_period;
            back_sensor_tb  <= '0';
            password_1_tb   <= "00";
            password_2_tb   <= "00";
            wait for clk_period;
            report "  Scenario 3 Complete. System should be IDLE.";
            wait for 300 ns;




        --* Scenario 4: Reset Test *
         --reset so the scenario starts from IDLE with all outputs off
            reset_n_tb <= '0';
            front_sensor_tb <= '0';
            back_sensor_tb  <= '0';
            password_1_tb   <= "00";
            password_2_tb   <= "00";
            wait for 100 ns;
            reset_n_tb <= '1';
            report "Reset released, system should go in IDLE state";

            
            report "Starting Scenario 4: Reset Test";
            front_sensor_tb <= '1';    
            wait for 5 * clk_period;
            report " System put into WAIT_PASSWORD state to test Reset.";
            reset_n_tb <= '0';
            report " Asserting Reset (reset_n = '0'). ";
            wait for 2 * clk_period;
            reset_n_tb <= '1' ;
            front_sensor_tb <= '0';
            report " Reset released. System should immediatly return IDLE and outputs cleared.";    
            report " All scenarios complete  including Reset. Stopping simulation.";
            
            wait;
    end process;

end sim;