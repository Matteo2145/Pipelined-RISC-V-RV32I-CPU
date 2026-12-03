----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.11.2026 13:30:07
-- Design Name: 
-- Module Name: Forwarding_Unit - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

--

entity Forwarding_Unit is
  Port ( FU_rs1_addr_ID_EX, FU_rs2_addr_ID_EX: in STD_LOGIC_VECTOR(4 downto 0); --FU= Forwarding Unit
         
         FU_rd_addr_EX_MEM,FU_rd_addr_MEM_WB: in STD_LOGIC_VECTOR(4 downto 0); --Adress of rd
         FU_alu_result_EX_MEM, FU_alu_result_MEM_WB:in STD_LOGIC_VECTOR(31 downto 0); --values that might be forwarded
         FU_rs1_value_ID_EX, FU_rs2_value_ID_EX: in STD_LOGIC_VECTOR(31 downto 0); --values frome the Register
         FU_rd_write_en_EX_MEM, FU_rd_write_en_MEM_WB: in STD_LOGIC;
         --outptuts
         FU_rs1_value, FU_rs2_value: out STD_LOGIC_VECTOR(31 downto 0) 
         );
end Forwarding_Unit;

architecture Behavioral of Forwarding_Unit is

begin
    
   --rs1 with priority
  
    FU_rs1_value <= FU_alu_result_EX_MEM when (FU_rs1_addr_ID_EX = FU_rd_addr_EX_MEM and FU_rd_write_en_EX_MEM='1' 
                                               and FU_rd_addr_EX_MEM /= "00000" ) else
                FU_alu_result_MEM_WB  when (FU_rs1_addr_ID_EX = FU_rd_addr_MEM_WB and FU_rd_write_en_MEM_WB='1'
                                            and FU_rd_addr_EX_MEM /= "00000") else
                FU_rs1_value_ID_EX;

                        
    --rs2 with priority
    FU_rs2_value <= FU_alu_result_EX_MEM when (FU_rs2_addr_ID_EX = FU_rd_addr_EX_MEM and FU_rd_write_en_EX_MEM='1'
                                                and FU_rd_addr_EX_MEM /= "00000") else
                FU_alu_result_MEM_WB  when (FU_rs2_addr_ID_EX = FU_rd_addr_MEM_WB and FU_rd_write_en_MEM_WB='1'
                                            and FU_rd_addr_EX_MEM /= "00000") else
                FU_rs2_value_ID_EX;


end Behavioral;
