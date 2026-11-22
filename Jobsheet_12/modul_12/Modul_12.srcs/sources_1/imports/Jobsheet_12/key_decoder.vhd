library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Tugas 1: scan code -> ASCII.  Tugas 2: logika make/break code.
entity key_decoder is
    Port ( clk       : in  STD_LOGIC;
           scan_code : in  STD_LOGIC_VECTOR (7 downto 0);
           data_ready: in  STD_LOGIC;
           last_code : out STD_LOGIC_VECTOR (7 downto 0);   -- make code terakhir
           ascii     : out STD_LOGIC_VECTOR (7 downto 0);   -- ASCII dari make code terakhir
           key_down  : out STD_LOGIC );                     -- '1' selama tombol huruf A-Z ditekan
end key_decoder;

architecture Behavioral of key_decoder is
    signal held_code  : std_logic_vector(7 downto 0) := (others => '0');  -- huruf yang sedang ditahan
    signal break_flag : std_logic := '0';
    signal ext_flag   : std_logic := '0';
    signal code_reg   : std_logic_vector(7 downto 0) := (others => '0');
    signal down_reg   : std_logic := '0';

    function to_ascii(sc : std_logic_vector(7 downto 0)) return std_logic_vector is
    begin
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
            when others => return x"00";
        end case;
    end function;

    -- '1' jika scan code adalah huruf A-Z (ASCII 0x41-0x5A)
    function is_letter(sc : std_logic_vector(7 downto 0)) return boolean is
        variable a : std_logic_vector(7 downto 0);
    begin
        a := to_ascii(sc);
        return a(7 downto 5) = "010";
    end function;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if data_ready = '1' then
                case scan_code is
                    when x"F0" =>                      -- break code: tombol akan dilepas
                        break_flag <= '1';
                    when x"E0" =>                      -- prefix tombol extended: diabaikan
                        ext_flag <= '1';
                    when others =>
                        if ext_flag = '0' then
                            if break_flag = '1' then   -- 0xF0 diikuti kode -> tombol dilepas
                                if scan_code = held_code then
                                    down_reg <= '0';   -- hanya padam jika yang dilepas = yang ditahan
                                end if;
                            else                       -- make code -> tombol ditekan
                                code_reg <= scan_code;
                                if is_letter(scan_code) then
                                    held_code <= scan_code;
                                    down_reg  <= '1';
                                end if;
                            end if;
                        end if;
                        break_flag <= '0';
                        ext_flag   <= '0';
                end case;
            end if;
        end if;
    end process;

    last_code <= code_reg;
    ascii     <= to_ascii(code_reg);
    key_down  <= down_reg;
end Behavioral;