library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DATAPATH_ROT is
    port (
        RED     : out std_logic;
        GREEN   : out std_logic;
        BLUE    : out std_logic;
        CLK     : in  std_logic;  -- 100 MHz
        RESET_DATAPATH   : in  std_logic;
        FSM_OUT : in  std_logic_vector (1 downto 0)
    );
end DATAPATH_rot;

architecture DATAPATH_BODY of DATAPATH_ROT is

    -- Barvy RGB
    type array_3bit is array (0 to 7) of std_logic_vector(2 downto 0);
    signal COLOURS : array_3bit := (
        "000", "001", "011", "010",
        "110", "111", "101", "100"
    );

    signal COLOUR_POS : integer range 0 to 7;

begin

    --------------------------------------------------------------------
    -- FSM_PROC: posun barvy podle FSM_OUT
    --------------------------------------------------------------------
    FSM_PROC : process (CLK)
    begin
        if rising_edge(CLK) then
            if RESET_DATAPATH = '1' then
                COLOUR_POS <= 5;
            else
                if FSM_OUT = "01" then
                    COLOUR_POS <= (COLOUR_POS + 1) mod 8;
                elsif FSM_OUT = "00" then
                    COLOUR_POS <= (COLOUR_POS + 7) mod 8;
                else
                    COLOUR_POS <= COLOUR_POS;
                end if;
            end if;
        end if;
    end process;

    --------------------------------------------------------------------
    -- RGB_OUTPUTS: přiřazení výstupů podle COLOUR_POS
    --------------------------------------------------------------------
    RGB_OUTPUTS : process (COLOUR_POS)
    begin
        RED   <= COLOURS(COLOUR_POS)(2);
        GREEN <= COLOURS(COLOUR_POS)(1);
        BLUE  <= COLOURS(COLOUR_POS)(0);
    end process;

end DATAPATH_BODY;

