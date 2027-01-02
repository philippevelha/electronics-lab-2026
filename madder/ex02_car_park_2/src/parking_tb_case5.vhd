-- ===========================================================================================================
-- Testbench - Scenario 5 (Edge Cases & Concurrency Stress Test)
-- Tests:
-- 1) Exit attempt on empty parking lot (car_count = 0) + spurious payment pulse.
-- 2) Last-spot contention (car_count = 6, simultaneous arrival at Gin1 and Gin2 -> reserved logic).
-- 3) Simultaneous exit payment contention (Gout1 & Gout2 in WAIT_PAYMENT + single payment_done)
--    and reverse maneuver at exit gate (CAR_EXITING -> PAYMENT_OK).
-- 4) Simultaneous entry (Gin1) and exit (Gout2) on the exact same clock cycle (delta = 0).
-- ===========================================================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity parking_tb_case5 is
end entity;

architecture sim of parking_tb_case5 is
    constant CLOCK_FREQUENCY    : integer := 100e6;
    constant CLOCK_PERIOD       : time := 1000 ms / CLOCK_FREQUENCY;
    signal sim_done             : boolean := false;

    -- 7-segment active-low gfedcba expected codes (available spots)
    constant SEG_0 : std_logic_vector(6 downto 0) := "1000000";
    constant SEG_1 : std_logic_vector(6 downto 0) := "1111001";
    constant SEG_2 : std_logic_vector(6 downto 0) := "0100100";
    constant SEG_7 : std_logic_vector(6 downto 0) := "1111000";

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
    signal payment_request      : std_logic;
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
        report ">>>>> SCENARIO 5: reset <<<<<";
        nRst <= '0';
        wait for 200 ns;
        nRst <= '1';
        wait for 200 ns;

        assert display = SEG_7
            report "Reset: Display should show 7 available spots"
            severity error;

        ------------------------------------------------------------------------
        -- Part 1: Exit attempt when parking lot is empty (car_count = 0)
        ------------------------------------------------------------------------
        report ">>>>> SCENARIO 5: Part 1 (Exit on empty lot) <<<<<";
        sensor_front_Gout1 <= '1';
        wait for 5 us;
        assert payment_request = '0'
            report "Part 1: payment_request should stay LOW when lot is empty"
            severity error;
        assert barrier_Gout1 = '0'
            report "Part 1: barrier_Gout1 should stay CLOSED when lot is empty"
            severity error;

        -- Spurious payment pulse while lot is empty
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 2 us;
        assert barrier_Gout1 = '0' and payment_accepted = '0'
            report "Part 1: Spurious payment should be ignored on empty lot"
            severity error;

        sensor_front_Gout1 <= '0';
        wait for 5 us;

        ------------------------------------------------------------------------
        -- Part 2: Fill to 6 cars, then simultaneous arrival at Gin1 & Gin2
        ------------------------------------------------------------------------
        report ">>>>> SCENARIO 5: Part 2 (Last-spot contention) <<<<<";
        for i in 1 to 3 loop
            sensor_front_Gin1 <= '1';
            sensor_front_Gin2 <= '1';
            wait for 5 us;
            assert barrier_Gin1 = '1' and barrier_Gin2 = '1'
                report "Part 2: Both entry barriers should open during fill"
                severity error;
            sensor_back_Gin1 <= '1';
            sensor_back_Gin2 <= '1';
            wait for 1 us;
            sensor_front_Gin1 <= '0';
            sensor_front_Gin2 <= '0';
            wait for 1 us;
            sensor_back_Gin1 <= '0';
            sensor_back_Gin2 <= '0';
            wait for 5 us;
        end loop;

        -- Now car_count = 6 (1 spot available)
        assert display = SEG_1 and Green_Light = '1' and Red_Light = '0'
            report "Part 2: Expected 1 available spot before contention"
            severity error;

        -- Both cars arrive simultaneously for the single remaining spot
        sensor_front_Gin1 <= '1';
        sensor_front_Gin2 <= '1';
        wait for 5 us;
        assert barrier_Gin1 = '1'
            report "Part 2: Gin1 should win priority for the last spot"
            severity error;
        assert barrier_Gin2 = '0'
            report "Part 2: Gin2 MUST stay closed (reserved slot prevents overbooking)"
            severity error;

        -- Car at Gin1 completes entry while car at Gin2 is still waiting
        sensor_back_Gin1 <= '1';
        wait for 1 us;
        sensor_front_Gin1 <= '0';
        wait for 1 us;
        sensor_back_Gin1 <= '0';
        wait for 5 us;

        -- Now car_count = 7 (full), Gin2 still waiting and must stay blocked
        assert display = SEG_0 and Red_Light = '1' and Green_Light = '0'
            report "Part 2: Parking should now be FULL (0 spots)"
            severity error;
        assert barrier_Gin2 = '0'
            report "Part 2: Gin2 must remain closed after lot becomes full"
            severity error;

        -- Car at Gin2 leaves
        sensor_front_Gin2 <= '0';
        wait for 5 us;

        ------------------------------------------------------------------------
        -- Part 3: Simultaneous WAIT_PAYMENT on Gout1 & Gout2 + reverse on Gout1
        ------------------------------------------------------------------------
        report ">>>>> SCENARIO 5: Part 3 (Payment arbitration & exit reverse) <<<<<";
        sensor_front_Gout1 <= '1';
        sensor_front_Gout2 <= '1';
        wait for 5 us;
        assert payment_request = '1'
            report "Part 3: payment_request should be HIGH"
            severity error;
        assert barrier_Gout1 = '0' and barrier_Gout2 = '0'
            report "Part 3: Exit barriers should stay closed before payment"
            severity error;

        -- Single payment pulse: only Gout1 should be served (priority + edge detector)
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 5 us;
        assert barrier_Gout1 = '1'
            report "Part 3: Gout1 should open on first payment pulse"
            severity error;
        assert barrier_Gout2 = '0'
            report "Part 3: Gout2 MUST stay closed on Gout1's payment pulse"
            severity error;
        assert payment_accepted = '1'
            report "Part 3: payment_accepted should be HIGH for Gout1"
            severity error;
        assert payment_request = '1'
            report "Part 3: payment_request should remain HIGH while Gout2 waits"
            severity error;

        -- Car at Gout1 triggers sensor B, then reverses back (CAR_EXITING -> PAYMENT_OK)
        sensor_back_Gout1 <= '1';
        wait for 2 us;
        sensor_back_Gout1 <= '0';
        wait for 2 us;
        assert barrier_Gout1 = '1'
            report "Part 3: Gout1 barrier should stay open after brief reverse"
            severity error;
        assert display = SEG_0
            report "Part 3: Counter must NOT decrement on reverse maneuver"
            severity error;

        -- Car at Gout1 now completes exit properly
        sensor_back_Gout1 <= '1';
        wait for 1 us;
        sensor_front_Gout1 <= '0';
        wait for 1 us;
        sensor_back_Gout1 <= '0';
        wait for 5 us;

        -- Now car_count = 6 (1 spot free), Gout2 still waiting
        assert display = SEG_1 and Green_Light = '1' and Red_Light = '0'
            report "Part 3: Expected 1 available spot after Gout1 exit"
            severity error;
        assert barrier_Gout1 = '0' and barrier_Gout2 = '0'
            report "Part 3: Gout1 should be closed and Gout2 still waiting"
            severity error;
        assert payment_request = '1'
            report "Part 3: payment_request should still be HIGH for Gout2"
            severity error;

        -- Second payment pulse now unlocks Gout2
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 5 us;
        assert barrier_Gout2 = '1' and payment_accepted = '1' and payment_request = '0'
            report "Part 3: Second payment should open Gout2 and clear payment_request"
            severity error;

        -- Car at Gout2 exits
        sensor_back_Gout2 <= '1';
        wait for 1 us;
        sensor_front_Gout2 <= '0';
        wait for 1 us;
        sensor_back_Gout2 <= '0';
        wait for 5 us;

        -- Now car_count = 5 (2 spots free)
        assert display = SEG_2
            report "Part 3: Expected 2 available spots after Gout2 exit"
            severity error;

        ------------------------------------------------------------------------
        -- Part 4: Simultaneous entry (Gin1) and exit (Gout2) -> delta = 0
        ------------------------------------------------------------------------
        report ">>>>> SCENARIO 5: Part 4 (Simultaneous entry & exit, delta = 0) <<<<<";
        sensor_front_Gin1  <= '1';
        sensor_front_Gout2 <= '1';
        wait for 2 us;

        -- Pay for Gout2
        payment_done <= '1';
        wait for 0.1 us;
        payment_done <= '0';
        wait for 2 us;

        assert barrier_Gin1 = '1' and barrier_Gout2 = '1'
            report "Part 4: Both Gin1 and Gout2 barriers should be open"
            severity error;

        -- Both cars clear sensor B on the exact same clock edge
        sensor_back_Gin1  <= '1';
        sensor_back_Gout2 <= '1';
        wait for 1 us;
        sensor_front_Gin1  <= '0';
        sensor_front_Gout2 <= '0';
        wait for 1 us;
        sensor_back_Gin1  <= '0';
        sensor_back_Gout2 <= '0';
        wait for 5 us;

        -- car_count must remain 5 (2 available spots)
        assert display = SEG_2
            report "Part 4: Display should remain at 2 available spots (delta = 0)"
            severity error;

        ------------------------------------------------------------------------
        -- Final checks
        ------------------------------------------------------------------------
        report ">>>>> SCENARIO 5: Final checks <<<<<";
        assert Green_Light = '1' and Red_Light = '0'
            report "Final: Green light ON, Red light OFF expected"
            severity error;
        assert barrier_Gin1  = '0' report "Final: Barrier Gin1 should be closed"  severity error;
        assert barrier_Gin2  = '0' report "Final: Barrier Gin2 should be closed"  severity error;
        assert barrier_Gout1 = '0' report "Final: Barrier Gout1 should be closed" severity error;
        assert barrier_Gout2 = '0' report "Final: Barrier Gout2 should be closed" severity error;
        assert payment_request = '0' and payment_accepted = '0'
            report "Final: Payment signals should be LOW"
            severity error;

        report ">>>>> SCENARIO 5: DONE <<<<<";
        sim_done <= true;
        wait;
    end process;

end architecture;