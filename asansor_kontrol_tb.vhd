library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity asansor_kontrol_tb is
end entity;

architecture tb of asansor_kontrol_tb is

    -- Sinyaller
    signal clk_i             : std_logic := '0';
    signal reset_i           : std_logic := '0';
    signal kat_cagri_istek   : std_logic_vector(3 downto 0) := (others => '0');
    signal kabin_cagri_istek : std_logic_vector(3 downto 0) := (others => '0');
    signal acil_durdur       : std_logic := '0';
    signal asiri_yuk         : std_logic := '0';
    signal kapi_kapali_sensor: std_logic := '1'; 

    signal mevcut_kat        : std_logic_vector(1 downto 0);
    signal motor_yukari      : std_logic;
    signal motor_asagi       : std_logic;
    signal kapi_acik         : std_logic;
    signal kat_gostergesi    : std_logic_vector(3 downto 0);

    -- clock periyodu
    constant clk_period : time := 20 ns;

begin

    DUT: entity work.asansor_kontrol
        port map(
            clk_i             => clk_i,
            reset_i           => reset_i,
            kat_cagri_istek   => kat_cagri_istek,
            kabin_cagri_istek => kabin_cagri_istek,
            acil_durdur       => acil_durdur,
            asiri_yuk         => asiri_yuk,
            kapi_kapali_sensor=> kapi_kapali_sensor,
            mevcut_kat        => mevcut_kat,
            motor_yukari      => motor_yukari,
            motor_asagi       => motor_asagi,
            kapi_acik         => kapi_acik,
            kat_gostergesi    => kat_gostergesi
        );

    clk_process : process
    begin
        clk_i <= '0';
        wait for clk_period / 2;
        clk_i <= '1';
        wait for clk_period / 2;
    end process;


 
    stim_proc : process
    begin
       
        reset_i <= '1';
        wait for 100 ns;
        reset_i <= '0';
        wait for 100 ns;

    
        kat_cagri_istek <= "0100";  
        kapi_kapali_sensor <= '1';   
        wait for 200 ns;
        kat_cagri_istek <= "0000";

    
        -- Asansorun kapiyi acma suresi
 
        wait for 5 ms;

        kabin_cagri_istek <= "1000";
        wait for 200 ns;
        kabin_cagri_istek <= "0000";

        -- kapi acik birakildi
        kapi_kapali_sensor <= '0';
        wait for 1 ms;
        kapi_kapali_sensor <= '1';

      
        -- asiri yuk kontrolu
        asiri_yuk <= '1';
        wait for 500 ns;
        asiri_yuk <= '0';


        -- acil durum testi
        wait for 3 ms;
        acil_durdur <= '1';
        wait for 1 ms;
        acil_durdur <= '0';

    
        wait for 10 ms;
        assert false report "TESTBENCH SONLANDI" severity failure;

    end process;

end tb;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity asansor_kontrol_tb is
end entity;

architecture tb of asansor_kontrol_tb is
    signal clk_i             : std_logic := '0';
    signal reset_i           : std_logic := '0';
    signal kat_cagri_istek   : std_logic_vector(3 downto 0) := (others => '0');
    signal kabin_cagri_istek : std_logic_vector(3 downto 0) := (others => '0');
    signal acil_durdur       : std_logic := '0';
    signal asiri_yuk         : std_logic := '0';
    signal kapi_kapali_sensor: std_logic := '1';
    signal mevcut_kat        : std_logic_vector(1 downto 0);
    signal motor_yukari      : std_logic;
    signal motor_asagi       : std_logic;
    signal kapi_acik         : std_logic;
    signal kat_gostergesi    : std_logic_vector(3 downto 0);

    constant clk_period : time := 20 ns;
begin
    DUT: entity work.asansor_kontrol
        port map(
            clk_i => clk_i,
            reset_i => reset_i,
            kat_cagri_istek => kat_cagri_istek,
            kabin_cagri_istek => kabin_cagri_istek,
            acil_durdur => acil_durdur,
            asiri_yuk => asiri_yuk,
            kapi_kapali_sensor => kapi_kapali_sensor,
            mevcut_kat => mevcut_kat,
            motor_yukari => motor_yukari,
            motor_asagi => motor_asagi,
            kapi_acik => kapi_acik,
            kat_gostergesi => kat_gostergesi
        );

    -- Clock
    clk_process : process
    begin
        clk_i <= '0'; wait for clk_period/2;
        clk_i <= '1'; wait for clk_period/2;
    end process;

    stim_proc : process
    begin
        -- Reset
        reset_i <= '1';
        wait for 100 ns;
        reset_i <= '0';
        wait for 100 ns;

        -- FCFS testi
        kat_cagri_istek <= "0010";  -- 2. kata istek
        wait for 50 ns;
        kat_cagri_istek <= "1000";  -- 0. kata istek
        wait for 50 ns;
        kat_cagri_istek <= "0000";

        wait for 5 ms;  -- asansörün hareket etmesini bekle

        -- Kap? kapal? de?ilken motor çal??mamal?
        kapi_kapali_sensor <= '0';
        wait for 2 ms;
        kapi_kapali_sensor <= '1';

        -- A??r? yük testi
        asiri_yuk <= '1';
        wait for 1 ms;
        asiri_yuk <= '0';

        -- Acil durdurma testi
        acil_durdur <= '1';
        wait for 2 ms;
        acil_durdur <= '0';

        wait for 10 ms;
        assert false report "TESTBENCH SONLANDI" severity failure;
    end process;
end tb;

