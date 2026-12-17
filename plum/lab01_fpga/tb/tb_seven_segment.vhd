library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_seven_segment is
end entity;

architecture sim of tb_seven_segment is
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal value : signed(31 downto 0) := (others => '0');
    signal an : std_logic_vector(3 downto 0);
    signal seg : std_logic_vector(6 downto 0);

    function decode(bits : std_logic_vector(6 downto 0)) return character is
    begin
        case bits is
            when "0000001" => return '0';
            when "1001111" => return '1';
            when "0010010" => return '2';
            when "0000110" => return '3';
            when "1001100" => return '4';
            when "0100100" => return '5';
            when "0100000" => return '6';
            when "0001111" => return '7';
            when "0000000" => return '8';
            when "0000100" => return '9';
            when "1111110" => return '-';
            when "1111111" => return ' ';
            when others    => return '?';
        end case;
    end function;
begin
    clk <= not clk after 5 ns;
    dut : entity work.seven_segment
        generic map (SCAN_CYCLES => 2)
        port map (clk, reset, value, an, seg);

    stimulus : process
        procedure check(number_in : integer; wanted : string(1 to 4)) is
            variable position : natural range 0 to 3;
        begin
            value <= to_signed(number_in, 32);
            for i in 0 to 7 loop
                wait until falling_edge(clk);
                position := i / 2;
                assert an = not std_logic_vector(shift_left(to_unsigned(1, 4), position))
                    report "Wrong digit or scan duration" severity failure;
                assert decode(seg) = wanted(4 - position)
                    report "Expected [" & wanted & "] at digit " &
                           integer'image(position) & ", got " & character'image(decode(seg))
                    severity failure;
            end loop;
        end procedure;
    begin
        wait until rising_edge(clk);
        reset <= '0';
        check(0, "   0");
        check(7, "   7");
        check(10, "  10");
        check(105, " 105");
        check(1234, "1234");
        check(5678, "5678");
        check(9999, "9999");
        check(-6, "  -6");
        check(-10, " -10");
        check(-100, "-100");
        check(-999, "-999");
        check(-1000, "----");
        check(10000, "----");
        check(-2147483647 - 1, "----");
        check(2147483647, "----");
        report "PASS: tb_seven_segment";
        std.env.finish;
    end process;
end architecture;
