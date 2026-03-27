library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity VGA_TB is
end entity;

architecture VGA_TB_BODY of VGA_TB is

    signal Y_tb         : std_logic_vector (7 downto 0) := std_logic_vector(to_unsigned(100, 8));
    signal RED_tb       : std_logic := '1';
    signal GREEN_tb     : std_logic := '0';
    signal BLUE_tb      : std_logic := '1';
    
    signal VGA_RED_tb   : std_logic := '0';
    signal VGA_GREEN_tb : std_logic := '0';
    signal VGA_BLUE_tb  : std_logic := '0';
    
    signal VGA_HSYNC_tb : std_logic;
    signal VGA_VSYNC_tb : std_logic;
    signal CLK_tb       : std_logic;
    signal RESET_tb     : std_logic;
    
    signal PIXEL_TICK_CTR : integer range 0 to 3 := 0;
    signal PIXEL_EN       : std_logic := '0';
    
    signal vsync_lines_tb  : integer := 0;
    signal hsync_pixels_tb : integer := 0;

begin

    DUT : entity work.VGA
        port map (
            Y         => Y_tb,
            RED       => RED_tb,
            GREEN     => GREEN_tb,
            BLUE      => BLUE_tb,
            VGA_RED   => VGA_RED_tb,
            VGA_GREEN => VGA_GREEN_tb,
            VGA_BLUE  => VGA_BLUE_tb,
            VGA_HSYNC => VGA_HSYNC_tb,
            VGA_VSYNC => VGA_VSYNC_tb,
            CLK       => CLK_tb,
            RESET     => RESET_tb
        );

    CLK_process : process
    begin
        CLK_tb <= '0';
        wait for 10 ns;
        CLK_tb <= '1';
        wait for 10 ns;
    end process CLK_process;

    RESET_process : process
    begin
        RESET_tb <= '1';
        wait for 100 ns;
        RESET_tb <= '0';
        wait;  -- stop process
    end process RESET_process;

    PIXEL_TICK_GEN : process(CLK_tb)
    begin
        if rising_edge(CLK_tb) then
            if PIXEL_TICK_CTR = 3 then
                PIXEL_TICK_CTR <= 0;
                PIXEL_EN <= '1';
            else
                PIXEL_TICK_CTR <= PIXEL_TICK_CTR + 1;
                PIXEL_EN <= '0';
            end if;
        end if;
    end process PIXEL_TICK_GEN;

    ----------------------------------------------------------------
    -- VGA MONITOR: VSYNC and HSYNC width check
    ----------------------------------------------------------------
    VGA_MONITOR : process
        variable vsync_lines   : integer := 0;
        variable hsync_pixels  : integer := 0;
        constant HSYNC_WIDTH   : integer := 96;
        constant VSYNC_WIDTH   : integer := 2;

        
    begin
        -- wait for reset release
        wait until RESET_tb = '0';

        -- wait for start of frame (VSYNC falling edge)
        wait until VGA_VSYNC_tb = '0';
        
        -- count lines while VSYNC is active
        while VGA_VSYNC_tb = '0' loop
            wait until rising_edge(VGA_HSYNC_tb);
            if VGA_VSYNC_tb = '0' then
                vsync_lines := vsync_lines + 1;
                vsync_lines_tb <= vsync_lines;
            end if;
        end loop;

        assert vsync_lines = VSYNC_WIDTH
            report "VSYNC width incorrect"
            severity error;
        
        -- wait for HSYNC falling edge
        wait until VGA_HSYNC_tb'event and VGA_HSYNC_tb = '0';

        -- count HSYNC width
        hsync_pixels := 0;
        while VGA_HSYNC_tb = '0' loop
            wait until rising_edge(CLK_tb) and PIXEL_EN = '1';
            if VGA_HSYNC_tb = '0' then
                hsync_pixels := hsync_pixels + 1;
                hsync_pixels_tb <= hsync_pixels;
            end if;
        end loop;

        assert hsync_pixels = HSYNC_WIDTH
            report "HSYNC width incorrect, hsync_pixels = " & integer'image(hsync_pixels)
            severity error;
    end process VGA_MONITOR;

    ----------------------------------------------------------------
    -- PIXEL MONITOR: track coordinates and log colors
    ----------------------------------------------------------------
    PIXEL_MONITOR : process(CLK_tb)
        variable x, x_p : integer := 0;
        variable y, y_p : integer := 0;
        constant PIC_WIDTH     : integer := 20;
        constant PICX_START    : integer := 310;
        constant PICX_END      : integer := PICX_START + PIC_WIDTH;
        constant PICY_END      : integer := to_integer(unsigned(Y_tb)) + PIC_WIDTH;
        
    begin
        if rising_edge(CLK_tb) then
            if PIXEL_EN = '1' then
                if x = 799 then
                    x := 0;
                    if y = 524 then
                        y := 0;
                        report "---- FRAME END ----" severity note;
                    else
                        y := y + 1;
                    end if;
                else
                    x := x + 1;
                end if;
                
                if x >= 2 then
                 x_p := x - 2;
                else
                x_p := 0;
                end if;

                
                if x_p >= PICX_START and x_p < PICX_END and y >= to_integer(unsigned(Y_tb))  and y < PICY_END then
                assert VGA_RED_tb = RED_tb and 
                VGA_GREEN_tb = GREEN_tb and 
                VGA_BLUE_tb = BLUE_tb
                report "Invalid RGB at (" & integer'image(x_p) & "," & integer'image(y) & ")"
                severity failure;

            end if;
        end if;
        end if;
    end process PIXEL_MONITOR;

end architecture VGA_TB_BODY;

 
