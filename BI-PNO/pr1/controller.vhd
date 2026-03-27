library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.all;

entity CONTROLLER is
port (
      BTN0            : in  std_logic;
      BTN1            : in  std_logic;
      CLK             : in  std_logic;
      RESET           : in  std_logic;             
      MULT            : out std_logic;
      RST_ALL         : out std_logic;
      LOAD_A          : out std_logic;
      LOAD_B          : out std_logic;
      RESET_DATAPATH  : out std_logic        
      );
end CONTROLLER;

architecture CONTROLLER_BODY of CONTROLLER is
    type   T_STAV is (RST_STATE, CEKEJ_A, NAHRAJ_A, CEKEJ_B, NAHRAJ_B, NASOB);
    signal STAV, DALSI_STAV : T_STAV;
    --counter
    signal CNT : unsigned(3 downto 0) := (others => '0');
    signal DONE_i :std_logic := '0';
    signal LOAD_CNT : std_logic := '0';
    signal EN : std_logic := '0';
    signal DONE : std_logic := '0';

begin

    COUNTER : process (CLK)
    begin
        if CLK = '1' and CLK'event then
            if LOAD_CNT = '1' then
                CNT <= to_unsigned(8, 4);
            elsif EN = '1' then
                CNT <= CNT - 1;
            end if;
        end if;
    end process ;
    
    DONE_MULT : process (CNT)
    begin 
        if CNT = 0 then 
            DONE <= '1';
        else
            DONE <= '0';
        end if;
    end process;
    

    REG_STATE : process (CLK)
    begin
        if CLK = '1' and CLK'event then
            if RESET = '1' then
                STAV <= RST_STATE;
            else
                STAV <= DALSI_STAV;
            end if;
        end if;
    end process REG_STATE; 
    
    TRANSITIONS : process (STAV, BTN0, BTN1, DONE)  
    begin
        case STAV is
            when RST_STATE => DALSI_STAV <= CEKEJ_A;
            when CEKEJ_A => if BTN0 = '0' then
                                DALSI_STAV <= CEKEJ_A;                                 
                            else
                                DALSI_STAV <= NAHRAJ_A;
                            end if;
            when NAHRAJ_A => DALSI_STAV <= CEKEJ_B;                    
            when CEKEJ_B  => if BTN1 = '0' then
                             DALSI_STAV <= CEKEJ_B;
                          else
                             DALSI_STAV <= NAHRAJ_B;
                          end if;
            when NAHRAJ_B => DALSI_STAV <= NASOB;
            when NASOB    => if DONE = '0' then
                             DALSI_STAV <= NASOB;
                          else
                             DALSI_STAV <= CEKEJ_A;
                          end if;
      end case;
    end process TRANSITIONS;
    
    OUTPUTS : process (STAV)
    begin
        LOAD_A              <= '0';       
        LOAD_B              <= '0';
        MULT                <= '0';
        RESET_DATAPATH      <= '0';
        LOAD_CNT            <= '0';     
        EN                  <= '0';
        RST_ALL             <= '0';
        case STAV is
            when RST_STATE  => RST_ALL          <= '1';   
            when CEKEJ_A    => null;
            when NAHRAJ_A   => LOAD_A           <= '1';
                               RESET_DATAPATH   <= '1';
            when CEKEJ_B    => null;
            when NAHRAJ_B   => LOAD_B           <= '1';
                               LOAD_CNT         <= '1';
            when NASOB      => MULT             <= '1';
                               EN               <= '1';
        end case;
     end process OUTPUTS;
end CONTROLLER_BODY;
