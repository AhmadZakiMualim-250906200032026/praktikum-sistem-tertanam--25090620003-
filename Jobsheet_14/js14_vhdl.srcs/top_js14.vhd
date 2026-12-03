library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top_js14 is
    Port ( sw  : in  STD_LOGIC_VECTOR(3 downto 0);
           seg : out STD_LOGIC_VECTOR(6 downto 0);
           an  : out STD_LOGIC_VECTOR(3 downto 0) );
end top_js14;

architecture Structural of top_js14 is
begin
    an <= "1110";  -- hanya digit paling kanan aktif
    U1: entity work.seven_seg_driver port map (digit => sw, seg => seg);
end Structural;