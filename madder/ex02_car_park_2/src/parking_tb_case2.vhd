-- ===========================================================================================================
-- Testbench - Scenario 2
-- ===========================================================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity parking_tb_case2 is
end entity;

architecture sim of parking_tb_case2 is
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
        report ">>>>> SCENARIO 2: reset <<<<<";
        nRst <= '0';
        wait for 200 ns;
        nRst <= '1';
        wait for 200 ns;

        -- Part 1: car at Gin2 but never enters
        report ">>>>> SCENARIO 2: Part 1 <<<<<";
        sensor_front_Gin2 <= '1';
        wait for 10 us;
        sensor_front_Gin2 <= '0';
        wait for 3 us;
        assert barrier_Gin2 = '0'
            report "Part 1: Barrier from Gin2 should remain closed as car did not enter"
            severity warning;
        wait for 17 us;

        -- Part 2: two cars enter from different gates sequentially
        report ">>>>> SCENARIO 2: Part 2 <<<<<";
        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin2 = '1'
            report "Part 2: Barrier not opened for car entering from Gin2"
            severity error;
        sensor_back_Gin2 <= '1';
        wait for 1 us;
        sensor_front_Gin2 <= '0';
        wait for 1 us;
        sensor_back_Gin2 <= '0';
        wait for 7 us;

        sensor_front_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1'
            report "Part 2: Barrier not opened for car entering from Gin1"
            severity error;
        sensor_back_Gin1 <= '1';
        wait for 1 us;
        sensor_front_Gin1 <= '0';
        wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 35 us;

        -- Part 3: car tries to leave from input gate, then exits properly
        report ">>>>> SCENARIO 2: Part 3 <<<<<";
        sensor_back_Gin1 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '0'
            report "Part 3: Barrier of Gin1 should remain closed as this is an input gate"
            severity warning;
        sensor_back_Gin1 <= '0';        
        sensor_front_Gout2 <= '1';
        wait for 2 us;
        assert payment_request = '1'
            report "Part 3: Payment request not activated for car exiting from Gout2"
            severity error;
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
        wait for 13 us;

        -- Part 4: three cars enter (2 Gin1, 1 Gin2)
        report ">>>>> SCENARIO 2: Part 4 <<<<<";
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
        wait for 16 us;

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
        wait for 17 us;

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
        wait for 18 us;

        -- Part 5: fill up then try one more
        report ">>>>> SCENARIO 2: Part 5 <<<<<";
        for i in 1 to 3 loop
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
                wait for 34 us;
            elsif i = 2 then
                wait for 12 us;
            elsif i = 3 then
                wait for 22 us;
            end if;
        end loop;

        sensor_front_Gin1 <= '1';
        wait for 10 us;
        assert barrier_Gin1 = '0'
            report "Part 5: Barrier should remain closed for car entering from Gin1 when full"
            severity warning;
        assert Green_Light = '0'
            report "Part 5: Green_Light should be OFF when parking is full"
            severity warning;
        assert Red_Light = '1'
            report "Part 5: Red_Light should be ON when parking is full"
            severity warning;
        sensor_back_Gin1 <= '1';
        wait for 0.1 us;
        sensor_back_Gin1 <= '0';
        wait for 20 us;

        report ">>>>> SCENARIO 2: Final checks <<<<<";
        assert Green_Light = '0'
            report "Green light should be OFF (parking full)"
            severity warning;
        assert Red_Light = '1'
            report "Red light should be ON (parking full)"
            severity warning;
        assert barrier_Gin1  = '0' report "Barrier Gin1 should be closed"  severity warning;
        assert barrier_Gin2  = '0' report "Barrier Gin2 should be closed"  severity warning;
        assert barrier_Gout1 = '0' report "Barrier Gout1 should be closed" severity warning;
        assert barrier_Gout2 = '0' report "Barrier Gout2 should be closed" severity warning;

        report ">>>>> SCENARIO 2: DONE <<<<<";
        sim_done <= true;
        wait;
    end process;

end architecture;