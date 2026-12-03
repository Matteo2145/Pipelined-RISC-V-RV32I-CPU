----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.04.2026 15:04:37
-- Design Name: 
-- Module Name: instruction_fetch - Behavioral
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

entity instruction_fetch is
    Port (  alu_pre_result_EX_IF: in STD_LOGIC_VECTOR(31 downto 0);
            PC_selection_EX_IF: in STD_LOGIC; 
            clk:in STD_LOGIC;
            stall:in STD_LOGIC;
            
            
            rst : in STD_LOGIC; --pc_load starts in ID and arrives as a control signal
            dina: in STD_LOGIC_VECTOR (31 downto 0);
            wea: in STD_LOGIC; --controlled by FSM, enables writing in Instruction Memory
            next_pc_IF_ID,curr_pc_IF_ID: out STD_LOGIC_VECTOR(11 downto 0); --next pc is current_pc+4
            instruction_IF_ID: out STD_LOGIC_VECTOR(31 downto 0)
            
            
            );
end instruction_fetch;

architecture Behavioral of instruction_fetch is
    
    signal sig_next_pc,pc_out_mem: STD_LOGIC_VECTOR (11 downto 0); --output of the PC_MEM
    signal addra: STD_LOGIC_VECTOR(9 downto 0);-- -- <=pc(11 down to 2)
    signal sig_pc_in: type_PC_12_bits;
    signal sig_instruction_IF_ID: STD_LOGIC_VECTOR(31 downto 0); --synchronous
    
begin

    

    PC_MEM: entity work.PC_Memory port map (pc_in =>sig_pc_in, 
        
        clk=>clk, 
        rst=>rst,
        stall=>stall,
         pc_out=>pc_out_mem
        );
    PC_adder: entity work.pc_adder port map (pc_in_adder=>pc_out_mem, 
        pc_out_adder=>sig_next_pc
        );
    Instruction_MEM: entity work.instruction_memory port map (rst=>rst, 
        addra=>addra, 
        wea=>wea,
        dina=>dina, 
        clk=>clk, 
        stall=>stall,
        
        douta=>sig_instruction_IF_ID
        ); 
    
    
    
    addra<=pc_out_mem(11 downto 2);
    
    sig_pc_in<=sig_next_pc when PC_selection_EX_IF='0' else alu_pre_result_EX_IF(11 downto 0);
    --First case: FLUSH, second Case: Normal Behavior
    instruction_IF_ID<=x"00000013" when (rst = '1' or PC_selection_EX_IF = '1') else sig_instruction_IF_ID;
    
    process(clk)
    begin
        if rising_edge(clk) then
            if (rst = '1' or PC_selection_EX_IF = '1') then
                curr_pc_IF_ID <= (others => '0');
                next_pc_IF_ID <= (others => '0');
            elsif (stall='0') then
                curr_pc_IF_ID <= pc_out_mem;  -- PC
                next_pc_IF_ID <= sig_next_pc; -- PC+4 
            end if;
        end if;
    end process;
    
    
end Behavioral;
