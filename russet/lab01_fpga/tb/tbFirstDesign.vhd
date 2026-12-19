library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tbFirstDesign is
end tbFirstDesign;

architecture Behavioral of tbFirstDesign is

  component first_design
    Port (
      a, b, c    : in  std_logic;
      y0, y1, y2 : out std_logic;
      y_func     : out std_logic
    );
  end component;

  signal a, b, c    : std_logic := '0';
  signal y0, y1, y2 : std_logic;
  signal y_func     : std_logic;

begin

  uut : first_design
    port map (
      a      => a,
      b      => b,
      c      => c,
      y0     => y0,
      y1     => y1,
      y2     => y2,
      y_func => y_func
    );

  stim_proc : process
    variable v : std_logic_vector(2 downto 0);
  begin
    for i in 0 to 7 loop
      v := std_logic_vector(to_unsigned(i, 3));
      a <= v(2);
      b <= v(1);
      c <= v(0);
      wait for 10 ns;

      assert y0 = a and y1 = b and y2 = c
        report "copy outputs wrong" severity error;
      assert y_func = (a xor b xor c)
        report "y_func wrong" severity error;
    end loop;

    wait;
  end process;

end Behavioral;