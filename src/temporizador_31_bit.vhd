-- vim: tabstop=4 shiftwidth=4 expandtab autoindent filetype=vhdl :
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity temporizador_31_bit is
    port (
        clk : in std_logic;
        nreset : in std_logic;
        cuenta : in std_logic_vector(30 downto 0);
        fin_tiempo : out std_logic;
        inicio_tiempo : out std_logic
    );
end temporizador_31_bit;

architecture arch of temporizador_31_bit is
    signal estado_sig, estado : unsigned(30 downto 0);
begin
    regs : process (clk)
    begin
        if rising_edge(clk) then
            estado <= 31x"0" when not nreset else estado_sig;
        end if;
    end process;

    inicio_tiempo <= estado ?= 31x"0";
    fin_tiempo <= estado ?= 31x"1";

    estado_sig <= unsigned(cuenta) when inicio_tiempo else estado - 1;
end arch;
