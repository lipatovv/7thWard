library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity AMBIENT is
   port (
      CS     : out std_logic;                       -- SPI rozhrani
      SDO    : in  std_logic;
      SCK    : out std_logic;
      Y      : out std_logic_vector (7 downto 0);   -- hodnota vyctena ze snimace
      CLK    : in  std_logic;                       -- 100 MHz
      RESET  : in  std_logic);
end AMBIENT;

architecture AMBIENT_BODY of AMBIENT is
    signal OUTPUT       :       std_logic_vector(7 downto 0);
--    signal SCK          :       std_logic;
--    signal SDO          :       std_logic;
--    signal CS_I         :       std_logic;
    signal EN_SCK       :       std_logic;
    signal SHIFT_EN     :       std_logic;
    signal LATCH_Y      :       std_logic;
    signal RESET_DATAPATH  :    std_logic; 
--    signal CLK          :       std_logic;
--    signal RST          :       std_logic;
                                
component DATAPATH is
port(   
        OUTPUT          : out    std_logic_vector(7 downto 0);
        SCK             : out    std_logic;
        SDO             : in     std_logic;
--        CS              : in     std_logic;
        EN_SCK          : out    std_logic;
        SHIFT_EN        : in     std_logic;
        LATCH_Y         : in     std_logic;
        CLK             : in     std_logic;        
        RESET           : in     std_logic;
        RESET_DATAPATH  : in     std_logic
);
end component DATAPATH;

component CONTROLLER is
port (
        CLK             : in      std_logic;
        RESET           : in      std_logic;
        RESET_DATAPATH  : out     std_logic;            
        CS              : out     std_logic;
        EN_SCK          : in      std_logic;
        SHIFT_EN        : out     std_logic;
        LATCH_Y         : out     std_logic
      );
      
end component CONTROLLER;
        
begin
    
    DATA_INST : DATAPATH port map(
                OUTPUT      =>          Y,
                SCK         =>          SCK,
                SDO         =>          SDO,
--                CS          =>          CS,
                EN_SCK      =>          EN_SCK,
                SHIFT_EN    =>          SHIFT_EN,
                LATCH_Y     =>          LATCH_Y,
                CLK         =>          CLK, 
                RESET       =>          RESET,
                RESET_DATAPATH =>  RESET_DATAPATH);
    
    CONTROLLER_INST : CONTROLLER port map(
                CLK         =>          CLK, 
                RESET       =>          RESET,
                RESET_DATAPATH       => RESET_DATAPATH,
                CS          =>          CS,
                EN_SCK      =>          EN_SCK,        
                SHIFT_EN    =>          SHIFT_EN,
                LATCH_Y     =>          LATCH_Y);
    
end AMBIENT_BODY;
