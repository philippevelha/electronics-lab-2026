----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 18:07:00
-- Design Name: 
-- Module Name: top - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity top is
    port(
    sw  : in std_logic_vector(15 downto 0);
    led : out std_logic_vector(15 downto 0)
    );
end top;

architecture Behavioral of top is

-- signal declaration: here ther are none bc we connected directly to the port

begin

    inst1 : entity work.first_design
        port map(
            a => sw(0),
            b => sw(1),
            c => sw(2),
            y0 => led(0),
            y1 => led(1),
            y2 => led(2),
            f => led(3)
            );
            
    inst2 : entity work.first_design
        port map(
            a => sw(3),
            b => sw(4),
            c => sw(5),
            y0 => led(4),
            y1 => led(5),
            y2 => led(6),
            f => led(7)
            );

    -- unused LEDs: an output must always be driven
    led(15 downto 8) <= (others => '0');

end Behavioral;
