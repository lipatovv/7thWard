library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity TB_ROTARY is
end TB_ROTARY;

architecture TB_ROTARY_BODY of TB_ROTARY is

    component ROTARY_E is
    port (
          ROTARY : in  std_logic_vector (2 downto 0);   -- rotary button  (left, right, push)
          RED    : out std_logic;
          GREEN  : out std_logic;
          BLUE   : out std_logic;
          CLK    : in  std_logic;                       -- 100 MHz
          RESET  : in  std_logic
        );
    end component ROTARY_E;


    signal TB_ROTARY  : std_logic_vector(2 downto 0) := (others => '0');
    signal TB_RED     : std_logic;
    signal TB_GREEN   : std_logic;
    signal TB_BLUE    : std_logic;
    signal TB_CLK     : std_logic := '0';
    signal TB_RESET   : std_logic := '1';
    constant STATE_TIME : time := 20 us;
    constant CLK_PERIOD : time := 10 ns;
    
    type seq_t is array(0 to 7) of std_logic_vector(2 downto 0);
    constant seq_cw: seq_t := (
            0 => "000",
            1 => "001",
            2 => "011",
            3 => "010",
            4 => "110",
            5 => "111",
            6 => "101",
            7 => "100");
           
    function to_string(slv : std_logic_vector) return string is
        variable result : string(1 to slv'length);
    begin
        for i in slv'range loop
            result(slv'high - i + 1) := character'VALUE(std_logic'image(slv(i)));
        end loop;
        return result;
    end function;
    
    type ab_seq_t is array(0 to 3) of std_logic_vector(1 downto 0);
    constant cw_seq : ab_seq_t := ("11", "10", "00", "01");  -- CW
    constant ccw_seq: ab_seq_t := ("11", "01", "00", "10"); -- CCW
        
    procedure noisy_step 
    (
        signal   enc        : inout std_logic_vector(2 downto 1);  
        constant next_state : in    std_logic_vector(1 downto 0);
        constant state_time : in    time := 25 us
    ) 
    is
        constant prev_state : std_logic_vector(1 downto 0) := enc;  
        variable changing_bit : integer range 1 to 2;               
    begin
        
        if prev_state(0) /= next_state(0) then
            changing_bit := 1;  -- ???????? B
        else
            changing_bit := 2;  -- ???????? A
        end if;
    
        
        for i in 1 to 3 loop
            
            enc(changing_bit) <= not next_state(changing_bit-1);
            wait for 10 ns;
            enc(changing_bit) <= next_state(changing_bit-1);
            wait for 10 ns;
        end loop;
    
       
        enc <= next_state;
    
        wait for state_time;
    end procedure;
    
begin

    DUT : ROTARY_E port map(
    ROTARY     =>     TB_ROTARY,  
    RED        =>     TB_RED,     
    GREEN      =>     TB_GREEN,   
    BLUE       =>     TB_BLUE,    
    CLK        =>     TB_CLK,     
    RESET      =>     TB_RESET   
    );
    
    CLK_GEN : process
    begin
        TB_CLK <= '0';
        wait for CLK_PERIOD/2;
        TB_CLK <= '1';
        wait for CLK_PERIOD/2;
    end process;
    
    ROTARY_SIM : process
        variable idx : integer := 0;
        variable observed : std_logic_vector(2 downto 0); 
        -- delay aby se stavy stihly zmenit 
        constant STATE_TIME : time := 100 * CLK_PERIOD;
    begin
   
        TB_ROTARY <= (others => '1');
        TB_RESET <= '1';
        wait for 5 * CLK_PERIOD;            
        TB_RESET <= '0';
        wait for 10 * CLK_PERIOD;   
    
        ---------------------------------------------------
        -- reset test
        ---------------------------------------------------
        
        wait for CLK_PERIOD;
        observed(2) := TB_RED;
        observed(1) := TB_GREEN;
        observed(0) := TB_BLUE;
        assert observed = "111"
        report "After RESET: expected RGB=111 (white), observed = " & to_string(observed)
        severity error;
        
        ---------------------------------------------------
        -- right test
        ---------------------------------------------------
        idx := 5;
        for i in 0 to 7 loop
        
            for j in 0 to 3 loop
                noisy_step(TB_ROTARY(2 downto 1), cw_seq(j), STATE_TIME);
                -- TB_ROTARY(2 downto 1) <= cw_seq(j);  
                -- wait for STATE_TIME;
            end loop;
            
            
            wait for CLK_PERIOD;
            
--            idx := (idx + 1) mod 8;
            observed(2) := TB_RED;
            observed(1) := TB_GREEN;
            observed(0) := TB_BLUE;
            
            assert observed = seq_cw(idx)
            report "RIGHT step " & integer'image(i) &
                   ": expected " & to_string(seq_cw(idx)) & 
                   " but observed " & to_string(observed)
            severity error;
            idx := (idx + 1) mod 8;
        end loop;
        
        assert idx = 5
        report "RIGHT test: expected index 5, observed index " & integer'image(idx)
        severity error;
        
        ---------------------------------------------------
        -- left test
        ---------------------------------------------------
        idx := 5;
        for i in 0 to 7 loop
            for j in 0 to 3 loop
                noisy_step(TB_ROTARY(2 downto 1), ccw_seq(j), STATE_TIME);
                --TB_ROTARY(2 downto 1) <= ccw_seq(j);  
                --wait for STATE_TIME;
            end loop;
            
            wait for CLK_PERIOD;
            
            -- idx := (idx - 1 + 8) mod 8;
            observed(2) := TB_RED;
            observed(1) := TB_GREEN;
            observed(0) := TB_BLUE;
            assert observed = seq_cw(idx)
            report "LEFT step " & integer'image(i) &
                   ": expected " & to_string(seq_cw(idx)) &
                   " but observed " & to_string(observed)
            severity error;
            idx := (idx - 1 + 8) mod 8;
        end loop;
        
        assert idx = 5
        report "LEFT test: expected index 5, observed index " & integer'image(idx)
        severity error;
        
        report "DONE." severity failure;
        wait;   
    end process ROTARY_SIM;
    
end TB_ROTARY_BODY;
