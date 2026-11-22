library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Testbench key_decoder: bukti simulasi Tugas 1 (scan code -> ASCII)
-- dan Tugas 2 (make code / break code -> led(0) = key_down).
-- Byte scan code dikirim langsung lewat pulsa data_ready (tanpa frame PS/2),
-- karena yang diuji hanya logika dekoder, bukan penerima.
entity tb_key_decoder is
end tb_key_decoder;

architecture sim of tb_key_decoder is
    signal clk        : std_logic := '0';
    signal scan_code  : std_logic_vector(7 downto 0) := (others => '0');
    signal data_ready : std_logic := '0';
    signal last_code  : std_logic_vector(7 downto 0);
    signal ascii      : std_logic_vector(7 downto 0);
    signal key_down   : std_logic;
begin
    clk <= not clk after 5 ns;   -- 100 MHz

    uut: entity work.key_decoder
        port map (clk => clk, scan_code => scan_code, data_ready => data_ready,
                  last_code => last_code, ascii => ascii, key_down => key_down);

    stim: process
        variable n_ok  : integer := 0;
        variable n_all : integer := 0;

        -- kirim satu byte scan code: data_ready naik satu siklus clock
        procedure send(b : std_logic_vector(7 downto 0)) is
        begin
            wait until falling_edge(clk);
            scan_code  <= b;
            data_ready <= '1';
            wait until falling_edge(clk);
            data_ready <= '0';
            wait for 50 ns;      -- jeda agar waveform mudah dibaca
        end procedure;

        procedure cek(ok : boolean; msg : string) is
        begin
            n_all := n_all + 1;
            if ok then
                n_ok := n_ok + 1;
            else
                report "GAGAL: " & msg severity error;
            end if;
        end procedure;

        -- tekan satu tombol (make code), cek, lepas (F0 + make code), cek
        procedure tekan_lepas(code, exp_ascii : std_logic_vector(7 downto 0); nama : string) is
        begin
            send(code);
            cek(last_code = code,  nama & ": last_code salah");
            cek(ascii = exp_ascii, nama & ": ascii salah");
            cek(key_down = '1',    nama & ": LED harus nyala saat ditekan");
            send(x"F0");
            send(code);
            cek(key_down = '0',    nama & ": LED harus padam saat dilepas");
        end procedure;
    begin
        wait for 100 ns;
        cek(key_down = '0', "kondisi awal: LED harus padam");
        cek(ascii = x"00",  "kondisi awal: ascii harus 00");

        -- ===== Tugas 1 dan 2: tombol biasa (sesuai Tabel 6) =====
        tekan_lepas(x"1C", x"41", "Tombol A");
        tekan_lepas(x"32", x"42", "Tombol B");
        tekan_lepas(x"1A", x"5A", "Tombol Z");
        tekan_lepas(x"45", x"30", "Tombol 0");
        tekan_lepas(x"16", x"31", "Tombol 1");
        tekan_lepas(x"46", x"39", "Tombol 9");
        tekan_lepas(x"29", x"20", "Space");
        tekan_lepas(x"5A", x"0D", "Enter");
        tekan_lepas(x"73", x"35", "Numpad 5");
        tekan_lepas(x"12", x"00", "Shift kiri");     -- tidak ada ASCII, LED tetap nyala

        -- ===== Tombol extended: panah atas (E0 75, lepas E0 F0 75) =====
        send(x"E0"); send(x"75");
        cek(last_code = x"75", "Panah atas: last_code salah");
        cek(ascii = x"00",     "Panah atas: ascii harus 00");
        cek(key_down = '1',    "Panah atas: LED harus nyala");
        send(x"E0"); send(x"F0"); send(x"75");
        cek(key_down = '0',    "Panah atas: LED harus padam saat dilepas");

        -- ===== Tombol extended: Enter numpad (E0 5A) =====
        send(x"E0"); send(x"5A");
        cek(ascii = x"0D",     "Enter numpad: ascii salah");
        cek(key_down = '1',    "Enter numpad: LED harus nyala");
        send(x"E0"); send(x"F0"); send(x"5A");
        cek(key_down = '0',    "Enter numpad: LED harus padam");

        -- ===== Tugas 2: tahan A, tekan B, lepas A, lepas B =====
        send(x"1C");
        send(x"32");
        send(x"F0"); send(x"1C");                    -- lepas A saat B masih ditahan
        cek(key_down = '1',    "Lepas A saat B ditahan: LED harus tetap nyala");
        cek(last_code = x"32", "Lepas A saat B ditahan: last_code harus 32 (B)");
        send(x"F0"); send(x"32");                    -- lepas B
        cek(key_down = '0',    "Lepas B: LED harus padam");

        -- ===== Tugas 2: key repeat (make code berulang tanpa break code) =====
        send(x"1C"); send(x"1C"); send(x"1C");
        cek(key_down = '1',    "Key repeat: LED harus tetap nyala");
        send(x"F0"); send(x"1C");
        cek(key_down = '0',    "Setelah key repeat dilepas: LED harus padam");

        -- ===== Kode respons keyboard (0xAA) harus diabaikan =====
        send(x"1C");
        send(x"AA");
        cek(key_down = '1',    "Kode AA: LED tidak boleh berubah");
        cek(last_code = x"1C", "Kode AA: last_code tidak boleh berubah");
        send(x"F0"); send(x"1C");
        cek(key_down = '0',    "Setelah kode AA: LED harus padam saat dilepas");

        report "SIMULASI SELESAI: " & integer'image(n_ok) & " dari " & integer'image(n_all)
               & " pemeriksaan lolos" severity note;
        wait;
    end process;
end sim;
