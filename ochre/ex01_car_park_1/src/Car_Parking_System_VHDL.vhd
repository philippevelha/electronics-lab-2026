library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity Car_Parking_System_VHDL is

    port(
      clk           : in std_logic;
      reset_n       : in std_logic; -- active low, asynchronous
      front_sensor  : in std_logic;
      back_sensor   : in std_logic;
      password_1    : in std_logic_vector(1 downto 0);
      password_2    : in std_logic_vector(1 downto 0);
      GREEN_LED     : out std_logic;
      RED_LED       : out std_logic;
      HEX_1         : out std_logic_vector(6 downto 0); -- segments gfedcba
      HEX_2         : out std_logic_vector(6 downto 0)
    );
end Car_Parking_System_VHDL;

architecture Behavioral of Car_Parking_System_VHDL is
    type state_type is (
        IDLE,
        WAIT_PASSWORD,
        WRONG_PASS,
        RIGHT_PASS,
        STOP
    );
    signal current_state : state_type;
    signal next_state    : state_type;
    signal counter       : integer range 0 to 9 := 0; 
    signal blink         : std_logic := '0';
begin
    process(clk, reset_n)
    begin
        if reset_n = '0' then
            current_state <= IDLE;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
    end process;



    process(clk, reset_n)
    begin
        if reset_n = '0' then
            counter <= 0;
        elsif rising_edge(clk) then
            if current_state = WAIT_PASSWORD then
                if counter < 9 then
                    counter <= counter + 1;
                end if;
            else
                counter <= 0;
            end if;
        end if;
    end process;

    process(current_state, front_sensor, back_sensor, counter, password_1, password_2)
    begin
        next_state <= current_state;
        case current_state is
            when IDLE =>
                if front_sensor = '1' then
                    next_state <= WAIT_PASSWORD;
                end if;
            when WAIT_PASSWORD =>
                if counter = 9 then
                    if password_1 ="01" and password_2 = "10" then
                        next_state <= RIGHT_PASS;
                    else
                        next_state <= WRONG_PASS;
                    end if;
                end if; 
            when WRONG_PASS =>
                if password_1 = "01" and password_2 = "10" then
                    next_state <= RIGHT_PASS;
                end if;
            when RIGHT_PASS =>
                if front_sensor = '1' then
                    next_state <= STOP;
                elsif back_sensor = '1' then
                    next_state <= IDLE;
                end if;
            when STOP =>
                if back_sensor = '0' and front_sensor = '1' then
                    next_state <= WAIT_PASSWORD;
                end if;
        
         end case;
    end process;

    process(clk,reset_n)
    begin
        if reset_n = '0' then
            blink <= '0';
        elsif rising_edge(clk) then
            blink <= not blink;
        end if;
    end process;
    process(current_state,blink)
    begin
        GREEN_LED <='0';
        RED_LED <= '0';
        case current_state is
             when IDLE =>
                GREEN_LED <= '0';
                RED_LED   <= '0';

            when WAIT_PASSWORD =>
                GREEN_LED <= '0';
                RED_LED   <= '1';

            when WRONG_PASS =>
                GREEN_LED <= '0';
                RED_LED   <= blink;

            when RIGHT_PASS =>
                GREEN_LED <= blink;
                RED_LED   <= '0';

            when STOP =>
                GREEN_LED <= '0';
                RED_LED   <= blink;

        end case;
    end process;
    process(current_state)
    begin
        case current_state is
            when IDLE =>
                HEX_1 <="1111111";
                HEX_2 <="1111111";
            when WAIT_PASSWORD =>
                HEX_1 <="0000110";
                HEX_2 <="0101011";
            when WRONG_PASS =>
                HEX_1 <= "0000110";
                HEX_2 <= "0000110";
            when RIGHT_PASS =>
                HEX_1 <= "0000010";
                HEX_2 <= "1000000";
            when STOP =>
                HEX_1 <= "0100100";
                HEX_2 <= "0001100";
        end case;
    end process;


end Behavioral;
