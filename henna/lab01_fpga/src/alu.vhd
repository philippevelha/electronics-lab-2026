library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- ALU entity definition: inputs must take the sign into account!
entity alu is
  Port (
    a : in signed(15 downto 0); -- first operand: previous result, from the accumulator
    b : in signed(15 downto 0); -- second operand: number set on the switches
    add : in std_logic;         -- '1' = r is a + b
    subtract : in std_logic;    -- '1' = r is a - b
    multiply : in std_logic;    -- '1' = r is a * b (only the lowest 16 bits)
    divide : in std_logic;      -- '1' = division
    r : out signed(15 downto 0) -- result, goes to the accumulator input
  );
end alu;

-- Definizione architettura ALU
architecture Behavioral of alu is
  signal moltiplica : signed( 31 downto 0 );
begin

  -- Processo viene eseguito ad ogni variazione su operandi e operazione selezionata
  process ( a, b, add, subtract, multiply, divide, moltiplica ) begin
    r <= a;                        -- assegnazione di default

    if add = '1' then
      r <= a + b;
    elsif subtract = '1' then
      r <= a - b;
    elsif multiply = '1' then
      moltiplica <= a * b;
      r <= moltiplica(15 downto 0);     -- we can store only the lowest 16 bits
    elsif divide = '1' then
      r <= shift_right(a, 1);           -- simplified division      
    end if;
  end process;

end Behavioral;
