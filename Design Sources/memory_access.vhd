----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.11.2026 11:45:50
-- Design Name: 
-- Module Name: Memory_Access - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_defs_pkg.all;
use IEEE.NUMERIC_STD.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity memory_Access is
  Port ( clk, mem_write_en_EX_MEM, rd_write_en_EX_MEM: in STD_LOGIC;
         instruction_EX_MEM, alu_pre_result_EX_MEM, alu_result_EX_MEM, rs2_value_EX_MEM: in STD_LOGIC_VECTOR(31 downto 0);
         rd_addr_EX_MEM, op_class_EX_MEM: in STD_LOGIC_VECTOR(4 downto 0);
         select_WB_data_EX_MEM: in STD_LOGIC_VECTOR(1 downto 0);
         curr_pc_EX_MEM, next_pc_EX_MEM: in type_PC_12_bits;
         
         --outputs
         curr_pc_MEM_WB: out type_PC_12_bits; --only purpose is for Trace.log
         mem_out_MEM_WB, instruction_MEM_WB, alu_result_MEM_WB: out STD_LOGIC_VECTOR(31 downto 0);
         next_pc_MEM_WB: out STD_LOGIC_VECTOR(31 downto 0);
         op_class_MEM_WB, rd_addr_MEM_WB: out STD_LOGIC_VECTOR(4 downto 0);
         select_WB_data_MEM_WB: out STD_LOGIC_VECTOR(1 downto 0); 
         rd_write_en_MEM_WB: out STD_LOGIC
         
         
  );
end memory_Access;

architecture Behavioral of memory_Access is

begin

    DATA_MEMORY: entity work.data_memory port map ( addra=>alu_pre_result_EX_MEM(13 downto 2), 
        dina=>rs2_value_EX_MEM, 
        wea=>mem_write_en_EX_MEM, 
        clk=>clk, 
        --output
        douta=>mem_out_MEM_WB );
                
  
  process (clk) is
  begin
    if rising_edge(clk) then
         instruction_MEM_WB<=instruction_EX_MEM;
         alu_result_MEM_WB<=alu_result_EX_MEM;
         curr_pc_MEM_WB<=curr_pc_EX_MEM;
         next_pc_MEM_WB<=std_logic_vector(resize(signed(next_pc_EX_MEM), 32));
         op_class_MEM_WB<=op_class_EX_MEM;
         rd_addr_MEM_WB<=rd_addr_EX_MEM;
         select_WB_data_MEM_WB<=select_WB_data_EX_MEM;
         rd_write_en_MEM_WB<=rd_write_en_EX_MEM;
    end if;
  end process;              
    

end Behavioral;
