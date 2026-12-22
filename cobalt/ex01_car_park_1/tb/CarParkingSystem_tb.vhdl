library ieee;
use ieee.std_logic_1164.all;

entity CarParkingSystem_tb is
end entity CarParkingSystem_tb;

architecture test of CarParkingSystem_tb is
    -- Component under test
    component Car_Parking_System_VHDL is
        port(
            clk          : in  std_logic;
            reset_n      : in  std_logic; -- active low, asynchronous
            front_sensor : in  std_logic;
            back_sensor  : in  std_logic;
            password_1   : in  std_logic_vector(1 downto 0);
            password_2   : in  std_logic_vector(1 downto 0);
            GREEN_LED    : out std_logic;
            RED_LED      : out std_logic;
            HEX_1        : out std_logic_vector(6 downto 0); -- segments gfedcba
            HEX_2        : out std_logic_vector(6 downto 0)
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    -- Input signals
    signal s_clk          : std_logic := '0';
    signal s_reset_n      : std_logic := '0';
    signal s_front_sensor : std_logic := '0';
    signal s_back_sensor  : std_logic := '0';
    signal s_password_1   : std_logic_vector(1 downto 0) :="00";
    signal s_password_2   : std_logic_vector(1 downto 0) :="00";

    -- Output signals
    signal s_GREEN_LED : std_logic;
    signal s_RED_LED   : std_logic;
    signal s_HEX_1     : std_logic_vector(6 downto 0);
    signal s_HEX_2     : std_logic_vector(6 downto 0);
begin
    UUT : Car_Parking_System_VHDL
        port map(
            clk          => s_clk,
            reset_n      => s_reset_n,
            front_sensor => s_front_sensor,
            back_sensor  => s_back_sensor,
            password_1   => s_password_1,
            password_2   => s_password_2,
            GREEN_LED    => s_GREEN_LED,
            RED_LED      => s_RED_LED,
            HEX_1        => s_HEX_1,
            HEX_2        => s_HEX_2
        );

    -- Generate clock signal
    Clk_Process : process
    begin
        s_clk <= '0';
        wait for CLK_PERIOD / 2;
        s_clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    Stim_Process : process
    -- boolean variables used for verification of blinking LEDs  
        variable saw0 : boolean := false;
        variable saw1 : boolean := false;
        variable sawerr : boolean := false;
        
        variable isCorrect : boolean := true;
        -- variable used for indicating the scenario we're in while printing
        variable n : integer := 0;

        procedure sawreset is
        begin
            saw0 := false;
            saw1 := false;
            sawerr := false;
        end procedure;

        procedure check_right is
        begin
            for i in 1 to 4 loop
                if s_GREEN_LED = '0' then saw0 := true; end if;
                if s_GREEN_LED = '1' then saw1 := true; end if;
                if s_RED_LED = '1' then sawerr := true; end if;
                wait until rising_edge(s_clk);
            end loop;
        assert (saw0 = true and saw1 = true and sawerr = false)
            report "Scenario " & integer'image(n) & " failed: Green LED not blinking or Red LED active"
            severity error;
        if not (saw0 = true and saw1 = true and sawerr = false) then isCorrect := false; end if;
        assert (s_HEX_1 = "0000010" and s_HEX_2 = "1000000")
            report "Scenario " & integer'image(n) & " failed: Displays showing wrong message"
            severity error;
        if not (s_HEX_1 = "0000010" and s_HEX_2 = "1000000") then isCorrect := false; end if;
        wait for 1 ns; --step off the clock edge
    end procedure;

        procedure check_idle is
        begin
            assert (s_RED_LED = '0' and s_GREEN_LED = '0')
            report "Scenario " & integer'image(n) & " failed: LED is active during idle"
                severity error;
            if not (s_RED_LED = '0' and s_GREEN_LED = '0') then isCorrect := false; end if;
            assert (s_HEX_1 = "1111111" and s_HEX_2 = "1111111")
                report "Scenario " & integer'image(n) & " failed: Displays active during idle"
                severity error;
            if not (s_HEX_1 = "1111111" and s_HEX_2 = "1111111") then isCorrect := false; end if;
            wait for 1 ns;
        end procedure;   
        
        procedure check_wait is
        begin
            assert (s_RED_LED = '1' and s_GREEN_LED = '0')
            report " Scenario " & integer'image(n) & " failed: error with LED during WAIT_PASSWORD"
                severity error;
            if not (s_RED_LED = '1' and s_GREEN_LED = '0') then isCorrect := false; end if;
            assert (s_HEX_1 = "0000110" and s_HEX_2 = "0101011")
            report "Scenario " & integer'image(n) & " failed: Displays showing wrong message in 'S_WAIT_PASSWORD' state"
                severity error;
            if not (s_HEX_1 = "0000110" and s_HEX_2 = "0101011") then isCorrect := false; end if;
            wait for 1 ns;
        end procedure;

        procedure check_wrong is
        begin
            for i in 1 to 4 loop --red blink check
                if s_RED_LED = '0' then saw0 := true; end if;
                if s_RED_LED = '1' then saw1 := true; end if;
                if s_GREEN_LED = '1' then sawerr := true; end if;
                wait until rising_edge(s_clk);
            end loop;
            assert (saw0 = true and saw1 = true and sawerr = false)
                report "Scenario " & integer'image(n) & " failed: Red LED not blinking or Green LED active"
                severity error;
            if not (saw0 = true and saw1 = true and sawerr = false) then isCorrect := false; end if;
            assert (s_HEX_1 = "0000110" and s_HEX_2 = "0000110")
                report "Scenario " & integer'image(n) & " failed: Displays showing wrong message in 'S_WRONG_PASSWORD' state"
                severity error;
            if not (s_HEX_1 = "0000110" and s_HEX_2 = "0000110") then isCorrect := false; end if;
            wait for 1 ns;
        end procedure;

        procedure check_stop is
        begin
            for i in 1 to 4 loop
                if s_RED_LED = '0' then saw0 := true; end if;
                if s_RED_LED = '1' then saw1 := true; end if;
                if s_GREEN_LED = '1' then sawerr := true; end if;
                wait until rising_edge(s_clk);
            end loop;
            assert (saw0 = true and saw1 = true and sawerr = false)
                report "Scenario " & integer'image(n) & " failed: Red LED not blinking or Green LED active"
                severity error;
            if not (saw0 = true and saw1 = true and sawerr = false) then isCorrect := false; end if;
            assert (s_HEX_1 = "0010010" and s_HEX_2 = "0001100")
                report "Scenario " & integer'image(n) & " failed: Displays showing wrong message in 'S_STOP' state"
                severity error;
            if not (s_HEX_1 = "0010010" and s_HEX_2 = "0001100") then isCorrect := false; end if;
            wait for 1 ns;
        end procedure;

        procedure restore is --used to restore reset and sensors default values
        begin
            s_reset_n <= '1';
            s_front_sensor <= '0';
            s_back_sensor <= '0';
            wait for CLK_PERIOD * 2;
        end procedure;

    begin
        -- make so that subsequent input changes happen slightly away from the clock edge
        s_reset_n <= '0';
        wait for CLK_PERIOD * 2 + 2 ns;
        s_reset_n <= '1';
        wait for CLK_PERIOD * 2;

        --Scenario 1: "Normal Entry"
        report "Checking Scenario 1: Normal Entry" severity note;
        n := 1; -- will need this later for printing the scenario number
        s_front_sensor <= '1';
        s_password_1 <= "01";
        s_password_2 <= "10";
        wait for CLK_PERIOD * 12;
        --LED and display outputs verification (right password state)
        check_right;
        -- car moved on to back, no second car coming
        wait for 1 ns; -- to step away from the edge
        s_front_sensor <= '0';
        s_back_sensor <= '1';
        wait for CLK_PERIOD * 3;
        -- idle state check
        check_idle;
        --message if the testbench went well + resetting the flags used for blinking checks for future scenarios
        if (isCorrect = true) then
            report "Scenario 1 executed correctly." severity note;
        end if;
        sawreset;
        restore;
        isCorrect := true;


        --Scenario 2: "Wrong Password"
        report "Checking Scenario 2: Wrong Password" severity note;
        n := 2;
        s_front_sensor <= '1';
        s_password_1 <= "11"; --wrong password
        s_password_2 <= "10";
        wait for CLK_PERIOD * 12;
        --LED and display outputs verification 
        check_wrong;
        sawreset;
        wait for 1 ns;
        wait for CLK_PERIOD * 5; --takes 4 cycles to reset to wait password state
        -- Now input correct password
        s_password_1 <= "01";
        s_password_2 <= "10";
        wait for CLK_PERIOD * 12;
        -- Verifying correct state (Green LED, "GO" display)
        check_right;
        --message if the testbench went well + resetting the flags used for blinking checks for future scenarios
        if (isCorrect = true) then
            report "Scenario 2 executed correctly." severity note;
        end if;
        sawreset;
        restore;
        isCorrect := true;


        --Scenario 3: "Multiple Cars"
        report "Checking Scenario 3: Multiple Cars" severity note;
        n := 3;
        -- first car inputs the correct password
        s_front_sensor <= '1';
        s_password_1 <= "01";
        s_password_2 <= "10";
        wait for CLK_PERIOD * 12;
        check_right;
        sawreset;
        -- car moved on to back but before that another car arrives to the front sensor
        wait for 1 ns; -- to step away from the edge
        s_front_sensor <= '1';
        s_back_sensor <= '1';
        wait for CLK_PERIOD * 3;
        -- stop state check
        check_stop;
        sawreset;
        -- back sensor = 0, transition to S_WAIT_PASSWORD
        s_back_sensor <= '0';
        wait for CLK_PERIOD * 2;
        check_wait;
        --now second car inputs the correct password + correct state verification
        s_password_1 <= "01";
        s_password_2 <= "10";
        wait for CLK_PERIOD * 12;
        check_right;
        --second car passes and idle state verification
        s_front_sensor <= '0';
        s_back_sensor <= '1';
        wait for CLK_PERIOD * 2;
        check_idle;
        --message if the testbench went well + resetting the flags used for blinking checks for future scenarios
        if (isCorrect = true) then
            report "Scenario 3 executed correctly." severity note;
        end if;
        sawreset;
        restore;
        isCorrect := true;


        --Scenario 4: "Reset"
        report "Checking Scenario 4: Reset" severity note;
        n := 4;
        
        -- Testing reset S_WAIT_PASSWORD_STATE
        s_front_sensor <= '1';
        wait for CLK_PERIOD * 2;
        check_wait;

        s_reset_n <= '0';
        wait for 3 ns;

        assert (s_RED_LED = '0' and s_GREEN_LED = '0')
            report "Scenario 4, S_WAIT_PASSWORD_STATE failed: LED is active during idle"
            severity error;
        if not (s_RED_LED = '0' and s_GREEN_LED = '0') then isCorrect := false; end if;
        assert (s_HEX_1 = "1111111" and s_HEX_2 = "1111111")
            report "Scenario 4, S_WAIT_PASSWORD_STATE failed: displays active during idle"
            severity error;
        if not (s_HEX_1 = "1111111" and s_HEX_2 = "1111111") then isCorrect := false; end if;

        restore;

        -- Testing S_WRONG_PASSWORD
        s_front_sensor <= '1';
        s_password_1 <= "01"; --wrong password
        s_password_2 <= "11";
        wait for CLK_PERIOD * 12;
        check_wrong;
        sawreset;
        
        s_reset_n <= '0';
        wait for 3 ns;

        assert (s_RED_LED = '0' and s_GREEN_LED = '0')
            report "Scenario 4, S_WRONG_PASSWORD_STATE failed: LED is active during idle"
            severity error;
        if not (s_RED_LED = '0' and s_GREEN_LED = '0') then isCorrect := false; end if;
        assert (s_HEX_1 = "1111111" and s_HEX_2 = "1111111")
            report "Scenario 4, S_WRONG_PASSWORD_STATE failed: displays active during idle"
            severity error;
        if not (s_HEX_1 = "1111111" and s_HEX_2 = "1111111") then isCorrect := false; end if;

        restore;

        -- Testing S_RIGHT_PASSWORD
        s_front_sensor <= '1';
        s_password_1 <= "01";
        s_password_2 <= "10";
        wait for CLK_PERIOD * 12;
        check_right;
        sawreset;
        
        s_reset_n <= '0';
        wait for 3 ns;

        assert (s_RED_LED = '0' and s_GREEN_LED = '0')
            report "Scenario 4, S_RIGHT_PASSWORD state failed: LED is active during idle"
            severity error;
        if not (s_RED_LED = '0' and s_GREEN_LED = '0') then isCorrect := false; end if;
        assert (s_HEX_1 = "1111111" and s_HEX_2 = "1111111")
            report "Scenario 4, S_RIGHT_PASSWORD state failed: displays active during idle"
            severity error;
        if not (s_HEX_1 = "1111111" and s_HEX_2 = "1111111") then isCorrect := false; end if;

        restore;

        --Testing S_STOP
        s_front_sensor <= '1';
        s_password_1 <= "01";
        s_password_2 <= "10";
        wait for CLK_PERIOD * 12;

        wait for 1 ns; -- to step away from the edge
        s_front_sensor <= '1';
        s_back_sensor <= '1';
        wait for CLK_PERIOD * 3;
        check_stop;
        sawreset;

        s_reset_n <= '0';
        wait for 3 ns;

        assert (s_RED_LED = '0' and s_GREEN_LED = '0')
            report "Scenario 4, S_STOP state failed: LED is active during idle"
            severity error;
        if not (s_RED_LED = '0' and s_GREEN_LED = '0') then isCorrect := false; end if;
        assert (s_HEX_1 = "1111111" and s_HEX_2 = "1111111")
            report "Scenario 4, S_STOP state failed: displays active during idle"
            severity error;
        if not (s_HEX_1 = "1111111" and s_HEX_2 = "1111111") then isCorrect := false; end if;

        restore;
        
        --message if the testbench went well + resetting the flags used for blinking checks for future scenarios
        if (isCorrect = true) then
            report "Scenario 4 executed correctly." severity note;
        end if;
        sawreset;
        restore;
        isCorrect := true;

        wait;
    end process;    
end architecture;
