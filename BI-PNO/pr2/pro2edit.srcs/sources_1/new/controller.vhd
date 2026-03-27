library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity CONTROLLER is
port (
        CLK             : in      std_logic;
        RESET           : in      std_logic;
        RESET_DATAPATH  : out     std_logic;             
        CS              : out     std_logic;
        EN_SCK          : in      std_logic;
        SHIFT_EN        : out     std_logic;
        LATCH_Y         : out     std_logic
      );
      
end CONTROLLER;

architecture CONTROLLER_BODY of CONTROLLER is
    type   T_STAV is (IDLE, START, SHIFT, STOP);
    signal STAV, DALSI_STAV : T_STAV;
    --counter
    signal CNT : unsigned(4 downto 0) := to_unsigned(15, 5);
--  signal DONE_i :std_logic := '0';
    signal LOAD_CNT : std_logic := '0';
    signal EN : std_logic := '0';
    signal IDONE : std_logic := '0';
begin

    COUNTER : process (CLK)
    begin
        if rising_edge(CLK) and EN_SCK = '1' then
            if LOAD_CNT = '1' then
                CNT <= to_unsigned(15, 5);
            elsif EN = '1' then
                CNT <= CNT - 1;
            end if;
        end if;
    end process ;
    
    IDONE <= '1' when CNT = 0 else '0';
    
    REG_STATE : process (CLK)
    begin
        if rising_edge(CLK) and EN_SCK = '1' then
            if RESET = '1' then
                STAV <= IDLE;
            else
                STAV <= DALSI_STAV;
            end if;
        end if;
    end process REG_STATE; 
	
	TRANSITIONS : process (STAV, IDONE)  
    begin
        case STAV is
            when IDLE => DALSI_STAV <= START;
            when START => DALSI_STAV <= SHIFT;                                           
            when SHIFT  => if IDONE = '0' then
                             DALSI_STAV <= SHIFT;
                          else
                             DALSI_STAV <= STOP;
                          end if;
            when others => DALSI_STAV <= IDLE;
      end case;
    end process TRANSITIONS;
    
    OUTPUTS : process (STAV, IDONE)
    begin
    CS        <= '1';
--    EN_SCK    <= '0';
    LOAD_CNT  <= '0';
    SHIFT_EN  <= '0';
    LATCH_Y   <= '0';          
    EN        <= '0';
    RESET_DATAPATH <= '0';
        case STAV is
            when IDLE       => CS               <= '1';    
--                               LATCH_Y          <= '1';
                               RESET_DATAPATH   <= '1';
            when START      => CS               <= '0';
                               LOAD_CNT         <= '1';
            when SHIFT      => CS               <= '0';
--                               EN_SCK           <= '1';
                               EN               <= '1';
                               if IDONE = '0' then
                                    SHIFT_EN <= '1';
                               else
                                    SHIFT_EN <= '0';
            end if;
            when STOP       => CS               <= '1';
                               LATCH_Y          <= '1'; 
            when others     => CS               <= '1';
        end case;
     end process OUTPUTS;

end CONTROLLER_BODY;
