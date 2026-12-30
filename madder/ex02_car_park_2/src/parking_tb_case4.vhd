-- ===========================================================================================================
-- Testbench - Scenario 4
-- ===========================================================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity parking_tb_case4 is
end entity;

architecture sim of parking_tb_case4 is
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
        report ">>>>> SCENARIO 4: reset <<<<<";
        nRst <= '0';
        wait for 200 ns;
        nRst <= '1';
        wait for 200 ns;

        -- Part 1: 3 cars (1 Gin2, 1 Gin1, 1 Gin2)
        report ">>>>> SCENARIO 4: Part 1 <<<<<";
        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin2 = '1'
            report "Part 1: Barrier not opened for car entering from Gin2"
            severity error;
        sensor_back_Gin2 <= '1';
        wait for 1 us;
        sensor_front_Gin2 <= '0';
        wait for 1 us;
        sensor_back_Gin2 <= '0';
        wait for 17 us;

        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1'
            report "Part 1: Barrier not opened for car entering from Gin1"
            severity error;
        sensor_back_Gin1 <= '1';
        wait for 1 us;
        sensor_front_Gin1 <= '0';
        wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 23 us;

        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin2 = '1'
            report "Part 1: Barrier not opened for car entering from Gin2"
            severity error;
        sensor_back_Gin2 <= '1';
        wait for 1 us;
        sensor_front_Gin2 <= '0';
        wait for 1 us;
        sensor_back_Gin2 <= '0';
        wait for 25 us;

        -- Part 2: wrong-direction entry at Gout2
        report ">>>>> SCENARIO 4: Part 2 <<<<<";
        wait for 11 us;
        sensor_front_Gout2 <= '1';
        wait for 0.5 us;
        sensor_front_Gout2 <= '0';
        wait for 0.5 us;
        assert barrier_Gout2 = '0'
            report "Part 2: Barrier at Gout2 should NOT open for wrong-direction entry"
            severity warning;
        assert payment_accepted = '0'
            report "Part 2: Payment at Gout2 should not be accepted"
            severity warning;
        sensor_back_Gout2 <= '0';
        wait for 20 us;

        -- Part 3: 4 cars alternating
        report ">>>>> SCENARIO 4: Part 3 <<<<<";
        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin2 = '1' report "Part 3: Gin2 barrier not opened" severity error;
        sensor_back_Gin2 <= '1'; wait for 1 us;
        sensor_front_Gin2 <= '0'; wait for 1 us;
        sensor_back_Gin2 <= '0';
        wait for 15 us;

        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1' report "Part 3: Gin1 barrier not opened" severity error;
        sensor_back_Gin1 <= '1'; wait for 1 us;
        sensor_front_Gin1 <= '0'; wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 25 us;

        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1' report "Part 3: Gin1 barrier not opened" severity error;
        sensor_back_Gin1 <= '1'; wait for 1 us;
        sensor_front_Gin1 <= '0'; wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 12 us;

        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin2 = '1' report "Part 3: Gin2 barrier not opened" severity error;
        sensor_back_Gin2 <= '1'; wait for 1 us;
        sensor_front_Gin2 <= '0'; wait for 1 us;
        sensor_back_Gin2 <= '0';
        wait for 30 us;

        -- Part 4: 2 exits
        report ">>>>> SCENARIO 4: Part 4 <<<<<";
        sensor_front_Gout1 <= '1';
        wait for 5 us;
        assert payment_request = '1'
            report "Part 4: Payment request not signaled for car exiting Gate 1"
            severity warning;
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 5 us;
        assert barrier_Gout1 = '1'
            report "Part 4: Barrier not opened for car exiting Gate 1"
            severity error;
        assert payment_accepted = '1'
            report "Part 4: Payment not accepted for car exiting Gate 1"
            severity warning;
        sensor_back_Gout1 <= '1'; wait for 1 us;
        sensor_front_Gout1 <= '0'; wait for 1 us;
        sensor_back_Gout1 <= '0';
        wait for 9 us;

        sensor_front_Gout2 <= '1';
        wait for 5 us;
        assert payment_request = '1'
            report "Part 4: Payment request not signaled for car exiting Gate 2"
            severity warning;
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 5 us;
        assert barrier_Gout2 = '1'
            report "Part 4: Barrier not opened for car exiting Gate 2"
            severity error;
        assert payment_accepted = '1'
            report "Part 4: Payment not accepted for car exiting Gate 2"
            severity warning;
        sensor_back_Gout2 <= '1'; wait for 1 us;
        sensor_front_Gout2 <= '0'; wait for 1 us;
        sensor_back_Gout2 <= '0';
        wait for 19 us;

        -- Part 5: fill lot, then reject
        report ">>>>> SCENARIO 4: Part 5 <<<<<";
        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1'
            report "Part 5: Barrier should open for 6th car entering from Gin1"
            severity error;
        sensor_back_Gin1 <= '1'; wait for 1 us;
        sensor_front_Gin1 <= '0'; wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 20 us;

        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin2 = '1'
            report "Part 5: Barrier should open for 7th car entering from Gin2"
            severity error;
        sensor_back_Gin2 <= '1'; wait for 1 us;
        sensor_front_Gin2 <= '0'; wait for 1 us;
        sensor_back_Gin2 <= '0';
        wait for 10 us;

        sensor_front_Gin2 <= '1';
        assert Red_Light = '1'
            report "Part 5: Red light should be ON when parking is full"
            severity warning;
        assert Green_Light = '0'
            report "Part 5: Green light should be OFF when parking is full"
            severity warning;
        wait for 10 us;
        assert barrier_Gin2 = '0'
            report "Part 5: Barrier at Gin2 should NOT open when parking is full"
            severity warning;
        sensor_back_Gin2 <= '1';
        wait for 0.1 us;
        sensor_back_Gin2 <= '0';
        assert Red_Light = '1'
            report "Part 5: Red light should remain ON"
            severity warning;
        wait for 30 us;

        report ">>>>> SCENARIO 4: Final checks <<<<<";
        assert Green_Light = '0' report "Green light should be OFF (parking full)" severity warning;
        assert Red_Light   = '1' report "Red light should be ON (parking full)"   severity warning;
        assert barrier_Gin1  = '0' report "Barrier Gin1 should be closed"  severity warning;
        assert barrier_Gin2  = '0' report "Barrier Gin2 should be closed"  severity warning;
        assert barrier_Gout1 = '0' report "Barrier Gout1 should be closed" severity warning;
        assert barrier_Gout2 = '0' report "Barrier Gout2 should be closed" severity warning;

        report ">>>>> SCENARIO 4: DONE <<<<<";
        sim_done <= true;
        wait;
    end process;

end architecture;