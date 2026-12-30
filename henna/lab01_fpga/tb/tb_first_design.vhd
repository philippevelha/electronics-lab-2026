----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 09:56:21
-- Design Name: 
-- Module Name: tb_first_design - Behavioral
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

entity tb_first_design is
--  Port ( );
end tb_first_design;

architecture Behavioral of tb_first_design is

    -- Declarations
    -- inputs of the UUT: the testbench driver them so we give them a standard value
    signal a, b, c : std_logic := '0';
    -- outputs of the UUT: the design drives them, the testbench only watches
    signal y0, y1, y2, f : std_logic;

begin

    -- put the chip on the bench
    -- port name (left) => signal name (right)
    uut: entity work.first_design
        port map(
        a => a,
        b => b,
        c => c,
        y0 => y0,
        y1 => y1,
        y2  => y2,
        f => f          -- no comma bc it is the last one!
        );
        
    -- now we drive the inputs over time:
    stim : process      -- runs from top to bottom
    begin  
        a <= '0'; b <= '0'; c <= '0'; wait for 10 ns;
        a <= '0'; b <= '0'; c <= '1'; wait for 10 ns;
        a <= '0'; b <= '1'; c <= '0'; wait for 10 ns;
        a <= '0'; b <= '1'; c <= '1'; wait for 10 ns;
        a <= '1'; b <= '0'; c <= '0'; wait for 10 ns;
        a <= '1'; b <= '0'; c <= '1'; wait for 10 ns;
        a <= '1'; b <= '1'; c <= '0'; wait for 10 ns;
        a <= '1'; b <= '1'; c <= '1'; wait for 10 ns;
        wait;
    end process;

end Behavioral;
