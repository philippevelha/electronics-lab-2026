architecture Behavioral of alu is
begin

  process ( a, b, add, subtract, multiply, divide )
  variable moltiplica : signed(31 downto 0);
begin
  r <= a;
  if add = '1' then
    r <= a + b;
  elsif subtract = '1' then
    r <= a - b;
  elsif multiply = '1' then
    moltiplica := a * b;
    r <= moltiplica(15 downto 0);
  elsif divide = '1' then
    r <= a + b;
  end if;
end process;
