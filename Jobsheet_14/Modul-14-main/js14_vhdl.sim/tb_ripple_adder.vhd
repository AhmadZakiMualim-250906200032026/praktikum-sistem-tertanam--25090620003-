library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ripple_adder is end tb_ripple_adder;

architecture sim of tb_ripple_adder is

    -- procedure pemeriksa yang reusable untuk N berapa pun
    procedure check(a, b : in STD_LOGIC_VECTOR;
                    cin  : in STD_LOGIC;
                    sum  : in STD_LOGIC_VECTOR;
                    cout : in STD_LOGIC;
                    tag  : in string) is
        variable expected, got : integer;
    begin
        expected := to_integer(unsigned(a)) + to_integer(unsigned(b));
        if cin = '1' then expected := expected + 1; end if;
        got := to_integer(unsigned(sum));
        if cout = '1' then got := got + 2**sum'length; end if;
        assert got = expected
            report tag & ": hasil salah, harapan=" & integer'image(expected) &
                   " didapat=" & integer'image(got)
            severity error;
    end procedure;

    signal a4,  b4,  s4  : STD_LOGIC_VECTOR(3 downto 0)  := (others => '0');
    signal a8,  b8,  s8  : STD_LOGIC_VECTOR(7 downto 0)  := (others => '0');
    signal a16, b16, s16 : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal cin           : STD_LOGIC := '0';
    signal co4, co8, co16: STD_LOGIC;

begin
    DUT4  : entity work.ripple_adder_n generic map (N => 4)
            port map (a => a4,  b => b4,  cin => cin, sum => s4,  cout => co4);
    DUT8  : entity work.ripple_adder_n generic map (N => 8)
            port map (a => a8,  b => b8,  cin => cin, sum => s8,  cout => co8);
    DUT16 : entity work.ripple_adder_n generic map (N => 16)
            port map (a => a16, b => b16, cin => cin, sum => s16, cout => co16);

    stim : process
        variable v16 : integer;
    begin
        -- kasus pojok
        a4 <= (others => '1'); b4 <= x"1"; a8 <= (others => '1'); b8 <= x"01";
        a16 <= (others => '1'); b16 <= x"0001"; cin <= '0';
        wait for 10 ns;
        check(a4, b4, cin, s4, co4, "N=4 pojok");
        check(a8, b8, cin, s8, co8, "N=8 pojok");
        check(a16, b16, cin, s16, co16, "N=16 pojok");

        -- uji menyeluruh N=4 (semua kombinasi)
        for i in 0 to 15 loop
            for j in 0 to 15 loop
                for c in 0 to 1 loop
                    a4 <= STD_LOGIC_VECTOR(to_unsigned(i, 4));
                    b4 <= STD_LOGIC_VECTOR(to_unsigned(j, 4));
                    if c = 1 then cin <= '1'; else cin <= '0'; end if;
                    wait for 5 ns;
                    check(a4, b4, cin, s4, co4, "N=4");
                end loop;
            end loop;
        end loop;

        -- uji pseudo-acak N=8 dan N=16
        for k in 1 to 2000 loop
            v16 := (k * 7919) mod 65536;
            a16 <= STD_LOGIC_VECTOR(to_unsigned(v16, 16));
            b16 <= STD_LOGIC_VECTOR(to_unsigned((k * 104729) mod 65536, 16));
            a8  <= STD_LOGIC_VECTOR(to_unsigned(v16 mod 256, 8));
            b8  <= STD_LOGIC_VECTOR(to_unsigned((k * 31) mod 256, 8));
            if (k mod 2) = 0 then cin <= '1'; else cin <= '0'; end if;
            wait for 5 ns;
            check(a8,  b8,  cin, s8,  co8,  "N=8");
            check(a16, b16, cin, s16, co16, "N=16");
        end loop;

        report "SIMULASI SELESAI - jika tidak ada error di atas, semua benar" severity note;
        wait;
    end process;
end sim;