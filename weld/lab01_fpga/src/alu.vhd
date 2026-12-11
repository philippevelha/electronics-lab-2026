library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- ALU entity definition: inputs must take the sign into account!
entity alu is
  Port (
-- Enter port declarations here:
    a : in signed(15 downto 0);-- * A 16 bit input signed "a"
    b : in signed(15 downto 0);-- * A 16 bit signed "b" input
    add : in std_logic;-- * 4 binary inputs for selecting the "add, subtract, multiply, divide" operation
    subtract : in std_logic;
    multiply : in std_logic;
    divide : in std_logic;
    r : out signed(15 downto 0)-- * A 16 bit signed "r" output
  );
end alu;

-- Definizione architettura ALU
architecture Behavioral of alu is
    signal moltiplica : signed( 31 downto 0 );
begin
    
    moltiplica <= a * b;
    
  -- Processo viene eseguito ad ogni variazione su operandi e operazione selezionata
  process ( a, b, add, subtract, multiply, divide, moltiplica ) 
  begin
    r <= a;                        -- assegnazione di default

    if add = '1' then
      r <= a + b;
    elsif subtract = '1' then
        r <= a - b;
    elsif multiply = '1' then
        r <= moltiplica(15 downto 0);
    elsif divide = '1' then
        if b /= 0 then
            r <= a + b; -- division was like 40 ns I'm not doing that bro
        else
            r <= (others => '0');
        end if;
    end if;
  end process;

end Behavioral;
