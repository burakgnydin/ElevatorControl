library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity asansor_kontrol is
    generic (
        clk : integer := 50_000_000;
        kapi_acma_kapama : integer := 1;
        kat_gecisi : integer := 2;
        kapi_beklme : integer := 3
    );
    port (
        clk_i : in std_logic;
        reset_i : in std_logic;
        kat_cagri_istek : in std_logic_vector(3 downto 0);
        kabin_cagri_istek : in std_logic_vector(3 downto 0);
        acil_durdur : in std_logic;
        asiri_yuk : in std_logic;
        kapi_kapali_sensor : in std_logic;
        mevcut_kat : out std_logic_vector(1 downto 0);
        motor_yukari : out std_logic;
        motor_asagi : out std_logic;
        kapi_acik : out std_logic;
        kat_gostergesi : out std_logic_vector(3 downto 0)
    );
end asansor_kontrol;

architecture Behavioral of asansor_kontrol is

    -- durum makinesi durumlari
    type t_state is (
        IDLE, HAREKETE_HAZIRLIK, YUKARI_HAREKET,
        ASAGI_HAREKET, KATTA_DUR, KAPI_AC,
        KATTA_BEKLE, KAPI_KAPAT, ACIL_DURUM
    );

    signal durum, sonraki_durum : t_state;

    -- sayac sinyalleri
    constant CLOCK : integer := clk;
    constant KAPI_AC_KAPA : integer := kapi_acma_kapama;
    constant KAT_GECIS : integer := kat_gecisi;
    constant KAPI_BEKLE : integer := kapi_beklme;

    signal sayac : integer range 0 to CLOCK * 5 := 0;
    signal sayac_bitti : std_logic := '0';

    signal sayac_yukle : std_logic := '0';
    signal sayac_yukle_deger : integer range 0 to CLOCK * 5 := 0;

    -- Asansor durumlari
    signal mevcut_kat_s : unsigned(1 downto 0) := "00";
    signal hedef_kat  : unsigned(1 downto 0) := "00";
    signal sonraki_hedef_kat : unsigned(1 downto 0) := (others => '0');

    signal bekleyen_istekler : std_logic_vector(3 downto 0) := "0000";
    signal istek_var : std_logic;

begin
    -- zamanlayici
    process (clk_i, reset_i)
    begin
        if reset_i = '1' then
            sayac <= 0;
            sayac_bitti <= '0';

        elsif rising_edge(clk_i) then

            if sayac_yukle = '1' then
                sayac <= sayac_yukle_deger;
                sayac_bitti <= '0';

            elsif sayac > 0 then
                sayac <= sayac - 1;
                sayac_bitti <= '0';

            else
                sayac_bitti <= '1';
            end if;
        end if;
    end process;


    -- senkron kisim
    process (clk_i, reset_i)
        variable istekler : std_logic_vector(3 downto 0);
    begin
        if reset_i = '1' then
            durum <= IDLE;
            mevcut_kat_s <= "00";         -- düzeltme: iç sinyal s?f?rlanmal?
            hedef_kat <= "00";
            bekleyen_istekler <= "0000";

        elsif rising_edge(clk_i) then

            durum <= sonraki_durum;
            hedef_kat <= sonraki_hedef_kat;

            -- kat hareketine gore durum guncelleme
            if durum = YUKARI_HAREKET and sayac_bitti = '1' then
                mevcut_kat_s <= mevcut_kat_s + 1;  -- düzeltme: iç sinyal güncelleniyor

            elsif durum = ASAGI_HAREKET and sayac_bitti = '1' then
                mevcut_kat_s <= mevcut_kat_s - 1;  -- düzeltme: iç sinyal güncelleniyor
            end if;

            --istekleri toplama
            istekler := bekleyen_istekler;
            istekler := istekler or kat_cagri_istek or kabin_cagri_istek;

            -- kata ulasildiginda istegi sil
            if durum = KATTA_BEKLE and sonraki_durum = KAPI_KAPAT then
                istekler(to_integer(mevcut_kat_s)) := '0';
            end if;

            bekleyen_istekler <= istekler;
        end if;
    end process;

    istek_var <= '1' when bekleyen_istekler /= "0000" else '0';

    
    -- fsm
    process(durum, istek_var, bekleyen_istekler, mevcut_kat_s,
            hedef_kat, kapi_kapali_sensor, sayac_bitti,
            asiri_yuk, acil_durdur)
    begin
        sonraki_durum <= durum;
        sonraki_hedef_kat <= hedef_kat;

        motor_yukari <= '0';
        motor_asagi  <= '0';
        kapi_acik    <= '0';

        sayac_yukle <= '0';
        sayac_yukle_deger <= 0;

        
        -- acil durdur
        if acil_durdur = '1' then
            sonraki_durum <= ACIL_DURUM;
        end if;

        case durum is

            when IDLE =>
                if istek_var = '1' then
                    -- en dü?ük kat iste?ini seç
                    if bekleyen_istekler(0) = '1' then
                        sonraki_hedef_kat <= "00";
                    elsif bekleyen_istekler(1) = '1' then
                        sonraki_hedef_kat <= "01";
                    elsif bekleyen_istekler(2) = '1' then
                        sonraki_hedef_kat <= "10";
                    elsif bekleyen_istekler(3) = '1' then
                        sonraki_hedef_kat <= "11";
                    end if;
                    sonraki_durum <= HAREKETE_HAZIRLIK;
                end if;

            when HAREKETE_HAZIRLIK =>
                if mevcut_kat_s = hedef_kat then
                    sonraki_durum <= KATTA_DUR;

                elsif kapi_kapali_sensor = '1' then

                    sayac_yukle <= '1';
                    sayac_yukle_deger <= CLOCK * KAT_GECIS;

                    if mevcut_kat_s < hedef_kat then
                        sonraki_durum <= YUKARI_HAREKET;
                    else
                        sonraki_durum <= ASAGI_HAREKET;
                    end if;

                else
                    sonraki_durum <= KAPI_KAPAT;
                end if;

            when YUKARI_HAREKET =>
                motor_yukari <= '1';

                if sayac_bitti = '1' then
                    if (mevcut_kat_s + 1) = hedef_kat then
                        sonraki_durum <= KATTA_DUR;
                    else
                        sayac_yukle <= '1';
                        sayac_yukle_deger <= CLOCK * KAT_GECIS;
                    end if;
                end if;

            when ASAGI_HAREKET =>
                motor_asagi <= '1';

                if sayac_bitti = '1' then
                    if (mevcut_kat_s - 1) = hedef_kat then
                        sonraki_durum <= KATTA_DUR;
                    else
                        sayac_yukle <= '1';
                        sayac_yukle_deger <= CLOCK * KAT_GECIS;
                    end if;
                end if;

            when KATTA_DUR =>
                sonraki_durum <= KAPI_AC;

            when KAPI_AC =>
                kapi_acik <= '1';
                sayac_yukle <= '1';
                sayac_yukle_deger <= CLOCK * KAPI_AC_KAPA;

                if sayac_bitti = '1' then
                    sonraki_durum <= KATTA_BEKLE;
                end if;

            when KATTA_BEKLE =>
                kapi_acik <= '1';
                sayac_yukle <= '1';
                sayac_yukle_deger <= CLOCK * KAPI_BEKLE;

                if sayac_bitti = '1' then
                    sonraki_durum <= KAPI_KAPAT;
                end if;

            when KAPI_KAPAT =>
                if asiri_yuk = '1' then
                    sonraki_durum <= KATTA_BEKLE;
                else
                    sayac_yukle <= '1';
                    sayac_yukle_deger <= CLOCK * KAPI_AC_KAPA;

                    if sayac_bitti = '1' and kapi_kapali_sensor = '1' then
                        if istek_var = '1' then
                            sonraki_durum <= HAREKETE_HAZIRLIK;
                        else
                            sonraki_durum <= IDLE;
                        end if;
                    end if;
                end if;

            when ACIL_DURUM =>
                motor_yukari <= '0';
                motor_asagi <= '0';
                kapi_acik <= '0';
                sonraki_durum <= ACIL_DURUM;

        end case;

    end process;

    mevcut_kat <= std_logic_vector(mevcut_kat_s);
    kat_gostergesi <= bekleyen_istekler;

end Behavioral;

