library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Car_Parking_System_VHDL is
end tb_Car_Parking_System_VHDL;

architecture Behavioral of tb_Car_Parking_System_VHDL is

    signal clk : std_logic := '0';
    signal reset_n : std_logic := '1';
    signal front_sensor : std_logic := '0';
    signal back_sensor : std_logic := '0';
    signal password_1 : std_logic_vector(1 downto 0) :="00";
    signal password_2 : std_logic_vector(1 downto 0) :="00";
    signal GREEN_LED : std_logic;
    signal RED_LED : std_logic;
    signal HEX_1 : std_logic_vector(6 downto 0);
    signal HEX_2 : std_logic_vector(6 downto 0);
    
begin
        uut: entity work.Car_Parking_System_VHDL
        port map (
            clk => clk,
            reset_n => reset_n,
            front_sensor => front_sensor,
            back_sensor => back_sensor,
            password_1 => password_1,
            password_2 => password_2,
            GREEN_LED => GREEN_LED,
            RED_LED => RED_LED,
            HEX_1 => HEX_1,
            HEX_2 => HEX_2
        );
    clk_process: process
    begin
        clk <= '0';
        wait for 5 ns;
        clk <= '1';
        wait for 5 ns;
    end process;
    stim_proc: process
    begin
        --2nd scenario
     reset_n <= '0';
        wait for 20 ns;
        reset_n <= '1';
        wait for 20 ns;
         front_sensor <= '1';
        password_1 <= "01";
        password_2 <= "10";
        wait for 110 ns;
        back_sensor <= '1';
        wait for 20 ns;
        back_sensor <= '0';
        password_1 <= "01";
        password_2 <= "10";
        wait for 110 ns;
        front_sensor <= '0';
        back_sensor <= '1';
        wait for 20 ns;
        back_sensor <= '0';
        password_1 <= "00";
        password_2 <= "00";


        
       

        wait;
    end process;
end Behavioral;