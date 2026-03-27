library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ONBOARD is
port (
      INPUT      : in  STD_LOGIC_VECTOR (7 downto 0);
      BTN0       : in  STD_LOGIC;
      BTN1       : in  STD_LOGIC;
      BTN3       : in  STD_LOGIC;
      SEGMENT    : out STD_LOGIC_VECTOR (6 downto 0);    -- 7 segmentu displeje
      DP         : out STD_LOGIC;                        -- desetinna tecka
      DIGIT      : out STD_LOGIC_VECTOR (3 downto 0);    
      CLK        : in  STD_LOGIC;
      RESET      : in  STD_LOGIC
   );
end ONBOARD;

architecture ONBOARD_BODY of ONBOARD is
    component NASOBICKA is
    port (
          INPUT      : in  STD_LOGIC_VECTOR (7 downto 0);
          BTN0       : in  STD_LOGIC;
          BTN1       : in  STD_LOGIC;
          OUTPUT     : out STD_LOGIC_VECTOR (15 downto 0);  
          COPIES     : out STD_LOGIC_VECTOR (15 downto 0);   
          CLK        : in  STD_LOGIC;
          RESET      : in  STD_LOGIC
       );
    end component;
    
    component DEBOUNCER is
    port (
        CLK     : in std_logic;
        RESET   : in std_logic;
        BTN_IN  : in std_logic;
        BTN_OUT : out std_logic 
    );
    end component DEBOUNCER;
    
    component HEX2SEG is
    port (
        DATA     : in  STD_LOGIC_VECTOR (15 downto 0);   -- vstupni data k zobrazeni (4 sestnactkove cislice)end ONBOARD_BODY;
        CLK      : in  STD_LOGIC;
        SEGMENT  : out STD_LOGIC_VECTOR (6 downto 0);    -- 7 segmentu displeje
        DP       : out STD_LOGIC;                        -- desetinna tecka
        DIGIT    : out STD_LOGIC_VECTOR (3 downto 0)     -- 4 cifry displeje
    );
    end component HEX2SEG;
    
    signal IOUTPUT, ICOPIES , MOUTPUT : STD_LOGIC_VECTOR (15 downto 0);
    signal DBTN0, DBTN1, DBTN3 : STD_LOGIC;
    
begin
    DEBOUNCEBTN0_INST : DEBOUNCER port map(
                CLK     => CLK,
                RESET   => RESET,
                BTN_IN  => BTN0,
                BTN_OUT => DBTN0 
    );
    
    DEBOUNCEBTN1_INST : DEBOUNCER port map(
                CLK     => CLK,
                RESET   => RESET,
                BTN_IN  => BTN1,
                BTN_OUT => DBTN1 
    );
        
    DEBOUNCEBTN3_INST : DEBOUNCER port map(
                CLK     => CLK,
                RESET   => RESET,
                BTN_IN  => BTN3,
                BTN_OUT => DBTN3 
    );
        
    NASOBICKA_INST :  NASOBICKA port map(
          INPUT      => INPUT, 
          BTN0       => DBTN0,
          BTN1       => DBTN1,
          OUTPUT     => IOUTPUT,  
          COPIES     => ICOPIES,
          CLK        => CLK,
          RESET      => RESET
    );

    HEX2SEG_INST : HEX2SEG port map(
          DATA     =>  MOUTPUT,  
          CLK      =>  CLK, 
          SEGMENT  =>  SEGMENT, 
          DP       =>  DP, 
          DIGIT    =>  DIGIT           
    );

    
    MUX_OUT : process(IOUTPUT, ICOPIES)
    begin
        if DBTN3 = '1' then 
            MOUTPUT <= ICOPIES;
        else
            MOUTPUT <= IOUTPUT;
        end if;            
    end process MUX_OUT; 

    

end ONBOARD_BODY;