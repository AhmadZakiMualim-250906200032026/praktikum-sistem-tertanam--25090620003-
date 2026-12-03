library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.bcd7seg_pkg.all;

entity tb_bcd7seg is end tb_bcd7seg;

architecture sim of tb_bcd7seg is
begin
    process
        variable d : STD_LOGIC_VECTOR(3 downto 0);
    begin
        for i in 0 to 9 loop
            d := STD_LOGIC_VECTOR(to_unsigned(i, 4));
            assert seg_to_bcd(bcd_to_seg(d)) = d
                report "Round-trip GAGAL untuk digit " & integer'image(i)
                severity error;
        end loop;
        report "tb_bcd7seg selesai" severity note;
        wait;
    end process;
end sim;