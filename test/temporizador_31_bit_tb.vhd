-- vim: set tabstop=4 shiftwidth=4 expandtab autoindent filetype=vhdl :
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use work.all;

entity temporizador_31_bit_tb is
end temporizador_31_bit_tb;

architecture tb of temporizador_31_bit_tb is
    constant periodo : time := 1 sec;
    signal clk : std_logic;
    signal nreset : std_logic;
    constant cuenta : std_logic_vector(30 downto 0) := std_logic_vector(to_unsigned(50-1,30));
    signal fin_tiempo : std_logic;
    signal inicio_tiempo : std_logic;
begin
    U_DUT : entity temporizador_31_bit port map(
        clk => clk,
        nreset => nreset,
        cuenta => cuenta,
        fin_tiempo => fin_tiempo,
        inicio_tiempo => inicio_tiempo
    );
    reloj : process
    begin
        clk <= '0';
        wait for periodo/2;
        clk <= '1';
        wait for periodo/2;
    end process;

    estimulo : process
    begin
        nreset <= '0';
        wait until rising_edge(clk);
        wait for periodo/4;
        nreset <= '1';
        wait for 101*periodo;
        finish;
    end process;
end tb;
