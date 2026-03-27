library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity AMBIENT_TB is
end entity;

architecture AMBIENT_TB_SIM of AMBIENT_TB is
    signal CS           : std_logic;
    signal SDO          : std_logic := '0';
    signal SCK          : std_logic;
    signal Y            : std_logic_vector(7 downto 0);
    signal CLK          : std_logic := '0';
    signal RESET        : std_logic := '1';
begin
    
    CLK <= not CLK after 5 ns; -- 100Mhz
    
    RESET <= '1', '0' after 50 ns;
    
    DUT: entity work.AMBIENT port map (
        CS    => CS,
        SDO   => SDO,
        SCK   => SCK,
        Y     => Y,
        CLK   => CLK,
        RESET => RESET
    );
    
    DATA_GEN : process
        variable expected : std_logic_vector(7 downto 0);
    begin
        wait until RESET = '0';
        
        for val in 0 to 255 loop
            wait until CS = '0';
            
            -- three leading zeroes
            for I in 2 downto 0 loop
                wait until SCK='0';
                SDO <= '0';
                wait until SCK='1';
            end loop;
            
            for I in 7 downto 0 loop
                wait until SCK= '0';
                SDO <= to_unsigned(val, 8)(I);
                wait until SCK='1';
            end loop;
            
            -- four trailing zeroes
            for I in 3 downto 0 loop
                wait until SCK='0';
                SDO <= '0';
                wait until SCK='1';
            end loop;
            
            wait until CS = '1';
            wait until CS = '0';
--            wait until CS = '0';
--            wait until LATCH_Y = '1';
            expected := std_logic_vector(to_unsigned(val, 8));            
            assert Y = expected report "AMBIENT ERROR, expected " & 
            integer'image(to_integer(unsigned(expected))) &
            " but observed " & integer'image(to_integer(unsigned(Y))) 
            severity ERROR;
            
        end loop;
        wait for 200ns;
        assert false report "ALL TESTS PASSED" severity FAILURE;
        wait;
    end process DATA_GEN;
end architecture AMBIENT_TB_SIM;

