library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_alu is
end entity;

architecture sim of tb_alu is
    signal a, b, answer : signed(31 downto 0) := (others => '0');
    signal op : std_logic_vector(2 downto 0) := "000";  -- add, sub, mul
begin
    dut : entity work.alu
        port map (a, b, op(2), op(1), op(0), answer);

    stimulus : process
        constant MAX_S32 : integer := 2147483647;
        constant MIN_S32 : integer := -2147483647 - 1;
        procedure check(code : std_logic_vector(2 downto 0);
                        left_in, right_in, wanted : integer) is
        begin
            op <= code;
            a <= to_signed(left_in, 32);
            b <= to_signed(right_in, 32);
            wait for 10 ns;
            assert answer = to_signed(wanted, 32)
                report "op=" & to_string(code) & ", a=" & integer'image(left_in) &
                       ", b=" & integer'image(right_in) & ": expected " &
                       integer'image(wanted) & ", got 0x" & to_hstring(answer)
                severity failure;
        end procedure;
    begin
        check("000", 98, 7, 7);
        check("100", 5, 3, 8);
        check("100", -8, 3, -5);
        check("010", 2, 8, -6);
        check("010", 9, -5, 14);
        check("001", -4, -6, 24);
        check("001", -3, 7, -21);
        check("001", 0, -17, 0);
        check("100", MAX_S32, 1, MIN_S32);
        check("010", MIN_S32, 1, MAX_S32);
        check("001", 65536, 65536, 0);       -- 2^32 wraps to zero
        check("001", MAX_S32, 2, -2);
        check("001", MIN_S32, -1, MIN_S32);
        check("110", 6, 7, 7);
        check("101", 6, 7, 7);
        check("011", 6, 7, 7);
        check("111", 6, 7, 7);
        report "PASS: tb_alu";
        std.env.finish;
    end process;
end architecture;
