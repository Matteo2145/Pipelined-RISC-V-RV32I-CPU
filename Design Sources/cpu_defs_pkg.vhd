library ieee;
use ieee.std_logic_1164.all;

package cpu_defs_pkg is
    -- Metti qui la definizione dell'enumerato
    type stato is (IFETCH, ID, EX, MEM, WB);
    -- used for all PC registers having 12 bits
    subtype type_PC_12_bits is STD_LOGIC_VECTOR(11 downto 0);
    
     constant CLASS_J : std_logic_vector(4 downto 0) := "10000";
    constant CLASS_B : std_logic_vector(4 downto 0) := "01000";
    constant CLASS_L : std_logic_vector(4 downto 0) := "00100";
    constant CLASS_S : std_logic_vector(4 downto 0) := "00010";
    constant CLASS_O : std_logic_vector(4 downto 0) := "00001";
    constant CLASS_NONE : std_logic_vector(4 downto 0) := "00000";
end package cpu_defs_pkg;
