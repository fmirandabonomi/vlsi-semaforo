-- vim: set tabstop=4 shiftwidth=4 expandtab autoindent filetype=vhdl :
library ieee;

use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.all;

entity semaforo is
    generic (
        constant ciclos_verde : integer range 2 to integer'HIGH := 50*12000000;
        constant ciclos_amarillo : integer range 2 to integer'HIGH := 10*12000000
    );
    port (
        clk        : in  std_logic;
        nreset     : in  std_logic;
        a_verde    : out std_logic;
        a_amarillo : out std_logic;
        a_rojo     : out std_logic;
        b_verde    : out std_logic;
        b_amarillo : out std_logic;
        b_rojo     : out std_logic
    );
end semaforo;

architecture arch of semaforo is
    type estado_t is (ESTADO_INICIO,ESTADO_A_VERDE,ESTADO_A_AMARILLO,ESTADO_B_VERDE,ESTADO_B_AMARILLO);
    signal estado_sig, estado : estado_t;
    signal cuenta : std_logic_vector(30 downto 0);
    signal fin_tiempo, inicio_tiempo : std_logic;
    signal luces : std_logic_vector(5 downto 0);
begin
    registros : process (clk)
    begin
        if rising_edge(clk) then
            estado <= ESTADO_INICIO when not nreset else estado_sig;
        end if;
    end process;

    U_TEMPORIZADOR : entity temporizador_31_bit port map (
        clk => clk,
        nreset => nreset,
        cuenta => cuenta,
        fin_tiempo => fin_tiempo,
        inicio_tiempo => inicio_tiempo
    );

    ESTADO_SIGUIENTE : process (all)
    begin
        case (estado) is
            when ESTADO_INICIO => 
                estado_sig <= ESTADO_A_VERDE when fin_tiempo else ESTADO_INICIO;
            when ESTADO_A_VERDE => 
                estado_sig <= ESTADO_A_AMARILLO when fin_tiempo else ESTADO_A_VERDE;
            when ESTADO_A_AMARILLO => 
                estado_sig <= ESTADO_B_VERDE when fin_tiempo else ESTADO_A_AMARILLO;
            when ESTADO_B_VERDE => 
                estado_sig <= ESTADO_B_AMARILLO when fin_tiempo else ESTADO_B_VERDE;
            when ESTADO_B_AMARILLO => 
                estado_sig <= ESTADO_A_VERDE when fin_tiempo else ESTADO_B_AMARILLO;
        end case;
    end process;

    with estado select cuenta <=
        std_logic_vector(to_unsigned(ciclos_verde-1,31)) when ESTADO_INICIO | ESTADO_A_VERDE | ESTADO_B_VERDE,
        std_logic_vector(to_unsigned(ciclos_amarillo-1,31)) when ESTADO_A_AMARILLO | ESTADO_B_AMARILLO;

    a_verde    <= luces(5);
    a_amarillo <= luces(4);
    a_rojo     <= luces(3);
    b_verde    <= luces(2);
    b_amarillo <= luces(1);
    b_rojo     <= luces(0);

    with estado select luces <=
        "001001" when ESTADO_INICIO,
        "100001" when ESTADO_A_VERDE,
        "010001" when ESTADO_A_AMARILLO,
        "001100" when ESTADO_B_VERDE,
        "001010" when ESTADO_B_AMARILLO;

end arch;
