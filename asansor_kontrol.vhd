library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity elevator_fcfs is
    generic (
        FLOORS         : integer := 4;
        MOVE_TIME      : integer := 20; 
        DOOR_OPEN_TIME : integer := 30; 
        DOOR_MOVE_TIME : integer := 10  
    );
    port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        floor_call : in  std_logic_vector(FLOORS-1 downto 0); 
        cabin_call : in  std_logic_vector(FLOORS-1 downto 0);
        overload   : in  std_logic;
        emergency  : in  std_logic;

        current_floor : out integer range 0 to FLOORS-1;
        motor_up      : out std_logic;
        motor_down    : out std_logic;
        door_open     : out std_logic
    );
end entity;

architecture rtl of elevator_fcfs is

    type state_t is (
        IDLE,
        MOVE_UP,
        MOVE_DOWN,
        DOOR_OPENING,
        DOOR_OPENED,
        DOOR_CLOSING,
        EMERGENCY_STOP
    );

    signal state : state_t := IDLE; -- baslangicta idle sinyali

    type queue_t is array (0 to 7) of integer range 0 to FLOORS-1; -- 4 kat oldugu icin istekler kuyruga alinacak
    signal queue : queue_t := (others => 0);
    signal q_head, q_tail : integer range 0 to 7 := 0;

    signal cfloor : integer range 0 to FLOORS-1 := 0; -- anlik kat
    signal target : integer range 0 to FLOORS-1 := 0; -- hedef kat

    signal timer : integer := 0;

begin

    current_floor <= cfloor;

    process(clk, rst)
    begin
        if rst = '1' then -- tum durumlar baslangic degerine alinir
            state <= IDLE;
            cfloor <= 0;
            motor_up <= '0';
            motor_down <= '0';
            door_open <= '0';
            q_head <= 0;
            q_tail <= 0;
            timer <= 0;

        elsif rising_edge(clk) then -- saat darbesinin her yukselen kenarina gore 

            if emergency = '1' then -- acil durum kontrolü (overload durumu var mi)
                state <= EMERGENCY_STOP;
            end if;

    
            for i in 0 to FLOORS-1 loop
                if floor_call(i) = '1' or cabin_call(i) = '1' then -- kabin veya kat cagrisi var mi her bit kontrol edilir
                    queue(q_tail) <= i; -- varsa kuyruga eklenir bu cagri
                    q_tail <= q_tail + 1;
                end if;
            end loop;

            case state is -- durum kontrolu

                when IDLE =>
                    motor_up <= '0';
                    motor_down <= '0';
                    door_open <= '0';

                    if q_head /= q_tail then -- Kuyrukta bekleyen bir istek var m? kontrolü (q_head, q_tail'e esit degilse istek vardir)
                        target <= queue(q_head); -- kuyrugun basindaki istegi hedefe ata (cunku first come first served FCFS mantigi)
                        q_head <= q_head + 1;

                        if target > cfloor then -- hedef bulunan kattan yukardaysa yukari hareket
                            state <= MOVE_UP;
                            timer <= 0;
                        elsif target < cfloor then -- hedef bulunan kattan asagidaysa asagi hareket
                            state <= MOVE_DOWN;
                            timer <= 0;
                        else
                            state <= DOOR_OPENING;
                            timer <= 0;
                        end if;
                    end if;

                when MOVE_UP =>
                    motor_up <= '1';
                    motor_down <= '0';
                    door_open <= '0';
                    timer <= timer + 1; -- katlar arasi gecis suresini say

                    if timer = MOVE_TIME then -- MOVE_TIME kadar sure doldugunda kat gecilmis kabul edilir
                        cfloor <= cfloor + 1; -- yukari kat gecisi
                        timer <= 0;
                        if cfloor + 1 = target then -- gelinen kat hedef kat mi kontrolu
                            motor_up <= '0';
                            state <= DOOR_OPENING;
                        end if;
                    end if;

                when MOVE_DOWN =>
                    motor_up <= '0';
                    motor_down <= '1';
                    door_open <= '0';
                    timer <= timer + 1; -- katlar arasi gecis suresini say

                    if timer = MOVE_TIME then -- MOVE_TIME kadar sure doldugunda kat gecilmis kabul edilir
                        cfloor <= cfloor - 1; -- asagi kat gecisi
                        timer <= 0;
                        if cfloor - 1 = target then
                            motor_down <= '0';
                            state <= DOOR_OPENING;
                        end if;
                    end if;

                when DOOR_OPENING =>
                    motor_up <= '0';
                    motor_down <= '0';
                    timer <= timer + 1;

                    if timer = DOOR_MOVE_TIME then -- Kapi mekanizmasinin açilmasi için gereken süre
                        door_open <= '1';
                        timer <= 0;
                        state <= DOOR_OPENED;
                    end if;

                when DOOR_OPENED =>
                    door_open <= '1';
                    timer <= timer + 1;

                    if timer = DOOR_OPEN_TIME then -- DOOR_OPEN_TIME süresince yolcularin binmesi/inmesi için bekle
                        if overload = '0' then -- overload kontrolü
                            timer <= 0;
                            state <= DOOR_CLOSING;
                        end if;
                    end if;

                when DOOR_CLOSING =>
                    door_open <= '1';
                    timer <= timer + 1;

                    if timer = DOOR_MOVE_TIME then -- Kapi mekanizmasinin kapanmasi için gereken süre
                        door_open <= '0';
                        timer <= 0;
                        state <= IDLE;
                    end if;

                when EMERGENCY_STOP =>
                    motor_up <= '0';
                    motor_down <= '0';
                    door_open <= '1';

                    if emergency = '0' then
                        state <= IDLE;
                    end if;

            end case;
        end if;
    end process;

end architecture;

