library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_adder32 is end tb_adder32;

architecture sim of tb_adder32 is
    signal a, b, s  : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal cin, cout : STD_LOGIC := '0';
begin
    DUT: entity work.ripple_adder_n
        generic map (N => 32)
        port map (a => a, b => b, cin => cin, sum => s, cout => cout);

    process
        procedure uji(va, vb : in unsigned(31 downto 0); vc : in STD_LOGIC) is
            variable hasil : unsigned(32 downto 0);
        begin
            a <= STD_LOGIC_VECTOR(va);
            b <= STD_LOGIC_VECTOR(vb);
            cin <= vc;
            wait for 10 ns;
            hasil := resize(va, 33) + resize(vb, 33);
            if vc = '1' then hasil := hasil + 1; end if;
            assert (cout & s) = STD_LOGIC_VECTOR(hasil)
                report "N=32: hasil salah" severity error;
        end procedure;
    begin
        uji(x"00000000", x"00000000", '0');
        uji(x"00000001", x"00000002", '0');
        uji(x"12345678", x"9ABCDEF0", '0');
        uji(x"80000000", x"80000000", '0');
        uji(x"FFFFFFFF", x"00000001", '0');
        uji(x"FFFFFFFF", x"FFFFFFFF", '1');
        report "tb_adder32 selesai, semua kasus benar" severity note;
        wait;
    end process;
end sim;