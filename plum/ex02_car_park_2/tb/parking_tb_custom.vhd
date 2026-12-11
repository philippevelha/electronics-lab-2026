library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity parking_tb_custom is
end entity;

architecture test of parking_tb_custom is
    signal clk : std_logic := '0';
    signal nrst : std_logic := '0';
    signal a1, b1, a2, b2 : std_logic := '0';
    signal x1, y1, x2, y2 : std_logic := '0';
    signal paid : std_logic := '0';
    signal accepted, request : std_logic;
    signal in1, in2, out1, out2 : std_logic;
    signal green, red : std_logic;
    signal display : std_logic_vector(6 downto 0);
    signal finished : boolean := false;
begin
    clk <= not clk after 5 ns when not finished else '0';

    DUT: entity work.Parking_Controller
        generic map (PARKING_CAPACITY => 7)
        port map (
            clk => clk, nrst => nrst,
            sensor_A_Gin1 => a1, sensor_B_Gin1 => b1,
            sensor_A_Gin2 => a2, sensor_B_Gin2 => b2,
            sensor_A_Gout1 => x1, sensor_B_Gout1 => y1,
            sensor_A_Gout2 => x2, sensor_B_Gout2 => y2,
            payment_done => paid,
            payment_accepted => accepted, payment_request => request,
            barrier_Gin1 => in1, barrier_Gin2 => in2,
            barrier_Gout1 => out1, barrier_Gout2 => out2,
            Green_Light => green, Red_Light => red,
            display => display
        );

    stimulus: process
        procedure tick is
        begin
            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

        procedure check_display(n : integer) is
            variable expected : std_logic_vector(6 downto 0);
        begin
            case n is
                when 0 => expected := "0000001";
                when 1 => expected := "1001111";
                when 2 => expected := "0010010";
                when 3 => expected := "0000110";
                when 4 => expected := "1001100";
                when 5 => expected := "0100100";
                when 6 => expected := "0100000";
                when 7 => expected := "0001111";
                when others => expected := "1111111";
            end case;
            assert display = expected
                report "Incorrect free spaces; expected " & integer'image(n)
                severity failure;
            if n = 0 then
                assert green = '0' and red = '1'
                    report "Incorrect full indicators" severity failure;
            else
                assert green = '1' and red = '0'
                    report "Incorrect availability indicators" severity failure;
            end if;
        end procedure;
    begin
        -- Reset and attempt exit from an empty parking lot.
        tick;
        check_display(7);
        nrst <= '1';
        x1 <= '1'; tick;
        assert request = '0' and out1 = '0'
            report "Exit permitted when empty" severity failure;
        x1 <= '0';

        -- Case A: single entry and exit with payment.
        a1 <= '1'; tick;
        assert in1 = '1' report "Gin1 did not open" severity failure;
        b1 <= '1'; tick;
        a1 <= '0'; tick;
        b1 <= '0'; tick;
        check_display(6);
        assert in1 = '0' severity failure;

        x1 <= '1'; tick;
        assert request = '1' and out1 = '0' severity failure;
        tick;
        assert out1 = '0' severity failure;
        paid <= '1'; tick;
        assert accepted = '1' and out1 = '1' and request = '0' severity failure;
        paid <= '0'; y1 <= '1'; tick;
        x1 <= '0'; tick;
        y1 <= '0'; tick;
        check_display(7);
        assert out1 = '0' severity failure;

        -- Case B: simultaneous entries, three pairs, total six cars.
        for k in 1 to 3 loop
            a1 <= '1'; a2 <= '1'; tick;
            assert in1 = '1' and in2 = '1' severity failure;
            b1 <= '1'; b2 <= '1'; tick;
            a1 <= '0'; a2 <= '0'; tick;
            b1 <= '0'; b2 <= '0'; tick;
            check_display(7 - 2*k);
        end loop;

        -- Case C: only one space remains; Gin1 wins the reservation.
        a1 <= '1'; a2 <= '1'; tick;
        assert in1 = '1' and in2 = '0'
            report "Overbooking or wrong priority" severity failure;
        b1 <= '1'; tick;
        a1 <= '0'; tick;
        b1 <= '0'; tick;
        check_display(0);
        tick;
        assert in1 = '0' and in2 = '0'
            report "Entry permitted when full" severity failure;
        a2 <= '0';

        -- Case D: two exits, separate payments, simultaneous completion.
        x1 <= '1'; x2 <= '1'; tick;
        assert request = '1' and out1 = '0' and out2 = '0' severity failure;
        paid <= '1'; tick;
        assert out1 = '1' and out2 = '0' and accepted = '1' severity failure;
        tick;
        assert out2 = '0' and request = '0'
            report "Payment reused at second gate" severity failure;
        paid <= '0'; tick;
        assert request = '1' and out2 = '0' severity failure;
        paid <= '1'; tick;
        assert out1 = '1' and out2 = '1' severity failure;
        paid <= '0'; y1 <= '1'; y2 <= '1'; tick;
        x1 <= '0'; x2 <= '0'; tick;
        y1 <= '0'; y2 <= '0'; tick;
        check_display(2);
        assert out1 = '0' and out2 = '0' severity failure;

        -- Case E: entry cancellation, then reverse to CAR_DETECTED.
        a2 <= '1'; tick;
        assert in2 = '1' severity failure;
        a2 <= '0'; tick;
        assert in2 = '0' severity failure;
        check_display(2);
        a2 <= '1'; tick;
        b2 <= '1'; tick;
        b2 <= '0'; tick;
        assert in2 = '1' severity failure;
        a2 <= '0'; tick;
        assert in2 = '0' severity failure;
        check_display(2);

        -- Case F: one entry and one paid exit complete on the same edge.
        a1 <= '1'; x2 <= '1'; tick;
        assert in1 = '1' and request = '1' and out2 = '0' severity failure;
        paid <= '1'; tick;
        assert out2 = '1' severity failure;
        paid <= '0'; b1 <= '1'; y2 <= '1'; tick;
        a1 <= '0'; x2 <= '0'; tick;
        b1 <= '0'; y2 <= '0'; tick;
        check_display(2);
        assert in1 = '0' and out2 = '0' severity failure;

        -- Reset clears occupancy and closes all barriers.
        nrst <= '0'; tick;
        check_display(7);
        assert in1 = '0' and in2 = '0' and out1 = '0' and out2 = '0'
            severity failure;
        report "All custom parking controller tests passed" severity note;
        finished <= true;
        wait;
    end process;
end architecture;
