library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_elevator is
end entity;

architecture sim of tb_elevator is

    constant FLOORS : integer := 4;

    signal clk        : std_logic := '0';
    signal rst        : std_logic := '1';
    signal floor_call : std_logic_vector(FLOORS-1 downto 0) := (others => '0');
    signal cabin_call : std_logic_vector(FLOORS-1 downto 0) := (others => '0');
    signal overload   : std_logic := '0';
    signal emergency  : std_logic := '0';

    signal current_floor : integer range 0 to FLOORS-1;
    signal motor_up      : std_logic;
    signal motor_down    : std_logic;
    signal door_open     : std_logic;

begin
    clk <= not clk after 10 ns; -- SAAT S?NYAL? ÜRET?M?: 10ns dü?ük, 10ns yüksek -> 20ns periyot (50 MHz)

    uut : entity work.elevator_fcfs -- UUT (Asansör Modülü) Ba?lant?s? (Port Map)
        port map (
            clk => clk,
            rst => rst,
            floor_call => floor_call,
            cabin_call => cabin_call,
            overload => overload,
            emergency => emergency,
            current_floor => current_floor,
            motor_up => motor_up,
            motor_down => motor_down,
            door_open => door_open
        );

    stimulus : process
    begin
        rst <= '1';
        wait for 100 ns;
        rst <= '0';
        wait for 40 ns;

        floor_call(3) <= '1';
        wait for 40 ns;
        floor_call(3) <= '0';

        wait for 3000 ns; 

        overload <= '1';
        report "Asansor 3. kata vardi ve kapi acikken yuk bindi.";
        
        wait for 300 ns;
       
        emergency <= '1';
        wait for 400 ns;

        emergency <= '0';
        overload <= '0';
        
        wait for 40 ns;
        floor_call(2) <= '1';
        wait for 40 ns;
        floor_call(2) <= '0';
        wait for 100 ns;
        

	wait for 40 ns;
        floor_call(1) <= '1';
        wait for 40 ns;
        floor_call(1) <= '0';
        wait for 100 ns;

        

        wait;
    end process;
end architecture;

