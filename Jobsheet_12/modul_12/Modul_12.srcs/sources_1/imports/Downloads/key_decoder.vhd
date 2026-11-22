library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Tugas 1: scan code -> ASCII.  Tugas 2: logika make/break code.
-- Versi semua tombol: LED menyala untuk tombol apa pun (termasuk numpad,
-- Shift/Ctrl/Alt, F1-F12, dan tombol extended seperti panah).
entity key_decoder is
    Port ( clk       : in  STD_LOGIC;
           scan_code : in  STD_LOGIC_VECTOR (7 downto 0);
           data_ready: in  STD_LOGIC;
           last_code : out STD_LOGIC_VECTOR (7 downto 0);   -- make code terakhir
           ascii     : out STD_LOGIC_VECTOR (7 downto 0);   -- ASCII dari tombol terakhir (00 jika tidak ada)
           key_down  : out STD_LOGIC );                     -- '1' selama ada tombol ditekan
end key_decoder;

architecture Behavioral of key_decoder is
    signal break_flag : std_logic := '0';
    signal ext_flag   : std_logic := '0';
    signal code_reg   : std_logic_vector(7 downto 0) := (others => '0');
    signal ext_reg    : std_logic := '0';
    signal held_code  : std_logic_vector(7 downto 0) := (others => '0');
    signal held_ext   : std_logic := '0';
    signal down_reg   : std_logic := '0';

    function to_ascii(sc : std_logic_vector(7 downto 0); ext : std_logic)
             return std_logic_vector is
    begin
        if ext = '1' then
            case sc is
                when x"5A" => return x"0D";   -- Enter (numpad)
                when x"4A" => return x"2F";   -- / (numpad)
                when others => return x"00";
            end case;
        else
            case sc is
                -- Huruf A-Z (Scan Code Set 2)
                when x"1C" => return x"41";  when x"32" => return x"42";
                when x"21" => return x"43";  when x"23" => return x"44";
                when x"24" => return x"45";  when x"2B" => return x"46";
                when x"34" => return x"47";  when x"33" => return x"48";
                when x"43" => return x"49";  when x"3B" => return x"4A";
                when x"42" => return x"4B";  when x"4B" => return x"4C";
                when x"3A" => return x"4D";  when x"31" => return x"4E";
                when x"44" => return x"4F";  when x"4D" => return x"50";
                when x"15" => return x"51";  when x"2D" => return x"52";
                when x"1B" => return x"53";  when x"2C" => return x"54";
                when x"3C" => return x"55";  when x"2A" => return x"56";
                when x"1D" => return x"57";  when x"22" => return x"58";
                when x"35" => return x"59";  when x"1A" => return x"5A";
                -- Angka 0-9 (baris atas)
                when x"45" => return x"30";  when x"16" => return x"31";
                when x"1E" => return x"32";  when x"26" => return x"33";
                when x"25" => return x"34";  when x"2E" => return x"35";
                when x"36" => return x"36";  when x"3D" => return x"37";
                when x"3E" => return x"38";  when x"46" => return x"39";
                -- Tombol kontrol
                when x"29" => return x"20";  -- Space
                when x"5A" => return x"0D";  -- Enter
                when x"66" => return x"08";  -- Backspace
                when x"0D" => return x"09";  -- Tab
                when x"76" => return x"1B";  -- Esc
                -- Tanda baca (tanpa Shift)
                when x"0E" => return x"60";  -- `
                when x"4E" => return x"2D";  -- -
                when x"55" => return x"3D";  -- =
                when x"54" => return x"5B";  -- [
                when x"5B" => return x"5D";  -- ]
                when x"5D" => return x"5C";  -- \
                when x"4C" => return x"3B";  -- ;
                when x"52" => return x"27";  -- '
                when x"41" => return x"2C";  -- ,
                when x"49" => return x"2E";  -- .
                when x"4A" => return x"2F";  -- /
                -- Numpad
                when x"70" => return x"30";  when x"69" => return x"31";
                when x"72" => return x"32";  when x"7A" => return x"33";
                when x"6B" => return x"34";  when x"73" => return x"35";
                when x"74" => return x"36";  when x"6C" => return x"37";
                when x"75" => return x"38";  when x"7D" => return x"39";
                when x"71" => return x"2E";  -- .
                when x"79" => return x"2B";  -- +
                when x"7B" => return x"2D";  -- -
                when x"7C" => return x"2A";  -- *
                when others => return x"00";
            end case;
        end if;
    end function;

    -- Kode tombol valid pada Set 2: 0x00-0x7F dan 0x83 (F7).
    -- Kode lain (mis. 0xAA, 0xFA) adalah respons keyboard, bukan tombol.
    function is_key(sc : std_logic_vector(7 downto 0)) return boolean is
    begin
        return (sc(7) = '0') or (sc = x"83");
    end function;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if data_ready = '1' then
                case scan_code is
                    when x"F0" =>                      -- break code: tombol akan dilepas
                        break_flag <= '1';
                    when x"E0" =>                      -- prefix tombol extended
                        ext_flag <= '1';
                    when others =>
                        if is_key(scan_code) then
                            if break_flag = '1' then   -- 0xF0 diikuti kode -> tombol dilepas
                                if scan_code = held_code and ext_flag = held_ext then
                                    down_reg <= '0';   -- padam hanya jika yang dilepas = yang ditahan
                                end if;
                            else                       -- make code -> tombol ditekan
                                code_reg  <= scan_code;
                                ext_reg   <= ext_flag;
                                held_code <= scan_code;
                                held_ext  <= ext_flag;
                                down_reg  <= '1';
                            end if;
                        end if;
                        break_flag <= '0';
                        ext_flag   <= '0';
                end case;
            end if;
        end if;
    end process;

    last_code <= code_reg;
    ascii     <= to_ascii(code_reg, ext_reg);
    key_down  <= down_reg;
end Behavioral;
