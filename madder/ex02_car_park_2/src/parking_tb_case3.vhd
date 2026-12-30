-- ===========================================================================================================
-- Testbench - Scenario 3
-- ===========================================================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity parking_tb_case3 is
end entity;

architecture sim of parking_tb_case3 is
    constant CLOCK_FREQUENCY    : integer := 100e6;
    constant CLOCK_PERIOD       : time := 1000 ms / CLOCK_FREQUENCY;
    signal sim_done : boolean := false;

    signal Clk                  : std_logic := '0';
    signal nRst                 : std_logic := '1';
    signal payment_done         : std_logic := '0';
    signal sensor_front_Gin1    : std_logic := '0';
    signal sensor_back_Gin1     : std_logic := '0';
    signal sensor_front_Gin2    : std_logic := '0';
    signal sensor_back_Gin2     : std_logic := '0';
    signal sensor_front_Gout1   : std_logic := '0';
    signal sensor_back_Gout1    : std_logic := '0';
    signal sensor_front_Gout2   : std_logic := '0';
    signal sensor_back_Gout2    : std_logic := '0';
    signal payment_accepted     : std_logic;
    signal payment_request      : std_logic := '0';
    signal barrier_Gin1         : std_logic;
    signal barrier_Gin2         : std_logic;
    signal barrier_Gout1        : std_logic;
    signal barrier_Gout2        : std_logic;
    signal Green_Light          : std_logic;
    signal Red_Light            : std_logic;
    signal display              : std_logic_vector(6 downto 0);

begin
    Clk <= not Clk after CLOCK_PERIOD / 2 when not sim_done else '0';

    dut : entity work.Parking_Controller(Behavioral)
        port map (
            clk               => Clk,
            nrst              => nRst,
            payment_done      => payment_done,
            sensor_A_Gin1     => sensor_front_Gin1,
            sensor_B_Gin1     => sensor_back_Gin1,
            sensor_A_Gin2     => sensor_front_Gin2,
            sensor_B_Gin2     => sensor_back_Gin2,
            sensor_A_Gout1    => sensor_front_Gout1,
            sensor_B_Gout1    => sensor_back_Gout1,
            sensor_A_Gout2    => sensor_front_Gout2,
            sensor_B_Gout2    => sensor_back_Gout2,
            payment_accepted  => payment_accepted,
            payment_request   => payment_request,
            barrier_Gin1      => barrier_Gin1,
            barrier_Gin2      => barrier_Gin2,
            barrier_Gout1     => barrier_Gout1,
            barrier_Gout2     => barrier_Gout2,
            Green_Light       => Green_Light,
            Red_Light         => Red_Light,
            display           => display
        );

    stim_proc : process
    begin
        report ">>>>> SCENARIO 3: reset <<<<<";
        nRst <= '0';
        wait for 200 ns;
        nRst <= '1';
        wait for 200 ns;

        -- Part 1: simultaneous entry
        report ">>>>> SCENARIO 3: Part 1 <<<<<";
        sensor_front_Gin1 <= '1';
        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1'
            report "Part 1: Barrier not opened for car entering from Gin1"
            severity error;
        assert barrier_Gin2 = '1'
            report "Part 1: Barrier not opened for car entering from Gin2"
            severity error;
        sensor_back_Gin1 <= '1';
        sensor_back_Gin2 <= '1';
        wait for 1 us;
        sensor_front_Gin1 <= '0';
        sensor_front_Gin2 <= '0';
        wait for 1 us;
        sensor_back_Gin1 <= '0';
        sensor_back_Gin2 <= '0';
        wait for 23 us;

        -- Part 2: car reverses out at Gin1 (must not increment)
        report ">>>>> SCENARIO 3: Part 2 <<<<<";
        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1'
            report "Part 2: Barrier at Gin1 should open for approaching car"
            severity warning;
        sensor_back_Gin1 <= '1';
        wait for 10 us;
        assert barrier_Gin1 = '1'
            report "Part 2: Barrier at Gin1 should remain open while car between sensors"
            severity warning;
        sensor_back_Gin1 <= '0';
        wait for 1 us;
        sensor_front_Gin1 <= '0';
        wait for 5 us;
        assert barrier_Gin1 = '0'
            report "Part 2: Barrier at Gin1 should close after car reverses out"
            severity warning;
        wait for 16 us;

        -- Part 3: two exits sequentially
        report ">>>>> SCENARIO 3: Part 3 <<<<<";
        sensor_front_Gout1 <= '1';
        wait for 5 us;
        assert payment_request = '1'
            report "Part 3: Payment request should be high before payment (tb bug)"
            severity warning;
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 5 us;
        assert barrier_Gout1 = '1'
            report "Part 3: Barrier not opened for car exiting from Gout1"
            severity error;
        assert payment_accepted = '1'
            report "Part 3: Payment not accepted for car exiting from Gout1"
            severity warning;
        sensor_back_Gout1 <= '1';
        wait for 1 us;
        sensor_front_Gout1 <= '0';
        wait for 1 us;
        sensor_back_Gout1 <= '0';
        wait for 12 us;

        sensor_front_Gout2 <= '1';
        wait for 2 us;
        assert payment_request = '1'
            report "Part 3: Payment request should be high before payment (tb bug)"
            severity warning;
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 5 us;
        assert barrier_Gout2 = '1'
            report "Part 3: Barrier not opened for car exiting from Gout2"
            severity error;
        assert payment_accepted = '1'
            report "Part 3: Payment not accepted for car exiting from Gout2"
            severity warning;
        sensor_back_Gout2 <= '1';
        wait for 1 us;
        sensor_front_Gout2 <= '0';
        wait for 1 us;
        sensor_back_Gout2 <= '0';
        wait for 12 us;

        -- Part 4: 5 cars enter (3 Gin1, 2 Gin2)
        report ">>>>> SCENARIO 3: Part 4 <<<<<";
        for i in 1 to 3 loop
            sensor_front_Gin1 <= '1';
            wait for 5 us;
            assert barrier_Gin1 = '1'
                report "Part 4: Barrier not opened for car entering from Gin1"
                severity error;
            sensor_back_Gin1 <= '1';
            wait for 1 us;
            sensor_front_Gin1 <= '0';
            wait for 1 us;
            sensor_back_Gin1 <= '0';
            if i = 1 then
                wait for 18 us;
            elsif i = 2 then
                wait for 15 us;
            elsif i = 3 then
                wait for 26 us;
            end if;
        end loop;

        for i in 1 to 2 loop
            sensor_front_Gin2 <= '1';
            wait for 5 us;
            assert barrier_Gin2 = '1'
                report "Part 4: Barrier not opened for car entering from Gin2"
                severity error;
            sensor_back_Gin2 <= '1';
            wait for 1 us;
            sensor_front_Gin2 <= '0';
            wait for 1 us;
            sensor_back_Gin2 <= '0';
            if i = 1 then
                wait for 7 us;
            else
                wait for 14 us;
            end if;
        end loop;

        -- Part 5: 2 more cars enter from Gin2
        report ">>>>> SCENARIO 3: Part 5 <<<<<";
        for i in 1 to 2 loop
            sensor_front_Gin2 <= '1';
            wait for 5 us;
            assert barrier_Gin2 = '1'
                report "Part 5: Barrier not opened for car entering from Gin2"
                severity error;
            sensor_back_Gin2 <= '1';
            wait for 1 us;
            sensor_front_Gin2 <= '0';
            wait for 1 us;
            sensor_back_Gin2 <= '0';
            if i = 1 then
                wait for 33 us;
            else
                wait for 12 us;
            end if;
        end loop;

        report ">>>>> SCENARIO 3: Final checks <<<<<";
        assert Green_Light = '0'
            report "Green light should be OFF (spots not available)"
            severity warning;
        assert Red_Light = '1'
            report "Red light should be ON (spots not available)"
            severity warning;
        assert barrier_Gin1  = '0' report "Barrier Gin1 should be closed"  severity warning;
        assert barrier_Gin2  = '0' report "Barrier Gin2 should be closed"  severity warning;
        assert barrier_Gout1 = '0' report "Barrier Gout1 should be closed" severity warning;
        assert barrier_Gout2 = '0' report "Barrier Gout2 should be closed" severity warning;

        report ">>>>> SCENARIO 3: DONE <<<<<";
        sim_done <= true;
        wait;
    end process;

end architecture;