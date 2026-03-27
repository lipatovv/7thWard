library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity DATAPATH is
port(   
        OUTPUT          : out    std_logic_vector(7 downto 0);
        SCK             : out    std_logic;
        SDO             : in     std_logic;
        EN_SCK          : out    std_logic;
        SHIFT_EN        : in     std_logic;
        LATCH_Y         : in     std_logic;
        CLK             : in     std_logic;        
        RESET           : in     std_logic;
        RESET_DATAPATH  : in     std_logic
);
end DATAPATH;

architecture DATAPATH_BODY of DATAPATH is
    signal SHREG    : unsigned(15 downto 0);
    signal clk_ctr  : integer range 0 to 100 := 0;
    signal EN_SCK_sig  : std_logic;
begin
    EN_SCK <= EN_SCK_sig;
    
    SCK_DIVIDER : process (CLK)
    begin
        if rising_edge(CLK) then
            if RESET = '1' then
                clk_ctr <= 0;
            elsif clk_ctr < 50  then   
                SCK <= '0';
            else
                SCK <= '1';
            end if;
            
            if clk_ctr < 99 then
                clk_ctr <= clk_ctr + 1;
            else 
                clk_ctr <= 0;
            end if;
            
            if clk_ctr = 99 then
                EN_SCK_sig <= '1';
            else 
                EN_SCK_sig <= '0';
            end if;
        end if;
    end process;
    
    SHIFTREG: process (CLK)
	begin
        if rising_edge(CLK) and EN_SCK_sig = '1' then
--			 if RESET_DATAPATH = '1' or RST_ALL = '1' then
			 if RESET = '1' or RESET_DATAPATH = '1' then
			     SHREG <= (others => '0');   
			 else
--			     if SHIFT_EN = '1'  and SCK_rising = '1' then
                 if SHIFT_EN = '1' then
			         SHREG <=  SHREG(14 downto 0) & SDO;
			     end if;
			 end if;
        end if;
    end process SHIFTREG;
    
    POSTPROCRES: process(CLK)
    begin
        if rising_edge(CLK) then
            
            if RESET = '1' then
                OUTPUT <= (others => '0');
            elsif EN_SCK_sig = '1' then
                if LATCH_Y = '1' then
                    OUTPUT <= std_logic_vector(SHREG(11 downto 4));
                end if;
            end if;
        end if;
    end process POSTPROCRES;
    
end DATAPATH_BODY;
