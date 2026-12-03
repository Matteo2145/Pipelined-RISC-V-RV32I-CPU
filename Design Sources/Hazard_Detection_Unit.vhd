
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_defs_pkg.all;



entity Hazard_Detection_Unit is
  Port (op_class_ID_EX : in STD_LOGIC_VECTOR(4 downto 0); 
        rd_addr_ID_EX  : in STD_LOGIC_VECTOR(4 downto 0); 
        rs1_addr_IF_ID : in STD_LOGIC_VECTOR(4 downto 0); -- instruction(19 downto 15) in ID
        rs2_addr_IF_ID : in STD_LOGIC_VECTOR(4 downto 0); -- instruction(24 downto 20) in ID
        PC_selection_EX_IF: in STD_LOGIC; --in case of a taken branch (before the Load op.): NO STALL
        --op_code: in STD_LOGIC_VECTOR(4 downto 0); -- instruction(6 downto 4) in ID, in case of OP-IMM there is no need for checking rs2
        --outputs
        stall: out STD_LOGIC:='0'
   );
end Hazard_Detection_Unit;

architecture Behavioral of Hazard_Detection_Unit is
    
begin
    -- Stall only if the instruction in EX is a LOAD (CLASS_L) 
    -- and its destination register (-/ x0) is the same as rs1 or rs2 of the instruction in ID
    stall <= '1' when (PC_selection_EX_IF='0' and op_class_ID_EX = CLASS_L and 
                       rd_addr_ID_EX /= "00000" and 
                       (rd_addr_ID_EX = rs1_addr_IF_ID or rd_addr_ID_EX = rs2_addr_IF_ID)) 
                 else '0';

end Behavioral;
