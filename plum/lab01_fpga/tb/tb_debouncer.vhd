library ieee;
use ieee.std_logic_1164.all;

entity tb_debouncer is
end entity;

architecture sim of tb_debouncer is
    signal clk, button, pulse : std_logic := '0';
    signal reset : std_logic := '1';
begin
    clk <= not clk after 5 ns;
    dut : entity work.debouncer
        generic map (STABLE_CYCLES => 3)
        port map (clk, reset, button, pulse);

    stimulus : process
        -- Check every clock, including the exact cycle of each pulse.
        procedure drive(level : std_logic; cycles : positive;
                        pulse_at : natural := 0) is
            variable wanted : std_logic;
        begin
            button <= level;
            for i in 1 to cycles loop
                wait until rising_edge(clk);
                wait for 1 ns;
                wanted := '0';
                if i = pulse_at then
                    wanted := '1';
                end if;
                assert pulse = wanted
                    report "Expected pulse=" & std_logic'image(wanted) &
                           ", got " & std_logic'image(pulse)
                    severity failure;
            end loop;
        end procedure;
    begin
        drive('0', 2);
        reset <= '0';
        drive('1', 2);      -- short glitch
        drive('0', 6);
        drive('1', 1);      -- press bounce
        drive('0', 1);
        drive('1', 12, 5);  -- 2 synchronizer stages + 3 stable samples
        drive('0', 2);      -- too short to rearm
        drive('1', 8);
        drive('0', 1);      -- noisy release
        drive('1', 1);
        drive('0', 6);      -- stable release, no pulse
        drive('1', 8, 5);   -- second valid press
        drive('0', 6);
        drive('1', 4);      -- reset cancels a pending press
        reset <= '1';
        drive('0', 2);
        reset <= '0';
        drive('0', 6);
        report "PASS: tb_debouncer";
        std.env.finish;
    end process;
end architecture;
