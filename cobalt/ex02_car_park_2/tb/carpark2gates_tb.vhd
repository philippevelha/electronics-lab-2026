library ieee;
use ieee.std_logic_1164.all;

entity carpark2gates_tb is
end entity carpark2gates_tb;

architecture test of carpark2gates_tb is
    -- Inputs
    signal clk            : std_logic := '0';
    signal nrst           : std_logic := '0';
    signal sensor_A_Gin1  : std_logic := '0';
    signal sensor_B_Gin1  : std_logic := '0';
    signal sensor_A_Gin2  : std_logic := '0';
    signal sensor_B_Gin2  : std_logic := '0';
    signal sensor_A_Gout1 : std_logic := '0';
    signal sensor_B_Gout1 : std_logic := '0';
    signal sensor_A_Gout2 : std_logic := '0';
    signal sensor_B_Gout2 : std_logic := '0';
    signal payment_done   : std_logic := '0';

    -- Outputs
    signal payment_accepted : std_logic;
    signal payment_request  : std_logic;
    signal barrier_Gin1     : std_logic;
    signal barrier_Gin2     : std_logic;
    signal barrier_Gout1    : std_logic;
    signal barrier_Gout2    : std_logic;
    signal Green_Light      : std_logic;
    signal Red_Light        : std_logic;
    signal display          : std_logic_vector(6 downto 0);

    signal finished : boolean := false; -- stops the clock at the end
begin
    -- Clock with a period of 10 ns
    clk <= not clk after 5 ns when not finished else '0';

    DUT : entity work.Parking_Controller
        port map (
            clk              => clk,
            nrst             => nrst,
            sensor_A_Gin1    => sensor_A_Gin1,
            sensor_B_Gin1    => sensor_B_Gin1,
            sensor_A_Gin2    => sensor_A_Gin2,
            sensor_B_Gin2    => sensor_B_Gin2,
            sensor_A_Gout1   => sensor_A_Gout1,
            sensor_B_Gout1   => sensor_B_Gout1,
            sensor_A_Gout2   => sensor_A_Gout2,
            sensor_B_Gout2   => sensor_B_Gout2,
            payment_done     => payment_done,
            payment_accepted => payment_accepted,
            payment_request  => payment_request,
            barrier_Gin1     => barrier_Gin1,
            barrier_Gin2     => barrier_Gin2,
            barrier_Gout1    => barrier_Gout1,
            barrier_Gout2    => barrier_Gout2,
            Green_Light      => Green_Light,
            Red_Light        => Red_Light,
            display          => display
        );

    stimulus : process
        variable errors : integer := 0;

        -- If ok is false, print the message and count one error
        procedure check(ok : boolean; message : string) is
        begin
            if not ok then
                report message severity error;
                errors := errors + 1;
            end if;
        end procedure;
    begin
        -- Reset
        nrst <= '0';
        wait for 42 ns; -- 42 so the inputs never change on a clock edge
        nrst <= '1';
        wait for 50 ns;
        check(display = "0001111", "Reset: display should show 7");
        check(Green_Light = '1' and Red_Light = '0', "Reset: only green light should be on");

        -- Scenario 1: one car enters from Gin1
        report "Scenario 1: one car enters from Gin1";
        sensor_A_Gin1 <= '1';   -- car in front of the barrier
        wait for 50 ns;
        check(barrier_Gin1 = '1', "Scenario 1: Gin1 should open");
        sensor_B_Gin1 <= '1';   -- car under the barrier
        wait for 50 ns;
        sensor_A_Gin1 <= '0';   -- car almost inside
        wait for 50 ns;
        sensor_B_Gin1 <= '0';   -- car inside
        wait for 50 ns;
        check(barrier_Gin1 = '0', "Scenario 1: Gin1 should close");
        check(display = "0100000", "Scenario 1: display should show 6");

        -- Scenario 2: two cars enter at the same time
        report "Scenario 2: two cars enter at the same time";
        sensor_A_Gin1 <= '1';
        sensor_A_Gin2 <= '1';
        wait for 50 ns;
        check(barrier_Gin1 = '1', "Scenario 2: Gin1 should open");
        check(barrier_Gin2 = '1', "Scenario 2: Gin2 should open");
        sensor_B_Gin1 <= '1';
        sensor_B_Gin2 <= '1';
        wait for 50 ns;
        sensor_A_Gin1 <= '0';
        sensor_A_Gin2 <= '0';
        wait for 50 ns;
        sensor_B_Gin1 <= '0';
        sensor_B_Gin2 <= '0';
        wait for 50 ns;
        check(display = "1001100", "Scenario 2: display should show 4");

        -- Scenario 3: a car goes under Gin2 but then reverses out
        report "Scenario 3: a car reverses out of Gin2";
        sensor_A_Gin2 <= '1';
        wait for 50 ns;
        sensor_B_Gin2 <= '1';
        wait for 50 ns;
        sensor_B_Gin2 <= '0';
        wait for 50 ns;
        sensor_A_Gin2 <= '0';
        wait for 50 ns;
        check(barrier_Gin2 = '0', "Scenario 3: Gin2 should close");
        check(display = "1001100", "Scenario 3: display should still show 4");

        -- Scenario 4: a car pays and leaves from Gout1
        report "Scenario 4: a car pays and leaves from Gout1";
        sensor_A_Gout1 <= '1';
        wait for 50 ns;
        check(payment_request = '1', "Scenario 4: payment should be requested");
        check(barrier_Gout1 = '0', "Scenario 4: Gout1 opened before the payment");
        payment_done <= '1';
        wait for 20 ns;
        payment_done <= '0';
        wait for 50 ns;
        check(payment_accepted = '1', "Scenario 4: payment should be accepted");
        check(barrier_Gout1 = '1', "Scenario 4: Gout1 should open after the payment");
        sensor_B_Gout1 <= '1';
        wait for 50 ns;
        sensor_A_Gout1 <= '0';
        wait for 50 ns;
        sensor_B_Gout1 <= '0';
        wait for 50 ns;
        check(barrier_Gout1 = '0', "Scenario 4: Gout1 should close");
        check(display = "0100100", "Scenario 4: display should show 5");

        -- Scenario 5: five cars enter from Gin1, then the car park is full
        report "Scenario 5: the car park gets full";
        for i in 1 to 5 loop
            sensor_A_Gin1 <= '1';
            wait for 50 ns;
            check(barrier_Gin1 = '1', "Scenario 5: Gin1 should open");
            sensor_B_Gin1 <= '1';
            wait for 50 ns;
            sensor_A_Gin1 <= '0';
            wait for 50 ns;
            sensor_B_Gin1 <= '0';
            wait for 50 ns;
        end loop;
        check(display = "0000001", "Scenario 5: display should show 0");
        check(Green_Light = '0' and Red_Light = '1', "Scenario 5: only red light should be on");

        -- One more car tries to enter from each gate
        sensor_A_Gin1 <= '1';
        sensor_A_Gin2 <= '1';
        wait for 50 ns;
        check(barrier_Gin1 = '0', "Scenario 5: Gin1 opened but the car park is full");
        check(barrier_Gin2 = '0', "Scenario 5: Gin2 opened but the car park is full");
        sensor_A_Gin1 <= '0';
        sensor_A_Gin2 <= '0';
        wait for 50 ns;

        -- Scenario 6: a car pays and leaves from Gout2, so one spot is free again
        report "Scenario 6: a car pays and leaves from Gout2";
        sensor_A_Gout2 <= '1';
        wait for 50 ns;
        check(payment_request = '1', "Scenario 6: payment should be requested");
        check(barrier_Gout2 = '0', "Scenario 6: Gout2 opened before the payment");
        payment_done <= '1';
        wait for 20 ns;
        payment_done <= '0';
        wait for 50 ns;
        check(barrier_Gout2 = '1', "Scenario 6: Gout2 should open after the payment");
        sensor_B_Gout2 <= '1';
        wait for 50 ns;
        sensor_A_Gout2 <= '0';
        wait for 50 ns;
        sensor_B_Gout2 <= '0';
        wait for 50 ns;
        check(barrier_Gout2 = '0', "Scenario 6: Gout2 should close");
        check(display = "1001111", "Scenario 6: display should show 1");
        check(Green_Light = '1' and Red_Light = '0', "Scenario 6: only green light should be on");

        -- Scenario 7: only one spot left and two cars arrive together
        report "Scenario 7: two cars want the last spot";
        sensor_A_Gin1 <= '1';
        sensor_A_Gin2 <= '1';
        wait for 50 ns;
        check(barrier_Gin1 = '1', "Scenario 7: Gin1 should open");
        check(barrier_Gin2 = '0', "Scenario 7: Gin2 should stay closed, Gin1 goes first");
        sensor_A_Gin2 <= '0';   -- the second car gives up
        sensor_B_Gin1 <= '1';
        wait for 50 ns;
        sensor_A_Gin1 <= '0';
        wait for 50 ns;
        sensor_B_Gin1 <= '0';
        wait for 50 ns;
        check(display = "0000001", "Scenario 7: display should show 0");

        -- Scenario 8: two cars leave at the same time
        report "Scenario 8: two cars leave at the same time";
        sensor_A_Gout1 <= '1';
        sensor_A_Gout2 <= '1';
        wait for 50 ns;
        payment_done <= '1';    -- there is only one payment input for both gates
        wait for 20 ns;
        payment_done <= '0';
        wait for 50 ns;
        check(barrier_Gout1 = '1', "Scenario 8: Gout1 should open");
        check(barrier_Gout2 = '1', "Scenario 8: Gout2 should open");
        sensor_B_Gout1 <= '1';
        sensor_B_Gout2 <= '1';
        wait for 50 ns;
        sensor_A_Gout1 <= '0';
        sensor_A_Gout2 <= '0';
        wait for 50 ns;
        sensor_B_Gout1 <= '0';
        sensor_B_Gout2 <= '0';
        wait for 50 ns;
        check(display = "0010010", "Scenario 8: display should show 2");

        -- Scenario 9: reset with cars inside, then nobody can leave
        report "Scenario 9: reset, then a car tries to leave the empty car park";
        nrst <= '0';
        wait for 1 ns;          -- no clock edge here, the reset is asynchronous
        check(display = "0001111", "Scenario 9: display should show 7 after the reset");
        wait for 19 ns;
        nrst <= '1';
        wait for 50 ns;
        sensor_A_Gout1 <= '1';
        sensor_A_Gout2 <= '1';
        wait for 50 ns;
        check(payment_request = '0', "Scenario 9: payment requested but the car park is empty");
        payment_done <= '1';
        wait for 20 ns;
        payment_done <= '0';
        wait for 50 ns;
        check(barrier_Gout1 = '0', "Scenario 9: Gout1 opened but the car park is empty");
        check(barrier_Gout2 = '0', "Scenario 9: Gout2 opened but the car park is empty");
        sensor_A_Gout1 <= '0';
        sensor_A_Gout2 <= '0';
        wait for 50 ns;
        check(display = "0001111", "Scenario 9: display should still show 7");

        -- Result
        if errors = 0 then
            report "ALL SCENARIOS PASSED";
        else
            report "FAILED, number of errors: " & integer'image(errors);
        end if;

        finished <= true;
        wait;
    end process;
end architecture test;
