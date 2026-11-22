library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ps2_receiver is
    Port ( clk        : in  STD_LOGIC;                      -- clock sistem 100 MHz
           ps2_clk    : in  STD_LOGIC;                      -- dari PIC24 (via port USB HID)
           ps2_data   : in  STD_LOGIC;
           scan_code  : out STD_LOGIC_VECTOR (7 downto 0);
           data_ready : out STD_LOGIC );                    -- pulsa 1 siklus saat scan_code valid
end ps2_receiver;

architecture Behavioral of ps2_receiver is
    constant TIMEOUT : integer := 200000;                   -- 2 ms @ 100 MHz

    -- Synchronizer: ps2_clk 3 tingkat (deteksi tepi turun), ps2_data 2 tingkat
    signal clk_ff1, clk_ff2, clk_ff3 : STD_LOGIC := '1';
    signal data_ff1, data_ff2        : STD_LOGIC := '1';
    signal ps2_fall    : STD_LOGIC;
    signal shift_reg   : STD_LOGIC_VECTOR (10 downto 0) := (others => '1');
    signal bit_cnt     : integer range 0 to 10 := 0;
    signal timeout_cnt : integer range 0 to TIMEOUT := 0;
    signal parity_calc : STD_LOGIC;
begin
    -- Sinkronisasi sinyal asinkron dari mikrokontroler PIC24
    process(clk)
    begin
        if rising_edge(clk) then
            clk_ff1  <= ps2_clk;  clk_ff2 <= clk_ff1;  clk_ff3 <= clk_ff2;
            data_ff1 <= ps2_data; data_ff2 <= data_ff1;
        end if;
    end process;

    -- Deteksi tepi turun ps2_clk
    ps2_fall <= clk_ff3 and not clk_ff2;

    -- Odd parity: jumlah '1' pada 8 bit data + bit parity harus ganjil
    parity_calc <= shift_reg(1) xor shift_reg(2) xor shift_reg(3) xor shift_reg(4) xor
                   shift_reg(5) xor shift_reg(6) xor shift_reg(7) xor shift_reg(8) xor
                   shift_reg(9);

    process(clk)
    begin
        if rising_edge(clk) then
            data_ready <= '0';
            if ps2_fall = '1' then
                timeout_cnt <= 0;
                shift_reg(bit_cnt) <= data_ff2;
                if bit_cnt = 10 then
                    bit_cnt <= 0;
                    -- shift_reg(0)=start, (8 downto 1)=data(LSB..MSB), (9)=parity, (10)=stop
                    if shift_reg(0) = '0' and data_ff2 = '1' and parity_calc = '1' then
                        scan_code  <= shift_reg(8 downto 1);
                        data_ready <= '1';
                    end if;
                else
                    bit_cnt <= bit_cnt + 1;
                end if;
            else
                -- Jika clock berhenti terlalu lama di tengah frame, mulai ulang
                if timeout_cnt = TIMEOUT then
                    bit_cnt <= 0;
                else
                    timeout_cnt <= timeout_cnt + 1;
                end if;
            end if;
        end if;
    end process;
end Behavioral;
