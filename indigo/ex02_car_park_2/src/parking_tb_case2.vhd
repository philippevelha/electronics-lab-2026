-- =================================================================================
-- UNIVERSITY OF TRENTO - DISI Department
-- Digital Electronics Laboratory Practice
-- 
-- Testbench in VHDL for the parking lot controller - Scenario 4
-- IMPORTANT:
-- -> Make sure to replace "MODULE_NAME" and "architecture_name" with the actual names
-- -> Make sure the DUT entity ports match the port map connections below
-- -> The payment terminal happens at the exit gates (Gout1, Gout2)
-- -> This testbench assumes a parking lot capacity of 7 cars
--
-- Description of the test cases:
-- 1) Three cars enter: one from Gin1 and two from Gin2.
-- 2) A car tries to enter from exit gate Gout2 (wrong direction).
-- 3) Four cars enter: alternating between gates with varying delays.
-- 4) Two cars exit normally with payment done (first from Gout1, then from Gout2).
-- 5) Two cars enter consecutively from Gin1 and a third one tries to enter when the parking lot is full.
-- =================================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity parking_tb_case2 is
end entity;

architecture sim of parking_tb_case2 is
    constant CLOCK_FREQUENCY    : integer := 100e6;
    constant CLOCK_PERIOD       : time := 1000 ms / CLOCK_FREQUENCY;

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

    signal payment_request      : std_logic;
    signal payment_accepted     : std_logic;
    signal barrier_Gin1         : std_logic;
    signal barrier_Gin2         : std_logic;
    signal barrier_Gout1        : std_logic;
    signal barrier_Gout2        : std_logic;
    signal Green_Light          : std_logic;
    signal Red_Light            : std_logic;
    signal display              : std_logic_vector(6 downto 0);

begin

    Clk <= not Clk after CLOCK_PERIOD / 2;

    dut : entity work.Parking_Controller(Behavioral)
        port map (
            clk => Clk,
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
            payment_request   => payment_request,
            payment_accepted  => payment_accepted,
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
        report ">>>>> SCENARIO 2: reset <<<<<";
        nRst <= '0';
        wait for 200 ns;
        nRst <= '1';
        wait for 200 ns;

        -- 1) Car arrives at Gin2, back sensor never activates
        report ">>>>> SCENARIO 2: Part 1 <<<<<";
        sensor_front_Gin2 <= '1';
        wait for 10 us;
        sensor_front_Gin2 <= '0';
        wait for 3 us;
        assert barrier_Gin2 = '0' report "Part 1: Barrier from Gin2 should remain closed as car did not enter" severity warning;
        wait for 17 us;

        -- 2) Two cars enter from Gin2 and Gin1 sequentially
        report ">>>>> SCENARIO 2: Part 2 <<<<<";
        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin2 = '1' report "Part 2: Barrier not opened for car entering from Gin2" severity error;
        sensor_back_Gin2 <= '1';
        wait for 1 us;
        sensor_front_Gin2 <= '0';
        wait for 1 us;
        sensor_back_Gin2 <= '0';
        wait for 7 us;

        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1' report "Part 2: Barrier not opened for car entering from Gin1" severity error;
        sensor_back_Gin1 <= '1';
        wait for 1 us;
        sensor_front_Gin1 <= '0';
        wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 35 us;

        -- 3) One car tries to leave from input gate, then exits properly from Gout2
        report ">>>>> SCENARIO 2: Part 3 <<<<<";
        sensor_back_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '0' report "Part 3: Barrier of Gin1 should remain closed as this is an input gate" severity warning;
        sensor_back_Gin1 <= '0';

        sensor_front_Gout2 <= '1';
        wait for 2 us;
        wait for 0.1 us;
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 5 us;
        assert barrier_Gout2 = '1' report "Part 3: Barrier not opened for car exiting from Gout2" severity error;
        assert payment_accepted = '1' report "Part 3: Payment not accepted for car exiting from Gout2" severity warning;
        sensor_back_Gout2 <= '1';
        wait for 1 us;
        sensor_front_Gout2 <= '0';
        wait for 1 us;
        sensor_back_Gout2 <= '0';
        wait for 13 us;

        -- 4) Three cars enter sequentially: two from Gin1 and one from Gin2
        report ">>>>> SCENARIO 2: Part 4 <<<<<";
        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1' report "Part 4: Barrier not opened for car entering from Gin1" severity error;
        sensor_back_Gin1 <= '1';
        wait for 1 us;
        sensor_front_Gin1 <= '0';
        wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 16 us;

        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin2 = '1' report "Part 4: Barrier not opened for car entering from Gin2" severity error;
        sensor_back_Gin2 <= '1';
        wait for 1 us;
        sensor_front_Gin2 <= '0';
        wait for 1 us;
        sensor_back_Gin2 <= '0';
        wait for 17 us;

        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1' report "Part 4: Barrier not opened for car entering from Gin1" severity error;
        sensor_back_Gin1 <= '1';
        wait for 1 us;
        sensor_front_Gin1 <= '0';
        wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 18 us;

        -- 5) Three cars enter consecutively and a fourth tries when full
        report ">>>>> SCENARIO 2: Part 5 <<<<<";
        for i in 1 to 3 loop
            sensor_front_Gin2 <= '1';
            wait for 5 us;
            assert barrier_Gin2 = '1' report "Part 5: Barrier not opened for car entering from Gin2" severity error;
            sensor_back_Gin2 <= '1';
            wait for 1 us;
            sensor_front_Gin2 <= '0';
            wait for 1 us;
            sensor_back_Gin2 <= '0';
            if i = 1 then
                wait for 34 us;
            elsif i = 2 then
                wait for 12 us;
            elsif i = 3 then
                wait for 22 us;
            end if;
        end loop;

        sensor_front_Gin1 <= '1';
        wait for 10 us;
        assert barrier_Gin1 = '0' report "Part 5: Barrier should remain closed for car entering from Gin1 when full" severity warning;
        assert Green_Light = '0' report "Part 5: Green_Light should be OFF when parking is full" severity warning;
        assert Red_Light = '1' report "Part 5: Red_Light should be ON when parking is full" severity warning;
        sensor_back_Gin1 <= '1';
        wait for 0.1 us;
        sensor_back_Gin1 <= '0';
        wait for 20 us;

        -- Final checks
        report ">>>>> SCENARIO 2: Final checks <<<<<";
        assert Green_Light = '0' report "Green light should be OFF (spots available)" severity warning;
        assert Red_Light = '1' report "Red light should be ON (spots available)" severity warning;
        assert barrier_Gin1 = '0' report "Barrier Gin1 should be closed" severity warning;
        assert barrier_Gin2 = '0' report "Barrier Gin2 should be closed" severity warning;
        assert barrier_Gout1 = '0' report "Barrier Gout1 should be closed" severity warning;
        assert barrier_Gout2 = '0' report "Barrier Gout2 should be closed" severity warning;
    
        wait;
    end process;

end architecture;

