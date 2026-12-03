----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06.05.2026 14:39:11
-- Design Name: 
-- Module Name: top_CPU - Behavioral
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

entity top_CPU is
  Port ( clk : in STD_LOGIC;
         rst : in STD_LOGIC;
        led_debug: out STD_LOGIC_VECTOR (11 downto 0));
end top_CPU;

architecture Behavioral of top_CPU is
    
    
    
     --IF/ID 
        signal sig_curr_pc_IF_ID, sig_next_pc_IF_ID: type_PC_12_bits;
        signal sig_instruction_IF_ID: STD_LOGIC_VECTOR(31 downto 0);
    --ID stage
        signal sig_rd_write_en_WB: STD_LOGIC;
        signal sig_rd_value_WB: STD_LOGIC_VECTOR(31 downto 0);
        signal sig_rd_addr_WB : STD_LOGIC_VECTOR (4 downto 0);
        signal cond_opcode, alu_opcode: STD_LOGIC_VECTOR(2 downto 0); --used only in EX stage
        signal a ,b, f7, is_lui: STD_LOGIC;
    --ID/EX
        signal sig_curr_pc_ID_EX, sig_next_pc_ID_EX: type_PC_12_bits;
        signal sig_instruction_ID_EX, sig_immediate_ID_EX: STD_LOGIC_VECTOR(31 downto 0);
        signal sig_rs1_value_ID_EX, sig_rs2_value_ID_EX: STD_LOGIC_VECTOR(31 downto 0);
        signal sig_rd_write_en_ID_EX, sig_mem_write_en_ID_EX: STD_LOGIC;
        signal sig_rd_addr_ID_EX: STD_LOGIC_VECTOR(4 downto 0);
        signal sig_op_class_ID_EX: STD_LOGIC_VECTOR (4 downto 0);
        signal sig_select_WB_data_ID_EX: STD_LOGIC_VECTOR(1 downto 0);
    --EX stage
        signal sig_curr_pc_32_EX: STD_LOGIC_VECTOR(31 downto 0); --signed extended current PC to use in ALU;
    --EX/IF stage (BRANCH)  
        signal sig_alu_pre_result_EX_IF: STD_LOGIC_VECTOR(31 downto 0);
        --Selects the next PC value and is responsible for FLUSH
        signal sig_PC_selection_EX_IF: STD_LOGIC;
    --EX/MEM
        signal sig_curr_pc_EX_MEM, sig_next_pc_EX_MEM: type_PC_12_bits;
        signal sig_instruction_EX_MEM: STD_LOGIC_VECTOR(31 downto 0);
        signal sig_rs2_value_EX_MEM: STD_LOGIC_VECTOR(31 downto 0); --value to be written in DMEM
        signal sig_rd_write_en_EX_MEM, sig_mem_write_en_EX_MEM: STD_LOGIC;
        signal sig_rd_addr_EX_MEM,sig_op_class_EX_MEM : STD_LOGIC_VECTOR(4 downto 0);
        signal sig_alu_pre_result_EX_MEM, sig_alu_result_EX_MEM: STD_LOGIC_VECTOR(31 downto 0); --address to write in DMEM (13 downto 2)
        signal sig_select_WB_data_EX_MEM: STD_LOGIC_VECTOR(1 downto 0);
        
    --MEM stage
        signal sig_instruction_MEM_WB: STD_LOGIC_VECTOR(31 downto 0);
        
    --MEM/WB
        signal sig_next_pc_32_MEM_WB: STD_LOGIC_VECTOR(31 downto 0); --PC+4 (extended to 32 bits in Mem_Access stage, it could be saved in a Reg, e.g. JALR,JAL).
        signal sig_alu_result_MEM_WB:STD_LOGIC_VECTOR(31 downto 0);
        signal sig_mem_out_MEM_WB:STD_LOGIC_VECTOR(31 downto 0);
        signal sig_rd_write_en_MEM_WB: STD_LOGIC;
        signal sig_rd_addr_MEM_WB,sig_op_class_MEM_WB : STD_LOGIC_VECTOR(4 downto 0); 
        signal sig_select_WB_data_MEM_WB: STD_LOGIC_VECTOR(1 downto 0);    
        signal sig_curr_pc_MEM_WB: type_PC_12_bits;
    --WB stage (Decided to create them in ID stage)
        --signal sig_rd_write_en_WB: STD_LOGIC;
        --signal sig_rd_value_WB: STD_LOGIC_VECTOR(31 downto 0);
        --signal sig_rd_addr_WB : STD_LOGIC_VECTOR (4 downto 0);
    
    
   
    signal sig_dina_ireg_IF  : STD_LOGIC_VECTOR(31 downto 0);
    
    
    signal sig_wea_ireg_IF: STD_LOGIC;
    
    signal flush: STD_LOGIC:='0';
    signal stall: STD_LOGIC:='0';
    --Signal created for the Forwadring Units
    signal sig_rs1_addr_ID_EX, sig_rs2_addr_ID_EX: STD_LOGIC_VECTOR(4 downto 0);
  
     
     

    
    
    
        -- Impedisce a Vivado di ottimizzare o cancellare l'intera architettura della CPU
    attribute dont_touch : string;
    attribute dont_touch of Behavioral : architecture is "true";


begin


            
  
    INSTRUCTION_FETCH: entity work.instruction_fetch port map (--in
    clk=>clk, 
    alu_pre_result_EX_IF=>sig_alu_pre_result_EX_IF, 
    PC_selection_EX_IF=>sig_PC_selection_EX_IF,
    rst=>rst, 
    dina=>sig_dina_ireg_IF, 
    wea=>sig_wea_ireg_IF, 
    stall=>stall,
    --outputs
    next_pc_IF_ID=>sig_next_pc_IF_ID, 
    curr_pc_IF_ID=>sig_curr_pc_IF_ID, 
    instruction_IF_ID=>sig_instruction_IF_ID
    );

    INSTRUCTION_DECODE: entity work.instruction_decode port map (instruction=>sig_instruction_IF_ID, 
        rd_addr_WB=>sig_rd_addr_WB, 
        rd_write_en_WB=>sig_rd_write_en_WB, 
        rd_value_WB=>sig_rd_value_WB, clk=>clk, 
        PC_selection_EX_IF=>flush,
        curr_pc_IF_ID=>sig_curr_pc_IF_ID, 
        next_pc_IF_ID=>sig_next_pc_IF_ID,
        --outputs
        alu_opcode=>alu_opcode, 
        a=>a, 
        b=>b,
        cond_opcode=> cond_opcode, 
        immediate_ID_EX=>sig_immediate_ID_EX, 
        rs1_value_ID_EX=>sig_rs1_value_ID_EX, 
        rs2_value_ID_EX=>sig_rs2_value_ID_EX, 
        f7=>f7, 
        is_lui=>is_lui, 
        op_class_ID_EX=>sig_op_class_ID_EX,
        curr_pc_ID_EX=>sig_curr_pc_ID_EX, 
        next_pc_ID_EX=>sig_next_pc_ID_EX, 
        instruction_ID_EX=>sig_instruction_ID_EX, 
        select_WB_data_ID_EX=>sig_select_WB_data_ID_EX,
        rd_write_en_ID_EX=>sig_rd_write_en_ID_EX, 
        rd_addr_ID_EX=>sig_rd_addr_ID_EX, 
        mem_write_enable_ID_EX=>sig_mem_write_en_ID_EX,
        rs1_addr_ID_EX=>sig_rs1_addr_ID_EX, 
        rs2_addr_ID_EX=>sig_rs2_addr_ID_EX,
        stall=>stall
        );

    INSTRUCTION_EXECUTE: entity work.instruction_execute port map (rs1_value_ID_EX=>sig_rs1_value_ID_EX, 
        rs2_value_ID_EX=>sig_rs2_value_ID_EX,
        cond_opcode=>cond_opcode, 
        curr_pc_32_EX=>sig_curr_pc_32_EX, 
        curr_pc_ID_EX=>sig_curr_pc_ID_EX,
        next_pc_ID_EX=>sig_next_pc_ID_EX, 
        a=>a, 
        b=>b, 
        f7=>f7, 
        is_lui=>is_lui, 
        rd_write_en_id_ex=>sig_rd_write_en_ID_EX, 
        rd_addr_id_ex=>sig_rd_addr_ID_EX,
        immediate_ID_EX=>sig_immediate_ID_EX, 
        alu_opcode=>alu_opcode, 
        op_class_ID_EX=>sig_op_class_ID_EX,
        mem_write_enable_ID_EX=>sig_mem_write_en_ID_EX, 
        select_WB_data_ID_EX=>sig_select_WB_data_ID_EX,
        instruction_ID_EX=>sig_instruction_ID_EX,  
        clk=>clk, 
        flush=>flush,
        FU_rs1_addr_ID_EX=>sig_rs1_addr_ID_EX, 
        FU_rs2_addr_ID_EX=>sig_rs2_addr_ID_EX, 
        FU_rd_addr_MEM_WB=>sig_rd_addr_MEM_WB,
        FU_alu_result_MEM_WB=>sig_rd_value_WB, 
        FU_rd_write_en_MEM_WB=>sig_rd_write_en_MEM_WB,
        --outputs
        PC_selection_EX_IF=>sig_PC_selection_EX_IF, 
        alu_pre_result_EX_MEM=>sig_alu_pre_result_EX_MEM, 
        alu_result_EX_MEM=>sig_alu_result_EX_MEM, 
        alu_pre_result_EX_IF=>sig_alu_pre_result_EX_IF,
        curr_PC_EX_MEM=>sig_curr_pc_EX_MEM, 
        next_PC_EX_MEM=>sig_next_pc_EX_MEM, 
        instruction_EX_MEM=>sig_instruction_EX_MEM,
        rs2_value_EX_MEM=>sig_rs2_value_EX_MEM, 
        rd_write_en_EX_MEM=>sig_rd_write_en_EX_MEM, 
        mem_write_enable_EX_MEM=>sig_mem_write_en_EX_MEM,
        rd_addr_EX_MEM=>sig_rd_addr_EX_MEM, 
        op_class_EX_MEM=>sig_op_class_EX_MEM, 
        select_WB_data_EX_MEM=>sig_select_WB_data_EX_MEM
         );
                  
        MEMORY_ACCESS: entity work.memory_Access port map( --inputs
        clk=>clk, 
        mem_write_en_EX_MEM=>sig_mem_write_en_EX_MEM,
        rd_write_en_EX_MEM=>sig_rd_write_en_EX_MEM, 
        instruction_EX_MEM=>sig_instruction_EX_MEM,
        alu_pre_result_EX_MEM=>sig_alu_pre_result_EX_MEM, 
        alu_result_EX_MEM=>sig_alu_result_EX_MEM,
        rs2_value_EX_MEM=>sig_rs2_value_EX_MEM, 
        rd_addr_EX_MEM=>sig_rd_addr_EX_MEM, 
        op_class_EX_MEM=>sig_op_class_EX_MEM,
        select_WB_data_EX_MEM=>sig_select_WB_data_EX_MEM, 
        curr_pc_EX_MEM=>sig_curr_pc_EX_MEM, 
        next_pc_EX_MEM=>sig_next_pc_EX_MEM,
        --outputs
        mem_out_MEM_WB=>sig_mem_out_MEM_WB, 
        instruction_MEM_WB=>sig_instruction_MEM_WB, 
        alu_result_MEM_WB=>sig_alu_result_MEM_WB,
        next_pc_MEM_WB=>sig_next_pc_32_MEM_WB, 
        op_class_MEM_WB=>sig_op_class_MEM_WB, 
        rd_addr_MEM_WB=>sig_rd_addr_MEM_WB,
        select_WB_data_MEM_WB=>sig_select_WB_data_MEM_WB, 
        rd_write_en_MEM_WB=>sig_rd_write_en_MEM_WB,
        curr_pc_MEM_WB=>sig_curr_pc_MEM_WB
        );
        
        WRITE_BACK: entity work.Write_Back port map (--inputs
        mem_out_MEM_WB=>sig_mem_out_MEM_WB, 
        alu_result_MEM_WB=>sig_alu_result_MEM_WB, 
        next_pc_MEM_WB=>sig_next_pc_32_MEM_WB,
        rd_addr_MEM_WB=>sig_rd_addr_MEM_WB, 
        select_WB_data_MEM_WB=>sig_select_WB_data_MEM_WB, 
        rd_write_en_MEM_WB=>sig_rd_write_en_MEM_WB,
        --outputs 
        rd_write_en_WB=>sig_rd_write_en_WB,
        rd_value_WB=>sig_rd_value_WB, rd_addr_WB=>sig_rd_addr_WB
        
        );
        
        
   

   
    sig_curr_pc_32_EX <= std_logic_vector(resize(signed(sig_curr_pc_ID_EX), 32)); --pc extended to 32 bits
   
    led_debug <= sig_curr_pc_IF_ID;
     
    flush<=sig_PC_selection_EX_IF;
    
    
    
end Behavioral;
