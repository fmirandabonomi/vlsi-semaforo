-- vim: tabstop=4 shiftwidth=4 expandtab autoindent filetype=vhdl :
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use work.all;

entity semaforo_tb is
end semaforo_tb;

architecture tb of semaforo_tb is
        constant periodo : time := 1 sec;
        constant ciclos_verde : integer := 50;
        constant ciclos_amarillo : integer := 10;
        signal clk : std_logic;
        signal nreset : std_logic;
        signal luces : std_logic_vector(5 downto 0);
        signal a_verde : std_logic;
        signal a_amarillo : std_logic;
        signal a_rojo : std_logic;
        signal b_verde : std_logic;
        signal b_amarillo : std_logic;
        signal b_rojo : std_logic;
begin
    U_SEMAFORO : entity semaforo generic map (
        ciclos_verde => ciclos_verde,
        ciclos_amarillo => ciclos_amarillo
    ) port map (
        clk => clk,
        nreset => nreset,
        a_verde => a_verde,
        a_amarillo => a_amarillo,
        a_rojo => a_rojo,
        b_verde => b_verde,
        b_amarillo => b_amarillo,
        b_rojo => b_rojo
    );

    reloj : process
    begin
        clk <= '0';
        wait for periodo/2;
        clk <= '1';
        wait for periodo/2;
    end process;

    luces(5) <= a_verde;
    luces(4) <= a_amarillo;
    luces(3) <= a_rojo;
    luces(2) <= b_verde;
    luces(1) <= b_amarillo;
    luces(0) <= b_rojo;

    prueba : process
    begin
        nreset <= '0';
        wait until rising_edge(clk);
        wait for periodo/4;
        nreset <= '1';
        wait for periodo;
        assert luces = "001001";
        wait for ciclos_verde*periodo;
        assert luces = "100001";
        wait for ciclos_verde*periodo;
        assert luces = "010001";
        wait for ciclos_amarillo*periodo;
        assert luces = "001100";
        wait for ciclos_verde*periodo;
        assert luces = "001010";
        wait for ciclos_amarillo*periodo;
        assert luces = "100001";
        wait for periodo;
        finish;
    end process;
end tb;
