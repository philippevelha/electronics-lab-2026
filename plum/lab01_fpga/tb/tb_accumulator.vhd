library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_accumulator is
end entity;

architecture sim of tb_accumulator is
    signal clk, init, enable : std_logic := '0';
    signal data_in, data_out : signed(31 downto 0) := (others => '0');
begin
    clk <= not clk after 5 ns;
    dut : entity work.accumulator
        port map (clk, init, enable, data_in, data_out);

    stimulus : process
        procedure step(clear, write_enable : std_logic; value, wanted : integer) is
            variable old_value : signed(31 downto 0);
        begin
            old_value := data_out;
            init <= clear;
            enable <= write_enable;
            data_in <= to_signed(value, 32);
            wait for 2 ns;
            assert data_out = old_value report "Changed before rising edge" severity failure;
            wait until rising_edge(clk);
            wait for 1 ns;
            assert data_out = to_signed(wanted, 32)
                report "Expected " & integer'image(wanted) &
                       ", got 0x" & to_hstring(data_out)
                severity failure;
        end procedure;
    begin
        wait for 1 ns;
        assert data_out = 0 report "Initial result should be 0" severity failure;
        step('1', '0', 12, 0);     -- initialize
        step('0', '1', 17, 17);    -- write
        step('0', '0', -4, 17);    -- hold
        step('0', '1', -4, -4);    -- write signed value
        step('0', '1', 31, 31);    -- consecutive write
        step('1', '1', 99, 0);     -- initialization wins
        step('0', '0', 42, 0);
        report "PASS: tb_accumulator";
        std.env.finish;
    end process;
end architecture;
