    ----------------------------------------------------------------------------------
    -- Company: 
    -- Engineer: 
    -- 
    -- Create Date: 04.12.2026 09:51:44
    -- Design Name: 
    -- Module Name: first_design - Behavioral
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
    
    entity first_design is
    --  Port ( );
        port(
        a       : in std_logic;
        b       : in std_logic;
        c       : in std_logic;
        y0      : out std_logic;
        y1      : out std_logic;
        y2      : out std_logic;
        f       : out std_logic
        );
    end first_design;
    
    architecture Behavioral of first_design is
    
    begin
    
        y0 <= a;
        y1 <= b;
        y2 <= c;
        
        f <= ( (a and b) or ( (not b) and c));
        -- should be f(a, b, c) = ab + b'c
    
    end Behavioral;
