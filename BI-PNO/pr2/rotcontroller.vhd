library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity CONTROLLER_ROT is
    port (
        ROTARY  : in  std_logic_vector(2 downto 0); -- Rotary encoder (A, B, push)
        CLK     : in  std_logic;                    -- 100 MHz
        RESET   : in  std_logic;
        FSM_OUT : out std_logic_vector(1 downto 0);
        RESET_DATAPATH : out std_logic
    );
end CONTROLLER_rot;

architecture CONTROLLER_BODY of CONTROLLER_ROT is

    type T_STATE is (START, RES, R1, R2, R3, L1, L2, L3);

    signal STATE, NEXT_STATE : T_STATE;
    signal AB_CUR            : std_logic_vector(1 downto 0);

begin

    --------------------------------------------------------------------
    -- SYNC_PROC: synchronizace vstupů z rotačního enkodéru
    --------------------------------------------------------------------
    SYNC_PROC : process (CLK)
    begin
        if rising_edge(CLK) then
            AB_CUR <= ROTARY(2 downto 1);
        end if;
    end process;

    --------------------------------------------------------------------
    -- TRANSITIONS: výpočet dalšího stavu
    --------------------------------------------------------------------
    TRANSITIONS : process (STATE, AB_CUR)
    begin
        NEXT_STATE <= STATE;
        RESET_DATAPATH <= '0';

        case STATE is
            when RES =>
                RESET_DATAPATH <= '1';
                NEXT_STATE <= START;            
            when START => 
                if AB_CUR = "10" then
                    NEXT_STATE <= R1;
                    elsif AB_CUR = "01" then
                    NEXT_STATE <= L1;
                    end if;
            when R1 =>
                if AB_CUR = "00" then
                    NEXT_STATE <= R2;
                elsif AB_CUR = "11" then
                    NEXT_STATE <= START;
                end if;

            when R2 =>
                if AB_CUR = "01" then
                    NEXT_STATE <= R3;
                elsif AB_CUR = "10" then
                    NEXT_STATE <= R1;
                end if;

            when R3 =>
                if AB_CUR = "11" then
                    NEXT_STATE <= START;
                elsif AB_CUR = "00" then
                    NEXT_STATE <= R2;
                end if;

            when L1 =>
                if AB_CUR = "00" then
                    NEXT_STATE <= L2;
                elsif AB_CUR = "11" then
                    NEXT_STATE <= START;
                end if;

            when L2 =>
                if AB_CUR = "10" then
                    NEXT_STATE <= L3;
                elsif AB_CUR = "01" then
                    NEXT_STATE <= L1;
                end if;

            when L3 =>
                if AB_CUR = "11" then
                    NEXT_STATE <= START;
                elsif AB_CUR = "00" then
                    NEXT_STATE <= L2;
                end if;
        end case;
    end process;

    --------------------------------------------------------------------
    -- FSM_PROC: aktualizace stavu a generování FSM_OUT
    --------------------------------------------------------------------
    FSM_PROC : process (CLK)
    begin
        if rising_edge(CLK) then
            if RESET = '1' then
                STATE   <= RES;
                FSM_OUT <= "10";
            else
                STATE <= NEXT_STATE;

                -- FULL_STEP detekce
                if (STATE = R3) and (AB_CUR = "11") then
                    FSM_OUT <= "01";
                elsif (STATE = L3) and (AB_CUR = "11") then
                    FSM_OUT <= "00";
                else FSM_OUT <= "10";
                end if;
            end if;
        end if;
    end process;

end CONTROLLER_BODY;

