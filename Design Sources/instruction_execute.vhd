library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.cpu_defs_pkg.all;

entity instruction_execute is
  Port (
        rs1_value_ID_EX, rs2_value_ID_EX, immediate_ID_EX, instruction_ID_EX: in STD_LOGIC_VECTOR(31 downto 0);
        curr_pc_ID_EX, next_pc_ID_EX: in STD_LOGIC_VECTOR(11 downto 0);
        curr_pc_32_EX: in STD_LOGIC_VECTOR(31 downto 0); -- PC value (extended to 32 bits) used by the ALU
        cond_opcode, alu_opcode: in STD_LOGIC_VECTOR(2 downto 0);
        a, b, f7, is_lui, clk: in STD_LOGIC;
        rd_write_en_ID_EX: in STD_LOGIC;
        rd_addr_ID_EX, op_class_ID_EX: in STD_LOGIC_VECTOR(4 downto 0);
        mem_write_enable_ID_EX: in STD_LOGIC;
        select_WB_data_ID_EX: in STD_LOGIC_VECTOR(1 downto 0);
        flush: in STD_LOGIC := '0';
        
        -- Forwarding Unit inputs from ID/EX and MEM/WB
        FU_rs1_addr_ID_EX, FU_rs2_addr_ID_EX: in STD_LOGIC_VECTOR(4 downto 0);
        FU_rd_addr_MEM_WB: in STD_LOGIC_VECTOR(4 downto 0);
        FU_alu_result_MEM_WB: in STD_LOGIC_VECTOR(31 downto 0); -- Collegare a rd_value_WB
        FU_rd_write_en_MEM_WB: in STD_LOGIC; 
        
        -- Outputs
        alu_pre_result_EX_MEM, alu_result_EX_MEM, rs2_value_EX_MEM: out STD_LOGIC_VECTOR(31 downto 0);
        instruction_EX_MEM: out STD_LOGIC_VECTOR(31 downto 0);
        next_pc_EX_MEM, curr_pc_EX_MEM: out STD_LOGIC_VECTOR(11 downto 0);
        rd_write_en_EX_MEM: out STD_LOGIC;
        rd_addr_EX_MEM, op_class_EX_MEM: out STD_LOGIC_VECTOR(4 downto 0);
        mem_write_enable_EX_MEM: out STD_LOGIC;
        select_WB_data_EX_MEM: out STD_LOGIC_VECTOR(1 downto 0);
        alu_pre_result_EX_IF: out STD_LOGIC_VECTOR(31 downto 0);
        PC_selection_EX_IF: out STD_LOGIC
   );
end instruction_execute;

architecture Behavioral of instruction_execute is

    signal sig_alu_pre_result: STD_LOGIC_VECTOR(31 downto 0);
    signal sig_alu_result_EX_MEM: STD_LOGIC_VECTOR(31 downto 0);
    signal sig_branch_cond: STD_LOGIC;
    signal sig_PC_selection_EX_IF: STD_LOGIC := '0';
    signal sig_rs1_value, sig_rs2_value: STD_LOGIC_VECTOR(31 downto 0); -- Values provided by the Forwarding Unit
    signal sig_rd_addr_EX_MEM: STD_LOGIC_VECTOR(4 downto 0);
    signal sig_rd_write_en_EX_MEM: STD_LOGIC;

begin

    COMP: entity work.comp 
        port map (
            rs1_value   => sig_rs1_value, 
            rs2_value   => sig_rs2_value, 
            cond_opcode => cond_opcode,
            clk         => clk, 
            branch_cond => sig_branch_cond
        );

    ALU: entity work.ALU 
        port map (
            curr_pc        => curr_pc_32_EX, 
            rs1_value      => sig_rs1_value, 
            rs2_value      => sig_rs2_value,
            immediate      => immediate_ID_EX, 
            a              => a, 
            b              => b, 
            f7             => f7, 
            is_lui         => is_lui, 
            alu_opcode     => alu_opcode, 
            clk            => clk, 
            alu_result     => sig_alu_result_EX_MEM,
            alu_pre_result => sig_alu_pre_result
        );  
            
    FORWARDING_UNIT: entity work.Forwarding_Unit 
        port map (
            FU_rs1_addr_ID_EX     => FU_rs1_addr_ID_EX, 
            FU_rs2_addr_ID_EX     => FU_rs2_addr_ID_EX,
            FU_rd_addr_EX_MEM     => sig_rd_addr_EX_MEM,
            FU_rd_addr_MEM_WB     => FU_rd_addr_MEM_WB,
            FU_alu_result_EX_MEM  => sig_alu_result_EX_MEM, 
            FU_alu_result_MEM_WB  => FU_alu_result_MEM_WB,
            FU_rs1_value_ID_EX    => rs1_value_ID_EX, 
            FU_rs2_value_ID_EX    => rs2_value_ID_EX,
            FU_rd_write_en_EX_MEM => sig_rd_write_en_EX_MEM, 
            FU_rd_write_en_MEM_WB => FU_rd_write_en_MEM_WB,
            -- Outputs
            FU_rs1_value          => sig_rs1_value, 
            FU_rs2_value          => sig_rs2_value
        );
            
    -- Assegnazione uscite combinatorie e registri interni
    alu_pre_result_EX_MEM <= sig_alu_pre_result;
    alu_pre_result_EX_IF  <= sig_alu_pre_result;   
    alu_result_EX_MEM     <= sig_alu_result_EX_MEM;
    rd_addr_EX_MEM        <= sig_rd_addr_EX_MEM;
    rd_write_en_EX_MEM    <= sig_rd_write_en_EX_MEM;
    
    sig_PC_selection_EX_IF <= '1' when ((sig_branch_cond = '1' and op_class_ID_EX = CLASS_B) or (op_class_ID_EX = CLASS_J)) else '0';

    process (clk) is
    begin
        if rising_edge(clk) then
            if (flush = '1') then
                sig_rd_write_en_EX_MEM <= '0';
                mem_write_enable_EX_MEM <= '0';
                op_class_EX_MEM <= CLASS_NONE;
                PC_selection_EX_IF <= '0';
            else
                sig_rd_write_en_EX_MEM <= rd_write_en_ID_EX;
                mem_write_enable_EX_MEM <= mem_write_enable_ID_EX;
                op_class_EX_MEM <= op_class_ID_EX;
                PC_selection_EX_IF <= sig_PC_selection_EX_IF;
            end if; 
            
            next_pc_EX_MEM        <= next_pc_ID_EX;
            curr_pc_EX_MEM        <= curr_pc_ID_EX;
            instruction_EX_MEM    <= instruction_ID_EX;
            sig_rd_addr_EX_MEM    <= rd_addr_ID_EX;
            select_WB_data_EX_MEM <= select_WB_data_ID_EX;
            rs2_value_EX_MEM      <= sig_rs2_value; -- Dato aggiornato per la Store
        end if;
    end process;

end Behavioral;
