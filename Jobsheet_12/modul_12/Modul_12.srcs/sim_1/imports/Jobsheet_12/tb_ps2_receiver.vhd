library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_ps2_receiver is
end tb_ps2_receiver;

architecture sim of tb_ps2_receiver is
    signal clk        : std_logic := '0';
    signal ps2_clk    : std_logic := '1';
    signal ps2_data   : std_logic := '1';
    signal scan_code  : std_logic_vector(7 downto 0);
    signal data_ready : std_logic;

    signal captured   : std_logic_vector(7 downto 0) := (others => '0');
    signal rx_count   : integer := 0;
begin
    clk <= not clk after 5 ns;               -- 100 MHz

    uut: entity work.ps2_receiver
        port map (clk => clk, ps2_clk => ps2_clk, ps2_data => ps2_data,
                  scan_code => scan_code, data_ready => data_ready);

    -- Monitor: tangkap scan_code setiap data_ready = '1'
    process(clk)
    begin
        if rising_edge(clk) then
            if data_ready = '1' then
                captured <= scan_code;
                rx_count <= rx_count + 1;
            end if;
        end if;
    end process;

    stim: process
        -- Kirim 1 frame PS/2 (11 bit), periode clock tiruan 60 us (~16,7 kHz)
        procedure send_byte(d : in std_logic_vector(7 downto 0);
                            bad_parity : in boolean := false) is
            variable p     : std_logic := '1';
            variable frame : std_logic_vector(10 downto 0);
        begin
            for i in 0 to 7 loop
                p := p xor d(i);             -- p = bit odd parity
            end loop;
            if bad_parity then
                p := not p;
            end if;
            frame(0)          := '0';        -- start
            frame(8 downto 1) := d;          -- data (LSB dulu)
            frame(9)          := p;          -- parity
            frame(10)         := '1';        -- stop
            for i in 0 to 10 loop
                ps2_data <= frame(i);        -- data berubah saat clock tinggi
                wait for 15 us;
                ps2_clk  <= '0';             -- tepi turun: data disampel
                wait for 30 us;
                ps2_clk  <= '1';
                wait for 15 us;
            end loop;
            ps2_data <= '1';
        end procedure;
    begin
        wait for 1 us;

        -- Tes 1: make code tombol 'A' (0x1C)
        send_byte(x"1C");
        wait for 1 us;
        assert rx_count = 1 report "GAGAL: data_ready tidak muncul untuk 0x1C" severity error;
        assert captured = x"1C" report "GAGAL: scan_code bukan 0x1C" severity error;

        -- Tes 2: break code (0xF0 lalu 0x1C)
        send_byte(x"F0");
        wait for 1 us;
        assert captured = x"F0" report "GAGAL: scan_code bukan 0xF0" severity error;
        send_byte(x"1C");
        wait for 1 us;
        assert rx_count = 3 report "GAGAL: jumlah byte diterima bukan 3" severity error;
        assert captured = x"1C" report "GAGAL: scan_code akhir bukan 0x1C" severity error;

        -- Tes 3: frame dengan parity salah harus ditolak
        send_byte(x"55", true);
        wait for 1 us;
        assert rx_count = 3 report "GAGAL: frame parity salah tidak ditolak" severity error;

        report "SIMULASI SELESAI - semua assert diperiksa" severity note;
        wait;
    end process;
end sim;