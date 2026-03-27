library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity VGA_AMB_ROT is 
    port (
        CLK        : in  std_logic; --
        RESET      : in  std_logic; -- 
        CS         : out std_logic; -- 
        SCK        : out std_logic; -- 
        ROTARY_ROT : in  std_logic_vector(2 downto 0);
        SDO_AMB    : in  std_logic; -- 
        RED_VGA    : out std_logic; --
        GREEN_VGA  : out std_logic; -- 
        BLUE_VGA   : out std_logic; --
        HSYNC_VGA  : out std_logic; --
        VSYNC_VGA  : out std_logic;  --
        Y_DONE     : out std_logic_vector(7 downto 0)
    );
end VGA_AMB_ROT;

architecture VGA_AMB_ROT_BODY of VGA_AMB_ROT is

    -- interní signály
    signal RED_ROT, GREEN_ROT, BLUE_ROT : std_logic;
    signal CS_AMB, SCK_AMB              : std_logic;
    signal Y_VGA                        : std_logic_vector(7 downto 0);

    -- komponenty
    component ROT_AND_DEB is
        port (
            ROTARY : in  std_logic_vector(2 downto 0);
            RED    : out std_logic;
            GREEN  : out std_logic;
            BLUE   : out std_logic;
            CLK    : in  std_logic;
            RESET  : in  std_logic
        );
    end component;

    component AMBIENT is
        port (
            CS    : out std_logic;
            SDO   : in  std_logic;
            SCK   : out std_logic;
            Y     : out std_logic_vector(7 downto 0);
            CLK   : in  std_logic;
            RESET : in  std_logic
        );
    end component;

    component VGA is
        port (
            Y         : in  std_logic_vector(7 downto 0);
            RED       : in  std_logic;
            GREEN     : in  std_logic;
            BLUE      : in  std_logic;
            VGA_RED   : out std_logic;
            VGA_GREEN : out std_logic;
            VGA_BLUE  : out std_logic;
            VGA_HSYNC : out std_logic;
            VGA_VSYNC : out std_logic;
            CLK       : in  std_logic;
            RESET     : in  std_logic
        );
    end component;

begin

    -- rotary encoder
    ROT_INST : ROT_AND_DEB
        port map (
            ROTARY => ROTARY_ROT,
            RED    => RED_ROT,
            GREEN  => GREEN_ROT,
            BLUE   => BLUE_ROT,
            CLK    => CLK,
            RESET  => RESET
        );

    -- ambient sensor
    AMB_INST : AMBIENT
        port map (
            CS    => CS,
            SDO   => SDO_AMB,
            SCK   => SCK,
            Y     => Y_VGA,
            CLK   => CLK,
            RESET => RESET
        );
    
    Y_DONE <= Y_VGA;
    
    -- VGA renderer
    VGA_INST : VGA
        port map (
            Y         => Y_VGA,
            RED       => RED_ROT,
            GREEN     => GREEN_ROT,
            BLUE      => BLUE_ROT,
            VGA_RED   => RED_VGA,
            VGA_GREEN => GREEN_VGA,
            VGA_BLUE  => BLUE_VGA,
            VGA_HSYNC => HSYNC_VGA,
            VGA_VSYNC => VSYNC_VGA,
            CLK       => CLK,
            RESET     => RESET
        );
    
    
end VGA_AMB_ROT_BODY;