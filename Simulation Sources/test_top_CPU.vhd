----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 07.05.2026 08:14:06
-- Design Name: 
-- Module Name: test_top_CPU - Behavioral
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
use work.all;
use work.cpu_defs_pkg.all;
use std.textio.all;
use ieee.std_logic_textio.all; -- Fondamentale per hwrite (scrittura hex)
-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity test_top_CPU is
--  Port ( );
end test_top_CPU;

architecture Behavioral of test_top_CPU is

    signal clk,rst: STD_LOGIC;
    signal sim_running: boolean :=true; 
   
    constant CLASS_J : std_logic_vector(4 downto 0) := "10000";
    constant CLASS_B : std_logic_vector(4 downto 0) := "01000";
    constant CLASS_L : std_logic_vector(4 downto 0) := "00100";
    constant CLASS_S : std_logic_vector(4 downto 0) := "00010";
    constant CLASS_O : std_logic_vector(4 downto 0) := "00001";
    constant CLASS_NONE : std_logic_vector(4 downto 0) := "00000";
    
    
begin
    
    g1: entity work.top_CPU port map (clk=>clk, rst=>rst);

    clk_process : process is
    begin
        while sim_running loop
            clk <= '0'; wait for 5 ns;
            clk <= '1'; wait for 5 ns;
        end loop;
        wait;
    end process clk_process;
    
    top_CPU: process is
    begin
        
        rst<='1';
        wait for 20 ns;
        rst<='0';
        wait for 2000 ns;
        sim_running<=false;
        
        
        
    end process top_CPU;
    
    --Process used to create a log file that contains accesses to Registers and Data Memory
    process (clk)
        file log_file: text open write_mode is "cpu_vivado_trace.log";
        variable line_out: line;
--        variable pc_temp  : std_logic_vector(11 downto 0);
--        variable state_temp: stato;
--        variable instruction_temp: std_logic_vector(31 downto 0);
--        variable op_class_temp: STD_LOGIC_VECTOR(4 downto 0);
--        variable rd_value_temp: STD_LOGIC_VECTOR(31 downto 0);
--        variable addra_temp: STD_LOGIC_VECTOR(31 downto 0); --Address Data Memeory
--        variable dina_temp:STD_LOGIC_VECTOR(31 downto 0); --Input Data Memory
--        variable immediate_temp:STD_LOGIC_VECTOR(31 downto 0); --sign extended immediate
        --BRANCH
        variable PC_selection_EX_IF : STD_LOGIC; --used for Branch
        variable op_class_EX_MEM: STD_LOGIC_VECTOR(4 downto 0); -- for Branch
        variable curr_pc_EX_MEM: STD_LOGIC_VECTOR(11 downto 0); --for Branch
        variable instruction_EX_MEM: STD_LOGIC_VECTOR(31 downto 0); --for Branch
        
        --LOAD
        variable curr_pc_MEM_WB: STD_LOGIC_VECTOR(11 downto 0);
        variable instruction_MEM_WB: STD_LOGIC_VECTOR(31 downto 0); 
        variable rd_addr_WB: STD_LOGIC_VECTOR(4 downto 0);
        variable rd_value_WB: STD_LOGIC_VECTOR(31 downto 0);
        variable rd_write_en_WB: STD_LOGIC;
        variable op_class_MEM_WB: STD_LOGIC_VECTOR(4 downto 0);
        variable alu_result_MEM_WB: STD_LOGIC_VECTOR(31 downto 0); --for a LOAD/STORE operation, it is the DMEM's address
        variable mem_out_MEM_WB:STD_LOGIC_VECTOR(31 downto 0); --value loaded in REG. FILE
        --STORE
        variable alu_result_EX_MEM: STD_LOGIC_VECTOR(31 downto 0); --for a LOAD/STORE operation, it is the DMEM's address
        variable rs2_value_EX_MEM: STD_LOGIC_VECTOR(31 downto 0); --data saved in DMEM
        variable mem_write_en_EX_MEM:STD_LOGIC;
        
        --OPERATION
        --variable rd_value_WB: STD_LOGIC_VECTOR(31 downto 0);
        
        
    begin
    
        --CLASS B
        PC_selection_EX_IF:=<<signal .test_top_CPU.g1.INSTRUCTION_EXECUTE.PC_selection_EX_IF : STD_LOGIC>>;
        op_class_EX_MEM:=<<signal .test_top_CPU.g1.INSTRUCTION_EXECUTE.op_class_EX_MEM: STD_LOGIC_VECTOR(4 downto 0) >>;
        curr_pc_EX_MEM:=<<signal .test_top_CPU.g1.INSTRUCTION_EXECUTE.curr_PC_EX_MEM: STD_LOGIC_VECTOR(11 downto 0)>>;
        instruction_EX_MEM:=<< signal .test_top_CPU.g1.INSTRUCTION_EXECUTE.instruction_EX_MEM: STD_LOGIC_VECTOR(31 downto 0)>>;
        
        --CLASS L
        curr_pc_MEM_WB:=<<signal .test_top_CPU.g1.MEMORY_ACCESS.curr_PC_MEM_WB: STD_LOGIC_VECTOR(11 downto 0)>>;
        instruction_MEM_WB:=<< signal .test_top_CPU.g1.MEMORY_ACCESS.instruction_MEM_WB: STD_LOGIC_VECTOR(31 downto 0)>>;
        rd_addr_WB:=<<signal .test_top_CPU.g1.WRITE_BACK.rd_addr_WB: STD_LOGIC_VECTOR(4 downto 0) >>;
        rd_value_WB:=<<signal .test_top_CPU.g1.WRITE_BACK.rd_value_WB: STD_LOGIC_VECTOR(31 downto 0) >>;
        rd_write_en_WB:=<<signal .test_top_CPU.g1.WRITE_BACK.rd_write_en_WB: STD_LOGIC>>;
        op_class_MEM_WB:=<<signal .test_top_CPU.g1.MEMORY_ACCESS.op_class_MEM_WB: STD_LOGIC_VECTOR(4 downto 0)>>;
        alu_result_MEM_WB:=<<signal .test_top_CPU.g1.MEMORY_ACCESS.alu_result_MEM_WB: STD_LOGIC_VECTOR(31 downto 0)>>;
        mem_out_MEM_WB:=<<signal .test_top_CPU.g1.MEMORY_ACCESS.mem_out_MEM_WB: STD_LOGIC_VECTOR(31 downto 0)>>;
        --CLASS S
        alu_result_EX_MEM:=<<signal .test_top_CPU.g1.MEMORY_ACCESS.alu_result_EX_MEM: STD_LOGIC_VECTOR(31 downto 0)>>;
        rs2_value_EX_MEM:=<<signal .test_top_CPU.g1.MEMORY_ACCESS.rs2_value_EX_MEM: STD_LOGIC_VECTOR(31 downto 0)>>;
        mem_write_en_EX_MEM:=<<signal .test_top_CPU.g1.MEMORY_ACCESS.mem_write_en_EX_MEM: STD_LOGIC>>;
        
        
        
        if rising_edge(clk) then
            
            
            --CLASS B
            if(PC_selection_EX_IF='1' and op_class_EX_MEM=CLASS_B ) then
                write(line_out, string'("core   0: 0x"));
                hwrite(line_out, curr_pc_EX_MEM); 
                write(line_out, string'(" (0x"));
                hwrite(line_out, instruction_EX_MEM);
                write(line_out, string'(")"));
                writeline(log_file, line_out);
            end if;
            
            
            --CLASS O
            
            if (op_class_MEM_WB=CLASS_O and rd_write_en_WB='1' and instruction_MEM_WB/=x"00000013") then  
                write(line_out, string'("core   0: 0x"));
                hwrite(line_out, curr_pc_MEM_WB); 
                write(line_out, string'(" (0x"));
                hwrite(line_out, instruction_MEM_WB);
                write(line_out, string'(") x"));
                write(line_out, integer'image(to_integer(unsigned(rd_addr_WB)))); --Indirizzo rd
                write(line_out, string'(" 0x"));
                hwrite(line_out, rd_value_WB);
                writeline(log_file, line_out);
            end if;
        
            --CLASS L
        
            if (op_class_MEM_WB=CLASS_L and rd_write_en_WB='1') then  
                write(line_out, string'("core   0: 0x"));
                hwrite(line_out, curr_pc_MEM_WB); 
                write(line_out, string'(" (0x"));
                hwrite(line_out, instruction_MEM_WB);
                write(line_out, string'(") x"));
                write(line_out, integer'image(to_integer(unsigned(rd_addr_WB)))); --Indirizzo rd
                write(line_out, string'(" 0x"));
                hwrite(line_out, mem_out_MEM_WB); --Immediate for a LOAD instruction 
                write(line_out, string'(" mem 0x"));
                hwrite(line_out, alu_result_MEM_WB); --DMEM address
                writeline(log_file, line_out);
            end if;
            
            --CLASS S
            if (op_class_EX_MEM=CLASS_S and mem_write_en_EX_MEM='1') then  
                write(line_out, string'("core   0: 0x"));
                hwrite(line_out, curr_pc_EX_MEM); 
                write(line_out, string'(" (0x"));
                hwrite(line_out, instruction_EX_MEM);
                write(line_out, string'(") mem 0x"));
                hwrite(line_out, alu_result_EX_MEM); --DMEM address
                write(line_out, string'(" 0x"));
                hwrite(line_out, rs2_value_EX_MEM);
                writeline(log_file, line_out);
            end if;
        
              

        end if;
    end process;
    

end Behavioral;
