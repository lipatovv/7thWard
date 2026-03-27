library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_NASOBICKA is
end TB_NASOBICKA;

architecture TB_NASOBICKA_BODY of TB_NASOBICKA is
    component  NASOBICKA is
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
    end component  NASOBICKA;
    
    signal TB_INPUT      :  STD_LOGIC_VECTOR (7 downto 0);   
    signal TB_BTN0       :  STD_LOGIC;
    signal TB_BTN1       :  STD_LOGIC;
    signal TB_OUTPUT     :  STD_LOGIC_VECTOR (15 downto 0);  
    signal TB_COPIES     :  STD_LOGIC_VECTOR (15 downto 0);
    --signal TB_COPY_A     :  STD_LOGIC_VECTOR (7 downto 0);   
    --signal TB_COPY_B     :  STD_LOGIC_VECTOR (7 downto 0);   
    signal TB_CLK        :  STD_LOGIC;
    signal TB_RESET      :  STD_LOGIC;
    
    constant CLK_PERIOD : time := 10 ns;
begin
    
    DUT : NASOBICKA port map (
            INPUT      => TB_INPUT,
            BTN0       => TB_BTN0,
            BTN1       => TB_BTN1,
            OUTPUT     => TB_OUTPUT,
            COPIES     => TB_COPIES,
            --COPY_A     => TB_COPY_A,
            --COPY_B     => TB_COPY_B,
            CLK        => TB_CLK,
            RESET      => TB_RESET
         );

    CLK_GEN : process
    begin
        TB_CLK <= '0';
        wait for CLK_PERIOD/2;
        TB_CLK <= '1';
        wait for CLK_PERIOD/2;
    end process;
    
    RESET_GEN : process
    begin
        wait for 30 ns;
        TB_RESET <= '0';   
        wait for 30 ns;
        TB_RESET <= '1';   
        wait for 30 ns;
        TB_RESET <= '0';
        wait;
    end process;
    
    STIMULI_GEN : process
    begin
        wait until TB_RESET = '1';
        TB_BTN0 <= '0';
        TB_BTN1 <= '0';
        wait until TB_RESET = '0';
        wait for 33 ns;    
        
        for A in -128 to 127 loop
             for B in -128 to 127 loop
                wait until TB_CLK = '1';
            
                TB_INPUT <= STD_LOGIC_VECTOR(to_signed(A,8));  
                wait for 23 ns;
                TB_BTN0 <= '1';
                wait for 33 ns;
                TB_BTN0 <= '0';
                
                wait for 55 ns;
                
                TB_INPUT <= STD_LOGIC_VECTOR(to_signed(B,8));  
                wait for 23 ns;
                TB_BTN1 <= '1';
                wait for 33 ns;
                TB_BTN1 <= '0';
                
                wait for 10*CLK_PERIOD;
                
                assert TB_OUTPUT = STD_LOGIC_VECTOR(TO_SIGNED(A*B, 16)) 
                    report "CHYBA: Vstupy: " & integer'image(A) & " "&integer'image(B) & ", Vystup: " & integer'image(TO_INTEGER(SIGNED(TB_OUTPUT))) & "; Ocekavam: " & integer'image(A*B) 
                    severity error;    
                assert TB_COPIES = STD_LOGIC_VECTOR(TO_SIGNED(A, 8) & to_signed(B, 8)) 
                    report "CHYBA: NESHODUJI SE" & integer'image(A) & " "&integer'image(B) & ", Vystup: " & integer'image(TO_INTEGER(SIGNED(TB_COPIES))) & "; Ocekavam: " & integer'image(A * 256 + B) 
                    severity error;     
            
            end loop;
        end loop;
        assert FALSE report "KONEC SIMULACE" severity failure;
        
        
    end process;       
end architecture TB_NASOBICKA_BODY;
