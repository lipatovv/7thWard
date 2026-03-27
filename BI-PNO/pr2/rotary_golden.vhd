library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ROTARY_E is
   port 
   (
      ROTARY : in  std_logic_vector (2 downto 0);   -- rotary button  (left, right, push)
      RED    : out std_logic;
      GREEN  : out std_logic;
      BLUE   : out std_logic;
      CLK    : in  std_logic;                       -- 100 MHz
      RESET  : in  std_logic
   );
end ROTARY_E;

architecture SOFTWARE_MODEL of ROTARY_E is
    type state_t is (IDLE, R1, R2, R3, L1, L2, L3);
    signal state : state_t := IDLE;
    
    type COLOR_ARRAY is array(0 to 7) of STD_LOGIC_VECTOR(2 downto 0);
    constant COLORS : COLOR_ARRAY := (
            0 => "000",
            1 => "001",
            2 => "011",
            3 => "010",
            4 => "110",
            5 => "111",
            6 => "101",
            7 => "100"
            );
    
    signal COLOR_INDEX : INTEGER range 0 to 7 := 0;
    signal rotary_sync : std_logic_vector(1 downto 0);
begin

    process(CLK, RESET)
    begin
        if RESET = '1' then
            state <= IDLE;
            COLOR_INDEX <= 5; 
        elsif rising_edge(CLK) then
            rotary_sync <= ROTARY(2 downto 1); 

            case state is
                when IDLE =>
                    if rotary_sync = "01" then 
                        state <= L1; 
                    elsif rotary_sync = "10" then 
                        state <= R1;
                    end if;
                    
                -- (CW  TB: 11 -> 10 -> 00 -> 01 -> 11)
                when R1 => 
                    if rotary_sync = "00" then 
                        state <= R2;
                    elsif rotary_sync = "11" then 
                        state <= IDLE; 
                    end if;
                when R2 =>
                    if rotary_sync = "01" then 
                        state <= R3;
                    elsif rotary_sync = "10" then 
                        state <= R1; 
                    end if;
                when R3 =>
                    if rotary_sync = "11" then
                        COLOR_INDEX <= (COLOR_INDEX + 1) mod 8;
                        state <= IDLE;
                    elsif rotary_sync = "00" then 
                        state <= R2; 
                    end if;

                -- (CCW TB: 11 -> 01 -> 00 -> 10 -> 11)
                when L1 =>
                    if rotary_sync = "00" then 
                        state <= L2;
                    elsif rotary_sync = "11" then 
                        state <= IDLE; 
                    end if;
                when L2 =>
                    if rotary_sync = "10" then 
                        state <= L3;
                    elsif rotary_sync = "01" then 
                        state <= L1; 
                    end if;
                when L3 =>
                    if rotary_sync = "11" then
                        COLOR_INDEX <= (COLOR_INDEX - 1 + 8) mod 8;
                        state <= IDLE;
                    elsif rotary_sync = "00" then 
                        state <= L2; 
                    end if;
            end case;
        end if;
    end process;

    RED   <= COLORS(COLOR_INDEX)(2);
    GREEN <= COLORS(COLOR_INDEX)(1);
    BLUE  <= COLORS(COLOR_INDEX)(0);
    
end SOFTWARE_MODEL;
