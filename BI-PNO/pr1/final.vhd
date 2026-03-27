library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity NASOBICKA is
port (
      INPUT      : in  STD_LOGIC_VECTOR (7 downto 0);
      BTN0       : in  STD_LOGIC;
      BTN1       : in  STD_LOGIC;
      OUTPUT     : out STD_LOGIC_VECTOR (15 downto 0);  
      COPIES     : out STD_LOGIC_VECTOR (15 downto 0);  
      --COPY_A     : out STD_LOGIC_VECTOR (7 downto 0);   
      --COPY_B     : out STD_LOGIC_VECTOR (7 downto 0);   
      CLK        : in  STD_LOGIC;
      RESET      : in  STD_LOGIC
   );
end NASOBICKA;

architecture NASOBICKA_BODY of NASOBICKA is

    component DATAPATH is 
        port (
            INPUT: in std_logic_vector(7 downto 0);
		    COPY_A, COPY_B : out std_logic_vector(7 downto 0);
		    OUTPUT: out std_logic_vector(15 downto 0);
		    LOAD_A, LOAD_B, MULT, RESET_DATAPATH, RST_ALL, CLK : in std_logic
        );
    end component DATAPATH;
    
    component CONTROLLER is
        port (
              BTN0            : in  std_logic;
              BTN1            : in  std_logic;
              CLK             : in  std_logic;
              RESET           : in  std_logic;       
              MULT            : out std_logic;
              RST_ALL        : out std_logic;
              LOAD_A          : out std_logic;
              LOAD_B          : out std_logic;
              RESET_DATAPATH  : out std_logic );
    end component CONTROLLER;
    
    signal LOAD_A, LOAD_B, MULT, RESET_DATAPATH, RESET_CNT, RST_ALL, DONE, EN: STD_LOGIC;   
    signal OUTPUT_INT: STD_LOGIC_VECTOR(15 downto 0);  
    signal COPY_A_INT, COPY_B_INT: STD_LOGIC_VECTOR(7 downto 0);
    
begin

    DATA_INST : DATAPATH port map(
                    INPUT           => INPUT,
                    LOAD_A          => LOAD_A,
                    LOAD_B          => LOAD_B,
                    MULT            => MULT,
                    RST_ALL         => RST_ALL,
                    OUTPUT          => OUTPUT_INT,
                    COPY_A          => COPY_A_INT,
                    COPY_B          => COPY_B_INT,
                    CLK             => CLK,
                    RESET_DATAPATH  => RESET_DATAPATH);

    CNTR_INST : CONTROLLER port map (
                  BTN0            => BTN0,
                  BTN1            => BTN1,
                  CLK             => CLK,
                  RESET           => RESET,
                  RST_ALL         => RST_ALL,
                  LOAD_A          => LOAD_A,
                  LOAD_B          => LOAD_B,
                  MULT            => MULT,
                  RESET_DATAPATH  => RESET_DATAPATH);
             
    OUTPUT_SUM : process(OUTPUT_INT, COPY_A_INT, COPY_B_INT )
    begin
            OUTPUT <= OUTPUT_INT;
            COPIES <= COPY_A_INT & COPY_B_INT;
    end process OUTPUT_SUM;
    
end NASOBICKA_BODY;
