----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.04.2026 14:14:43
-- Design Name: 
-- Module Name: instruction_decode - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;
use work.cpu_defs_pkg.all;
-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity instruction_decode is
  Port ( instruction, rd_value_WB: in STD_LOGIC_VECTOR(31 downto 0);
        clk: in STD_LOGIC;
        rd_write_en_WB: in STD_LOGIC;
        rd_addr_WB: in STD_LOGIC_VECTOR(4 downto 0); --address of Rd in which we write
        curr_pc_IF_ID , next_pc_IF_ID: in STD_LOGIC_VECTOR(11 downto 0); -- Current and next(+4) PC from IF/ID 
        PC_selection_EX_IF: in STD_LOGIC; --If 1:Flush
        
        
        --Outputs
        rs1_value_ID_EX, rs2_value_ID_EX, immediate_ID_EX: out STD_LOGIC_VECTOR(31 downto 0);
        op_class_ID_EX: out STD_LOGIC_VECTOR(4 downto 0);
        alu_opcode, cond_opcode: out STD_LOGIC_VECTOR(2 downto 0); 
        a,b,f7, is_lui: out STD_LOGIC;   
        curr_pc_ID_EX, next_pc_ID_EX: out STD_LOGIC_VECTOR(11 downto 0);
        instruction_ID_EX: out STD_LOGIC_VECTOR(31 downto 0); --sync. signal from ID to EX stages. It provides us the address values
        rd_write_en_ID_EX: out STD_LOGIC;
        rd_addr_ID_EX: out STD_LOGIC_VECTOR(4 downto 0); 
        mem_write_enable_ID_EX: out STD_LOGIC;
        select_WB_data_ID_EX: out STD_LOGIC_VECTOR(1 downto 0);
        rs1_addr_ID_EX, rs2_addr_ID_EX: out STD_LOGIC_VECTOR(4 downto 0);
        stall: out STD_LOGIC
        
  );
  
  
  
end instruction_decode;

architecture Behavioral of instruction_decode is

    
    signal sig_stall:STD_LOGIC:='0';
    signal sig_op_class_ID_EX: STD_LOGIC_VECTOR(4 downto 0);
    signal sig_rd_addr_ID_EX: STD_LOGIC_VECTOR(4 downto 0);
    
    
begin

    Register_File: entity work.Register_file port map (rd_addr_WB=>rd_addr_WB, 
        rs1=>instruction(19 downto 15),
        rs2=>instruction(24 downto 20), 
        rd_write_en_WB=>rd_write_en_WB, 
        clk=>clk, 
        rd_value_WB=>rd_value_WB,
        --outputs
        rs1_value=>rs1_value_ID_EX,
        rs2_value=>rs2_value_ID_EX);
    Decode: entity work.decode port map (instruction=>instruction,
        clk=>clk, 
        PC_selection_EX_IF=>PC_selection_EX_IF,
        stall=>sig_stall,
        --outputs
        op_class=>sig_op_class_ID_EX, 
        alu_opcode=>alu_opcode, 
        a=>a, 
        b=>b, 
        cond_opcode=>cond_opcode,
        f7=>f7, 
        is_lui=>is_lui,
        rd_write_en_ID_EX=>rd_write_en_ID_EX,
        MEM_write_en_ID_EX=>mem_write_enable_ID_EX,
        select_WB_data_ID_EX=>select_WB_data_ID_EX, 
        rd_addr_ID_EX=>sig_rd_addr_ID_EX
        );
        
    Sign_Extension: entity work.sign_extension port map (instruction=>instruction, 
        immediate=>immediate_ID_EX, 
        clk=>clk
        );
        
    Hazard_Detection_Unit: entity work.Hazard_Detection_Unit port map ( op_class_ID_EX=> sig_op_class_ID_EX,
        rd_addr_ID_EX=>sig_rd_addr_ID_EX,
        rs1_addr_IF_ID=>instruction(19 downto 15),
        rs2_addr_IF_ID=>instruction(24 downto 20),
        PC_selection_EX_IF=>PC_selection_EX_IF,
        --outputs
        stall=>sig_stall
    
    ); 
    
    
    
   stall<=sig_stall;
   op_class_ID_EX<=sig_op_class_ID_EX;
   rd_addr_ID_EX<=sig_rd_addr_ID_EX;
   
    process (clk) is
    begin
        if rising_edge(clk) then
            curr_pc_ID_EX<=curr_pc_IF_ID;
            next_pc_ID_EX<=next_pc_IF_ID;
            instruction_ID_EX<=instruction;
            rs1_addr_ID_EX<=instruction(19 downto 15);
            rs2_addr_ID_EX<=instruction(24 downto 20);
            
        end if;
            
    end process;


end Behavioral;
