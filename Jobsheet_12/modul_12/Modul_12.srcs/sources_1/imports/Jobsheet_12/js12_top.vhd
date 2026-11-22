library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity js12_top is
    Port ( clk     : in  STD_LOGIC;
           PS2Clk  : in  STD_LOGIC;
           PS2Data : in  STD_LOGIC;
           seg     : out STD_LOGIC_VECTOR (6 downto 0);
           dp      : out STD_LOGIC;
           an      : out STD_LOGIC_VECTOR (3 downto 0);
           led     : out STD_LOGIC_VECTOR (0 downto 0) );
end js12_top;

architecture Behavioral of js12_top is
    signal scan_code  : std_logic_vector(7 downto 0);
    signal data_ready : std_logic;
    signal last_code  : std_logic_vector(7 downto 0);
    signal ascii      : std_logic_vector(7 downto 0);
    signal key_down   : std_logic;
    signal disp_value : std_logic_vector(15 downto 0);
begin
    u_rx : entity work.ps2_receiver
        port map (clk => clk, ps2_clk => PS2Clk, ps2_data => PS2Data,
                  scan_code => scan_code, data_ready => data_ready);

    u_dec : entity work.key_decoder
        port map (clk => clk, scan_code => scan_code, data_ready => data_ready,
                  last_code => last_code, ascii => ascii, key_down => key_down);

    -- Tampilan: [ASCII (2 digit)] [scan code make terakhir (2 digit)], mis. "41 1C" untuk 'A'
    disp_value <= ascii & last_code;

    u_seg : entity work.seg7_driver
        port map (clk => clk, value => disp_value, seg => seg, an => an);

    dp     <= '1';          -- titik desimal mati (aktif-rendah)
    led(0) <= key_down;     -- menyala selama tombol 'A' ditekan
end Behavioral;
