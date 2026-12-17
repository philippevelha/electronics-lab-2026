-- LAB 1 | Self-checking integration test | Run with GHDL --std=08
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_calculator is
end entity;

architecture sim of tb_calculator is
    constant PERIOD      : time := 10 ns;
    constant STABLE      : positive := 3;
    constant SYNC_STAGES : positive := 2;
    constant MIN_S32     : integer := -2147483647 - 1;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal sw    : std_logic_vector(15 downto 0) := (others => '0');
    signal btn_add, btn_sub, btn_mul, btn_init : std_logic := '0';
    signal result : signed(31 downto 0);
    signal an     : std_logic_vector(3 downto 0);
    signal seg    : std_logic_vector(6 downto 0);
begin
    clk <= not clk after PERIOD / 2;

    dut : entity work.calculator
        generic map (STABLE_CYCLES => STABLE, SCAN_CYCLES => 2)
        port map (
            clk => clk, reset => reset, sw => sw,
            btn_add => btn_add, btn_sub => btn_sub,
            btn_mul => btn_mul, btn_init => btn_init,
            result => result, an => an, seg => seg
        );

    stimulus : process
        variable expected : integer := 0;

        -- Sample after the rising edge, once signal updates have settled.
        procedure check_cycles(n : positive) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
                wait for 1 ns;
                assert result = to_signed(expected, 32)
                    report "Expected " & integer'image(expected) &
                           ", got 0x" & to_hstring(result)
                    severity failure;
            end loop;
        end procedure;

        -- The button is held longer than the debounce interval.
        -- The accumulator must change exactly once, then hold during release.
        procedure press(signal button : out std_logic;
                        switch_value, answer : integer;
                        description : string) is
        begin
            sw <= std_logic_vector(to_signed(switch_value, sw'length));
            button <= '1';
            check_cycles(SYNC_STAGES + STABLE);  -- pulse appears on last edge
            expected := answer;
            check_cycles(1);                    -- next edge captures the ALU
            report description & "  =>  " & integer'image(answer);
            check_cycles(4);                    -- still held
            button <= '0';
            check_cycles(SYNC_STAGES + STABLE + 1);
        end procedure;
    begin
        check_cycles(2);
        reset <= '0';

        -- Moving switches alone must not write the accumulator.
        sw <= x"0005";
        check_cycles(3);

        -- A noisy first press. Neither of the short high intervals counts.
        btn_add <= '1'; check_cycles(1);
        btn_add <= '0'; check_cycles(1);
        btn_add <= '1'; check_cycles(2);
        btn_add <= '0'; check_cycles(1);

        press(btn_add,  5,  5, "5 + 0 (bouncing press)");
        press(btn_add,  3,  8, "3 + 5");
        press(btn_sub,  2, -6, "2 - 8");
        press(btn_mul, -4, 24, "(-4) * (-6)");

        -- Observe one complete display scan. The stored answer must read 24.
        for i in 1 to 8 loop
            check_cycles(1);
            case an is
                when "1110" => assert seg = "1001100" report "Units must show 4" severity failure;
                when "1101" => assert seg = "0010010" report "Tens must show 2" severity failure;
                when "1011" | "0111" =>
                    assert seg = "1111111" report "Leading digits must be blank" severity failure;
                when others => assert false report "Invalid digit enable" severity failure;
            end case;
        end loop;

        -- Two simultaneous operation pulses must leave 24 unchanged.
        sw <= x"0007";
        btn_add <= '1'; btn_mul <= '1';
        check_cycles(9);
        btn_add <= '0'; btn_mul <= '0';
        check_cycles(6);

        press(btn_init, 7, 0, "INIT");
        press(btn_add, -32768, -32768, "Sign-extend 0x8000");
        press(btn_mul, -32768, 1073741824, "(-32768) * (-32768)");
        press(btn_mul, 2, MIN_S32, "2 * 1073741824 (wrap)");
        press(btn_mul, 2, 0, "2 * minimum signed value (wrap)");

        -- INIT wins over a simultaneous ADD, even with a nonzero old answer.
        press(btn_add, 9, 9, "9 + 0");
        btn_add <= '1'; btn_init <= '1';
        check_cycles(SYNC_STAGES + STABLE);
        expected := 0;
        check_cycles(4);
        btn_add <= '0'; btn_init <= '0';
        check_cycles(6);

        -- A separate synchronous system reset also clears a nonzero answer.
        press(btn_add, -1, -1, "(-1) + 0");
        reset <= '1';
        expected := 0;
        check_cycles(2);
        report "PASS: tb_calculator";
        std.env.finish;
    end process;
end architecture;
