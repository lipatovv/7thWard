library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ROTARY is
    port (
        ROTARY : in  std_logic_vector(2 downto 0); -- Rotary encoder (A, B, push)
        CLK    : in  std_logic;                    -- 100 MHz
        RESET  : in  std_logic;
        RED    : out std_logic;
        GREEN  : out std_logic;
        BLUE   : out std_logic
    );
end ROTARY;

architecture ROTARY_BODY of ROTARY is

    --------------------------------------------------------------------
    -- Component declarations
    --------------------------------------------------------------------
    component DATAPATH_ROT is
        port (
            RED     : out std_logic;
            GREEN   : out std_logic;
            BLUE    : out std_logic;
            CLK     : in  std_logic;               -- 100 MHz
            RESET_DATAPATH : in std_logic;
            FSM_OUT : in std_logic_vector (1 downto 0)
        );
    end component DATAPATH_ROT;

    component CONTROLLER_ROT is
        port (
            ROTARY  : in  std_logic_vector(2 downto 0); -- Rotary encoder (A, B, push)
            CLK     : in  std_logic;                    -- 100 MHz
            RESET   : in  std_logic;
            FSM_OUT : out std_logic_vector (1 downto 0);
            RESET_DATAPATH : out std_logic
        );
    end component CONTROLLER_ROT;

    --------------------------------------------------------------------
    -- Signals
    --------------------------------------------------------------------
    signal RESET_DATAPATH : std_logic;
    signal FSM_OUT        : std_logic_vector (1 downto 0);

begin

    --------------------------------------------------------------------
    -- DATAPATH instance
    --------------------------------------------------------------------
    DATA_INST : DATAPATH_ROT
        port map (
            RED     => RED,
            GREEN   => GREEN,
            BLUE    => BLUE,
            CLK     => CLK,
            FSM_OUT => FSM_OUT,
            RESET_DATAPATH => RESET_DATAPATH
        );

    --------------------------------------------------------------------
    -- CONTROLLER instance
    --------------------------------------------------------------------
    CNTR_INST : CONTROLLER_ROT
        port map (
            ROTARY  => ROTARY,
            CLK     => CLK,
            RESET   => RESET,
            FSM_OUT => FSM_OUT,
            RESET_DATAPATH => RESET_DATAPATH
        );

end ROTARY_BODY;

