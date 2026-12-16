
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity calcolatrice is
    Port (
        clock : in std_logic;
        reset : in std_logic;

        SW  : in std_logic_vector(15 downto 0);
        LED : out std_logic_vector(15 downto 0);

        BTNC : in std_logic;
        BTNU : in std_logic;
        BTNL : in std_logic;
        BTNR : in std_logic;
        BTND : in std_logic;

        CA, CB, CC, CD, CE, CF, CG, DP : out std_logic;
        AN : out std_logic_vector(3 downto 0)
    );
end calcolatrice;

architecture Behavioral of calcolatrice is

    -- Debouncer outputs
    signal center_edge, up_edge, left_edge,
           right_edge, down_edge : std_logic;

    -- Accumulator signals
    signal acc_in, acc_out : signed(15 downto 0);
    signal acc_init, acc_enable : std_logic;

    -- ALU control signals
    signal do_add, do_sub, do_mult, do_div : std_logic;

    -- Display and switch signals
    signal display_value : std_logic_vector(15 downto 0);
    signal sw_input : std_logic_vector(15 downto 0);

begin

    -- Connect switches to LEDs
    LED <= SW;

    -- Switch input
    sw_input <= SW;

    -- Button debouncers
    center_detect : entity work.debouncer
        port map (
            clock => clock,
            reset => reset,
            bouncy => BTNC,
            pulse => center_edge
        );

    up_detect : entity work.debouncer
        port map (
            clock => clock,
            reset => reset,
            bouncy => BTNU,
            pulse => up_edge
        );

    down_detect : entity work.debouncer
        port map (
            clock => clock,
            reset => reset,
            bouncy => BTND,
            pulse => down_edge
        );

    left_detect : entity work.debouncer
        port map (
            clock => clock,
            reset => reset,
            bouncy => BTNL,
            pulse => left_edge
        );

    right_detect : entity work.debouncer
        port map (
            clock => clock,
            reset => reset,
            bouncy => BTNR,
            pulse => right_edge
        );

    -- ALU operation controls
    do_add  <= up_edge;
    do_sub  <= down_edge;
    do_mult <= right_edge;
    do_div  <= left_edge;

    -- Initialize and enable accumulator
    acc_init <= center_edge;

    acc_enable <= up_edge or down_edge or
                  left_edge or right_edge;

    -- ALU
    the_alu : entity work.alu
        port map (
            a => acc_out,
            b => signed(sw_input),
            add => do_add,
            subtract => do_sub,
            multiply => do_mult,
            divide => do_div,
            r => acc_in
        );

    -- Accumulator
    the_accumulator : entity work.accumulator
        port map (
            clock => clock,
            reset => not reset,
            acc_init => acc_init,
            acc_enable => acc_enable,
            acc_in => acc_in,
            acc_out => acc_out
        );

    -- Convert accumulator result for display
    display_value <= std_logic_vector(acc_out);

    -- Seven-segment display driver
    thedriver : entity work.seven_segment_driver
        generic map (
            size => 21
        )
        port map (
            clock => clock,
            reset => reset,

            digit0 => display_value(3 downto 0),
            digit1 => display_value(7 downto 4),
            digit2 => display_value(11 downto 8),
            digit3 => display_value(15 downto 12),

            CA => CA,
            CB => CB,
            CC => CC,
            CD => CD,
            CE => CE,
            CF => CF,
            CG => CG,
            DP => DP,
            AN => AN
        );

end Behavioral;
