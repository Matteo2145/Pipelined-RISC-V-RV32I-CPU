----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05.05.2026 13:58:01
-- Design Name: 
-- Module Name: memory_write_back - Behavioral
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
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Write_Back is
  Port (    
         mem_out_MEM_WB, alu_result_MEM_WB: in STD_LOGIC_VECTOR(31 downto 0);
         next_pc_MEM_WB: in STD_LOGIC_VECTOR(31 downto 0);
         rd_addr_MEM_WB: in STD_LOGIC_VECTOR(4 downto 0);
         select_WB_data_MEM_WB: in STD_LOGIC_VECTOR(1 downto 0); 
         rd_write_en_MEM_WB: in STD_LOGIC;
         --Outputs
         rd_write_en_WB: out STD_LOGIC;
         rd_value_WB: out STD_LOGIC_VECTOR(31 downto 0):=(others=>('0'));
         rd_addr_WB : out STD_LOGIC_VECTOR (4 downto 0):=(others=>('0'))
          
         );
end Write_Back;

architecture Behavioral of Write_Back is


begin

      -- Combinatory selection of rd_value saved in the REG_FILE
    with select_WB_data_MEM_WB select
    rd_value_WB <= mem_out_MEM_WB    when "00", -- Load (LW, LH, LB...)
                   alu_result_MEM_WB when "01", -- Operazioni ALU / LUI / AUIPC
                   next_pc_MEM_WB    when "10", -- JAL / JALR (PC + 4)
                   (others => '0')   when others;
            
     
       
       
        rd_write_en_WB<=rd_write_en_MEM_WB;
        rd_addr_WB <=rd_addr_MEM_WB;
    

end Behavioral;
