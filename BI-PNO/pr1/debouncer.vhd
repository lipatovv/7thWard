library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.all;
entity DEBOUNCER is
port (
    CLK     : in std_logic;
    RESET   : in std_logic;
    BTN_IN  : in std_logic;
    BTN_OUT : out std_logic 
);
end entity DEBOUNCER;

architecture DEBOUNCER_BODY of DEBOUNCER is
begin
    DEBOUNCE : process (CLK)
        variable CNT : signed (18 downto 0);
    begin
        if CLK = '1' and CLK'event then
            if RESET = '1' then
                CNT := (others => '0');
                BTN_OUT <= '0';
            elsif BTN_IN = '0' then
                if CNT = 0 then
                    BTN_OUT <= '0';
                else
                    CNT := CNT - 1;
                end if;
            else -- BTN_IN = '1'
                if CNT = -1 then
                    BTN_OUT <= '1';
                else
                    CNT := CNT + 1;
                end if;
            end if;
        end if; 
    end process DEBOUNCE;
end architecture DEBOUNCER_BODY;