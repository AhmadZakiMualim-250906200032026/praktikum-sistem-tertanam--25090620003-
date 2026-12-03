library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.bcd7seg_pkg.all;

entity tb_seg_to_bcd is end tb_seg_to_bcd;

architecture sim of tb_seg_to_bcd is
    signal digit : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal seg   : STD_LOGIC_VECTOR(6 downto 0);
    signal back  : STD_LOGIC_VECTOR(3 downto 0);
begin
    seg  <= bcd_to_seg(digit);
    back <= seg_to_bcd(seg);

    process
    begin
        for i in 0 to 9 loop
            digit <= STD_LOGIC_VECTOR(to_unsigned(i, 4));
            wait for 10 ns;
            assert back = digit
                report "Round-trip GAGAL untuk digit " & integer'image(i)
                severity error;
        end loop;
        report "tb_seg_to_bcd selesai, semua digit benar" severity note;
        wait;
    end process;
end sim;