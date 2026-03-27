library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity DATAPATH is 
	port (
		INPUT: in std_logic_vector(7 downto 0);
		COPY_A, COPY_B : out std_logic_vector(7 downto 0);
		OUTPUT: out std_logic_vector(15 downto 0);
		LOAD_A, LOAD_B, MULT, RESET_DATAPATH, RST_ALL, CLK : in std_logic
	);
end entity DATAPATH;

architecture DATAPATH_BODY of DATAPATH is
	signal A, B, C1, C0: signed(8 downto 0);
	signal Bi : std_logic;
	signal SUM: signed(9 downto 0);
	
begin

	REG_A: process (CLK)
	begin
		if CLK = '1' and CLK'event then
		    if RST_ALL = '1' then
		        A <= (others => '0');
		        COPY_A <= (others => '0');
			elsif LOAD_A = '1' then
				A <= resize(signed(INPUT), 9);
				COPY_A <= INPUT;
			end if;
		end if;
	end process REG_A;
	
	REG_B: process (CLK)
	begin
        if CLK = '1' and CLK'event then
             if RST_ALL = '1' then
		        B <= (others => '0');
		        COPY_B <= (others => '0');
			 elsif LOAD_B = '1' then
			     B <= resize(signed(INPUT), 9);
			     COPY_B <= INPUT;
			 elsif MULT = '1' then 
			     B <= shift_right(B, 1) ;     
			 end if;
        end if;
    end process REG_B;
    
    REG_Bi: process (CLK)
	begin
        if CLK = '1' and CLK'event then
			 if LOAD_B = '1' then
			     Bi <= '0';
			 elsif MULT = '1' then 
			     Bi <= B(0);    
			 end if;
        end if;
    end process REG_Bi;
    
    SCITACKA: process(A, C1, B(0), Bi)
    variable A_NEG : signed(8 downto 0);
    begin
        A_NEG := -A;
        if (B(0) = '1' and Bi = '0') then
            SUM <= resize(C1, 10) + resize(A_NEG, 10);
        elsif ( B(0) = '0' and Bi = '1' ) then
            SUM <= resize(C1, 10) + resize(A, 10);
        else 
            SUM <= resize(C1, 10); 
        end if;
    end process SCITACKA;
	
 	REG_C1: process (CLK)
	begin
        if CLK = '1' and CLK'event then
			 if RESET_DATAPATH = '1' or RST_ALL = '1' then
			     C1 <= (others => '0');   
			 elsif MULT = '1' then
			     C1 <= SUM(9 downto 1);
			 end if;
        end if;
    end process REG_C1;
    
    REG_C0: process (CLK)
	begin
        if CLK = '1' and CLK'event then
			 if RESET_DATAPATH = '1' or RST_ALL = '1' then
			     C0 <= (others => '0');   
			 elsif MULT = '1' then
			     C0 <= SUM(0) & C0(8 downto 1);
			 end if;
        end if;
    end process REG_C0;
  
	
    CIRCUIT_OUTPUT : process (C1, C0, MULT)
    begin
        -- new
        if MULT = '1' then 
            OUTPUT <= (others => '0');
        else
            OUTPUT <= STD_LOGIC_VECTOR(resize(signed(C1 & C0), 16));
        end if;
    end process;
    
end architecture DATAPATH_BODY;