library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_kapi_sensor is
end entity;

architecture tb of tb_kapi_sensor is
    signal clk_i, reset_i : std_logic := '0';
    signal kat_cagri_istek, kabin_cagri_istek : std_logic_vector(3 downto 0) := (others=>'0');
    signal acil_durdur, asiri_yuk : std_logic := '0';
    signal kapi_kapali_sensor : std_logic := '1';
    signal mevcut_kat : std_logic_vector(1 downto 0);
    signal motor_yukari, motor_asagi, kapi_acik : std_logic;
    signal kat_gostergesi : std_logic_vector(3 downto 0);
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
    clk_process: process
    begin
        clk_i <= '0'; wait for clk_period/2;
        clk_i <= '1'; wait for clk_period/2;
    end process;

    stim_proc: process
    begin
        reset_i <= '1'; wait for 100 ns;
        reset_i <= '0'; wait for 100 ns;

        kat_cagri_istek <= "0100"; -- 2. kata istek
        wait for 1 ms;

        -- Kap? kapal? de?ilken motor çal??mamal?
        kapi_kapali_sensor <= '0';
        wait for 2 ms;
        kapi_kapali_sensor <= '1';

        wait for 5 ms;
        assert false report "TB_KAPI_SENSOR SONLANDI" severity failure;
    end process;
end tb;

