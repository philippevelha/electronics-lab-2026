library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Car_Parking_System_tb is
end Car_Parking_System_tb;

architecture sim of Car_Parking_System_tb is

    -- Clock configuration based on frequency
    constant clk_hz     : integer := 50_000_000; -- 50 MHz
    constant clk_period : time := 1 sec / clk_hz;

    -- Signals
    signal clk         : std_logic := '1'; -- Initialized to 1
    signal reset_n     : std_logic := '0';
    signal front_sensor: std_logic := '0';
    signal back_sensor : std_logic := '0';
    signal password_1  : std_logic_vector(1 downto 0) := "00";
    signal password_2  : std_logic_vector(1 downto 0) := "00";
    signal GREEN_LED   : std_logic;
    signal RED_LED     : std_logic;
    signal HEX_1       : std_logic_vector(6 downto 0);
    signal HEX_2       : std_logic_vector(6 downto 0);

begin

    -- Clock generation
    clk <= not clk after clk_period / 2;

    -- Direct Entity Instantiation (no component declaration needed)
    DUT : entity work.Car_Parking_System_VHDL(rtl)
    port map (
        clk          => clk,
        reset_n      => reset_n,
        front_sensor => front_sensor,
        back_sensor  => back_sensor,
        password_1   => password_1,
        password_2   => password_2,
        GREEN_LED    => GREEN_LED,
        RED_LED      => RED_LED,
        HEX_1        => HEX_1,
        HEX_2        => HEX_2
    );

    -- Stimulus and Verification Process
    stim_proc: process
        variable errors : natural := 0;

        -- Self-checking procedure
        procedure check(cond : boolean; msg : string) is
        begin
            if not cond then
                report "ERROR: " & msg severity error;
                errors := errors + 1;
            end if;
        end procedure;

    begin
        
        -- INITIAL RESET
        
        wait for clk_period * 2;
        reset_n <= '1'; -- Release Reset
        report "RESET - System in IDLE";
        wait for clk_period * 2;

    
        -- SCENARIO 1: Normal Entry
    
        report "--- SCENARIO 1: Normal Entry ---";
        front_sensor <= '1';
        password_1 <= "01"; -- Input correct password
        password_2 <= "10";
        
        -- Wait for 10-cycle delay + 1 cycle for state transition
        wait for clk_period * 12; 
        
        check(HEX_1 = "0000010" and HEX_2 = "1000000", "S1: Display should be 'GO'");
        report "S1: Correct password processed, transition to RIGHT_PASS";

        front_sensor <= '0';      -- Car passes gate
        back_sensor <= '1';       -- Car triggers back sensor
        wait for clk_period * 2;
        back_sensor <= '0';       -- Car fully passed
        
        wait for clk_period * 3;
        check(HEX_1 = "1111111", "S1: System should return to IDLE (Displays OFF)");



        -- SCENARIO 2: Wrong Password

        report "--- SCENARIO 2: Wrong Password ---";
        front_sensor <= '1';
        password_1 <= "00"; -- Input WRONG password
        password_2 <= "00";
        wait for clk_period * 12;
        
        check(HEX_1 = "0000110" and HEX_2 = "0000110", "S2: Display should be 'EE'");
        report "S2: Wrong password detected, in WRONG_PASS state";

        -- Fix password to escape WRONG_PASS
        password_1 <= "01"; 
        password_2 <= "10";
        wait for clk_period * 4;
        
        check(HEX_1 = "0000010", "S2: Display should switch to 'GO'");
        
        front_sensor <= '0';
        back_sensor <= '1';
        wait for clk_period * 2;
        back_sensor <= '0';
        wait for clk_period * 3;



        -- SCENARIO 3: Multiple Cars

        report "--- SCENARIO 3: Multiple Cars ---";
        front_sensor <= '1';
        password_1 <= "01"; 
        password_2 <= "10";
        wait for clk_period * 12; -- System enters RIGHT_PASS
        
        back_sensor <= '1';  -- Car 1 is passing
        front_sensor <= '1'; -- Car 2 arrives at the same time
        wait for clk_period * 4;
        
        check(HEX_1 = "0100100" and HEX_2 = "0001100", "S3: Display should be 'SP' (STOP)");
        report "S3: Tailgating detected, system entered STOP";

        back_sensor <= '0'; -- Car 1 clears gate, System goes back to WAIT_PASSWORD for Car 2
        wait for clk_period * 12;
        
        front_sensor <= '0';
        back_sensor <= '1';
        wait for clk_period * 2;
        back_sensor <= '0';
        wait for clk_period * 3;



        -- SCENARIO 4: Reset during operation

        report "--- SCENARIO 4: Asynchronous Reset ---";
        front_sensor <= '1';
        wait for clk_period * 5; -- Mid-wait
        
        reset_n <= '0';          -- Assert reset asynchronously
        wait for 10 ns;
        check(HEX_1 = "1111111", "S4: System did not immediately reset to IDLE");
        report "S4: Asynchronous reset successful";
        
        reset_n <= '1';


        
        -- Extra scenario to test if the system can handle a long vehicle that triggers both sensors
        report "--- SCENARIO 5: Long Vehicle ---";
        front_sensor <= '0';             -- clearing from previous scenario
        wait for clk_period * 2;

        front_sensor <= '1';
        password_1 <= "01"; -- Input correct password
        password_2 <= "10";
        -- Wait for 10-cycle delay + 1 cycle for state transition
        wait for clk_period * 12; 
        
        check(HEX_1 = "0000010" and HEX_2 = "1000000", "S5: Display should be 'GO'");
        report "S5: Correct password processed, transition to RIGHT_PASS";

        back_sensor <= '1';              -- vehicle covers both sensors
        wait for clk_period * 2;
        check(HEX_1 = "0100100" and HEX_2 = "0001100", "S5: Display should be 'SP' (STOP)");
        report "S5: Long vehicle detected, system entered STOP";
        
        front_sensor <= '0';              -- vehicle clears front sensor but still covers back sensor
        wait for clk_period * 2;

        back_sensor <= '0';            -- vehicle clears back sensor: fully passed
        wait for clk_period * 2;
        check(HEX_1 = "1111111" and HEX_2 = "1111111", "S5: System should return to IDLE");
        report "S5: Long vehicle passed";


        -- SUMMARY

        report "---------------------------------------------";
        if errors = 0 then
            report "TEST PASSED (0 errors)";
        else
            report "TEST FAILED: " & integer'image(errors) & " errors found." severity failure;
        end if;
        report "simulation finished";
        
        wait; -- Stop simulation
    end process;

end architecture sim;