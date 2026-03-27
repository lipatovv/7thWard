library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity VGA is
   port (
      Y         : in  std_logic_vector (7 downto 0);
      RED       : in  std_logic;
      GREEN     : in  std_logic;
      BLUE      : in  std_logic;
      VGA_RED   : out std_logic := '0';
      VGA_GREEN : out std_logic := '0';
      VGA_BLUE  : out std_logic := '0';
      VGA_HSYNC : out std_logic := '0';
      VGA_VSYNC : out std_logic := '0';
      CLK       : in  std_logic; -- 100 MHz
      RESET     : in  std_logic
   );
end VGA;

architecture VGA_BODY of VGA is
    signal PIXEL_TICK_CTR : integer range 0 to 3 := 0;
    signal PIXEL_EN       : std_logic := '0';

    signal LINE_NUM : integer := 0;
    signal COL_NUM  : integer := 0;
    
    constant LINE_CNT   : integer := 525;
    constant COL_CNT    : integer := 800;

    constant H_SYNC_START : integer := 640 + 16;       -- 656
    constant H_SYNC_END   : integer := 640 + 16 + 96;  -- 752
    constant V_SYNC_START : integer := 480 + 10;       -- 490
    constant V_SYNC_END   : integer := 480 + 10 + 2;   -- 492

begin

    PIXEL_TICK_GEN : process(CLK)
    begin
        if rising_edge(CLK) then
            if PIXEL_TICK_CTR = 3 then
                PIXEL_TICK_CTR <= 0;
                PIXEL_EN <= '1';
            else
                PIXEL_TICK_CTR <= PIXEL_TICK_CTR + 1;
                PIXEL_EN <= '0';
            end if;
        end if;
    end process;

    COUNTERS_PROC : process(CLK)
    begin
        if rising_edge(CLK) then
            if RESET = '1' then
                COL_NUM <= 0;
                LINE_NUM <= 0;
            elsif PIXEL_EN = '1' then
                if COL_NUM = COL_CNT-1 then
                    COL_NUM <= 0;
                    if LINE_NUM = LINE_CNT-1 then
                        LINE_NUM <= 0;
                    else
                        LINE_NUM <= LINE_NUM + 1;
                    end if;
                else
                    COL_NUM <= COL_NUM + 1;
                end if;
            end if;
        end if;
    end process;

    SYNC_OUT_GEN : process(CLK)
    begin
        if rising_edge(CLK) then
            if COL_NUM >= H_SYNC_START and COL_NUM < H_SYNC_END then
                VGA_HSYNC <= '0';
            else
                VGA_HSYNC <= '1';
            end if;

            if LINE_NUM >= V_SYNC_START and LINE_NUM < V_SYNC_END then
                VGA_VSYNC <= '0';
            else
                VGA_VSYNC <= '1';
            end if;
        end if;
    end process;

    PIXEL_OUT_GEN : process(CLK)
    begin
        if rising_edge(CLK) then
            if LINE_NUM >= 480 or COL_NUM >= 640 then
                VGA_RED   <= '0';
                VGA_GREEN <= '0';
                VGA_BLUE  <= '0';
            else
                if (COL_NUM >= 310 and COL_NUM < 330) and 
                   (LINE_NUM >= to_integer(unsigned(Y)) and LINE_NUM <= to_integer(unsigned(Y)) + 20) then
                    VGA_RED   <= RED;
                    VGA_GREEN <= GREEN;
                    VGA_BLUE  <= BLUE;
                else
                    VGA_RED   <= '0';
                    VGA_GREEN <= '0';
                    VGA_BLUE  <= '0';
                end if;
            end if;
        end if;
    end process;

end VGA_BODY;
