
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    Port (
        a        : in  signed(15 downto 0);
        b        : in  signed(15 downto 0);
        add      : in  std_logic;
        subtract : in  std_logic;
        multiply : in  std_logic;
        divide   : in  std_logic;
        r        : out signed(15 downto 0)
    );
end alu;

architecture Behavioral of alu is

begin

    process(a, b, add, subtract, multiply, divide)
    begin

        r <= a;

        if add = '1' then
            r <= a + b;

        elsif subtract = '1' then
            r <= a - b;

        elsif multiply = '1' then
            r <= resize(a * b, 16);

        elsif divide = '1' then
            if b /= 0 then
                r <= a / b;
            else
                r <= (others => '0');
            end if;

        end if;

    end process;

end Behavioral;

