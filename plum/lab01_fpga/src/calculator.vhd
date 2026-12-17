-- LAB 1 | Signed accumulator calculator | VHDL-2008
-- These five entities compile in order in a single file.
-- The top level is "calculator" at the end of the file.

-- 1. Synchronize a pushbutton and produce ONE clock pulse per stable press.
library ieee;
use ieee.std_logic_1164.all;

entity debouncer is
    generic (STABLE_CYCLES : positive := 1_000_000);
    port (
        clk, reset : in  std_logic;
        button     : in  std_logic;
        pulse      : out std_logic := '0'
    );
end entity;

architecture rtl of debouncer is
    signal sync_1, sync_2 : std_logic := '0';
    signal stable_value   : std_logic := '0';
    signal remaining      : positive range 1 to STABLE_CYCLES := STABLE_CYCLES;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            pulse <= '0';  -- default on every edge, even during a long press
            if reset = '1' then
                sync_1       <= '0';
                sync_2       <= '0';
                stable_value <= '0';
                remaining    <= STABLE_CYCLES;
            else
                sync_1 <= button;
                sync_2 <= sync_1;

                -- For a binary button the only candidate is the opposite
                -- of stable_value. Any bounce back restarts the countdown.
                if sync_2 = stable_value then
                    remaining <= STABLE_CYCLES;
                elsif remaining = 1 then
                    stable_value <= sync_2;
                    remaining    <= STABLE_CYCLES;
                    pulse        <= sync_2;  -- a release only rearms the button
                else
                    remaining <= remaining - 1;
                end if;
            end if;
        end if;
    end process;
end architecture;


-- 2. Combinational ALU. Operand A is the sign-extended switch setting.
-- Operand B is the stored answer. All results wrap to 32 bits.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port (
        a, b                            : in  signed(31 downto 0);
        add_pulse, sub_pulse, mul_pulse : in  std_logic;
        alu_result                      : out signed(31 downto 0)
    );
end entity;

architecture rtl of alu is
begin
    process(all)
        variable op      : std_logic_vector(2 downto 0);
        variable product : signed(63 downto 0);
    begin
        op := add_pulse & sub_pulse & mul_pulse;
        case op is
            when "100" => alu_result <= a + b;
            when "010" => alu_result <= a - b;
            when "001" =>
                product := a * b;  -- 32 x 32 gives a 64-bit product
                alu_result <= product(31 downto 0);
            when others =>
                alu_result <= b;   -- idle or conflicting operations: keep B
        end case;
    end process;
end architecture;


-- 3. Rising-edge register. Initialization has priority over writing.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity accumulator is
    port (
        clk, init, enable : in  std_logic;
        data_in           : in  signed(31 downto 0);
        data_out          : out signed(31 downto 0)
    );
end entity;

architecture rtl of accumulator is
    signal stored : signed(31 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if init = '1' then
                stored <= (others => '0');
            elsif enable = '1' then
                stored <= data_in;
            end if;  -- otherwise retain the previous result
        end if;
    end process;
    data_out <= stored;
end architecture;


-- 4. Four multiplexed, active-low decimal digits. AN(0) is the units digit.
-- SEG(6 downto 0) = a b c d e f g. A zero switches a segment on.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity seven_segment is
    generic (SCAN_CYCLES : positive := 25_000);
    port (
        clk, reset : in  std_logic;
        value      : in  signed(31 downto 0);
        an         : out std_logic_vector(3 downto 0);
        seg        : out std_logic_vector(6 downto 0)
    );
end entity;

architecture rtl of seven_segment is
    subtype pattern is std_logic_vector(6 downto 0);
    type lookup_table is array (0 to 9) of pattern;
    constant digit : lookup_table := (
        "0000001", "1001111", "0010010", "0000110", "1001100",  -- 0..4
        "0100100", "0100000", "0001111", "0000000", "0000100"   -- 5..9
    );
    constant blank : pattern := "1111111";
    constant dash  : pattern := "1111110";
    signal position : natural range 0 to 3 := 0;
    signal count    : natural range 0 to SCAN_CYCLES - 1 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                count    <= 0;
                position <= 0;
            elsif count = SCAN_CYCLES - 1 then
                count <= 0;
                position <= (position + 1) mod 4;
            else
                count <= count + 1;
            end if;
        end if;
    end process;

    with position select an <=
        "1110" when 0, "1101" when 1, "1011" when 2, "0111" when others;

    process(all)
        type display_digits is array (0 to 3) of pattern;
        variable symbols : display_digits;
        variable magnitude : natural range 0 to 9999;
    begin
        symbols := (others => blank);
        if is_x(std_logic_vector(value)) then
            null;  -- wait for defined inputs at simulation startup
        elsif value < -999 or value > 9999 then
            symbols := (others => dash);  -- too wide for four decimal digits
        else
            -- Within the display range, 15 signed bits are sufficient.
            if value < 0 then
                magnitude := to_integer(-value(14 downto 0));
            else
                magnitude := to_integer(value(14 downto 0));
            end if;
            symbols(0) := digit(magnitude mod 10);
            if magnitude >= 10 then
                symbols(1) := digit((magnitude / 10) mod 10);
            elsif value < 0 then
                symbols(1) := dash;
            end if;
            if magnitude >= 100 then
                symbols(2) := digit((magnitude / 100) mod 10);
            elsif value < 0 and magnitude >= 10 then
                symbols(2) := dash;
            end if;
            if magnitude >= 1000 then
                symbols(3) := digit(magnitude / 1000);
            elsif value < 0 and magnitude >= 100 then
                symbols(3) := dash;
            end if;
        end if;
        seg <= symbols(position);
    end process;
end architecture;


-- 5. Top level. The testbench provides the clock, switches and raw buttons.
-- RESET clears the whole design synchronously. BTN_INIT clears the answer
-- through a debounced press, just like the centre button in the lab.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity calculator is
    generic (
        STABLE_CYCLES : positive := 1_000_000;  -- 10 ms at 100 MHz
        SCAN_CYCLES   : positive := 25_000      -- 250 us per digit
    );
    port (
        clk, reset                         : in  std_logic;
        sw                                 : in  std_logic_vector(15 downto 0);
        btn_add, btn_sub, btn_mul, btn_init : in  std_logic;
        result                             : out signed(31 downto 0);
        an                                 : out std_logic_vector(3 downto 0);
        seg                                : out std_logic_vector(6 downto 0)
    );
end entity;

architecture structural of calculator is
    signal add_pulse, sub_pulse, mul_pulse, init_pulse : std_logic;
    signal acc_enable, acc_init : std_logic;
    signal sw_operand, acc_value, alu_result : signed(31 downto 0);
begin
    db_add : entity work.debouncer
        generic map (STABLE_CYCLES)
        port map (clk, reset, btn_add, add_pulse);
    db_sub : entity work.debouncer
        generic map (STABLE_CYCLES)
        port map (clk, reset, btn_sub, sub_pulse);
    db_mul : entity work.debouncer
        generic map (STABLE_CYCLES)
        port map (clk, reset, btn_mul, mul_pulse);
    db_init : entity work.debouncer
        generic map (STABLE_CYCLES)
        port map (clk, reset, btn_init, init_pulse);

    sw_operand <= resize(signed(sw), 32);
    acc_enable <= add_pulse or sub_pulse or mul_pulse;
    acc_init   <= reset or init_pulse;

    arithmetic : entity work.alu
        port map (
            a => sw_operand, b => acc_value,
            add_pulse => add_pulse, sub_pulse => sub_pulse,
            mul_pulse => mul_pulse, alu_result => alu_result
        );

    memory : entity work.accumulator
        port map (
            clk => clk, init => acc_init, enable => acc_enable,
            data_in => alu_result, data_out => acc_value
        );

    display : entity work.seven_segment
        generic map (SCAN_CYCLES)
        port map (clk, reset, acc_value, an, seg);

    result <= acc_value;  -- full signed answer for the waveform
end architecture;
