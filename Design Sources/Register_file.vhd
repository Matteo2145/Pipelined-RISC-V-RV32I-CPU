----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.04.2026 12:28:21
-- Design Name: 
-- Module Name: Register_file - Behavioral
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

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Register_file is
 Port (rd_addr_WB,rs1,rs2: in STD_LOGIC_VECTOR (4 downto 0);
        rd_write_en_WB, clk: in STD_LOGIC;
        rd_value_WB: in STD_LOGIC_VECTOR(31 downto 0):=(others=>'0');
        rs1_value, rs2_value: out STD_LOGIC_VECTOR (31 downto 0):=(others=>'0')
         );
end Register_file;


architecture Behavioral of Register_file is
    --signal a: STD_LOGIC_VECTOR(4 downto 0);
    type reg_type is array (0 to 31)of std_logic_vector (31 downto 0);
    signal REG : reg_type :=(
    --14=>x"0000000a",
    others => (others=>'0'));
    
    
begin
    
    
        
           
    
    process(clk) begin
        if rising_edge(clk) then
            -- 1. Independent Synchronous Write (ignoring x0)
            if (rd_write_en_WB = '1' and rd_addr_WB /= "00000") then
                REG(to_integer(unsigned(rd_addr_WB))) <= rd_value_WB;
            end if;

            -- 2. Synchronous reading of rs1 (always active, even when we = '1'), with bypass (Write_first)
            if (rs1 = "00000") then
                rs1_value <= (others => '0');
            elsif (rd_write_en_WB = '1' and rd_addr_WB=rs1 and rd_addr_WB /= "00000") then
                rs1_value<=rd_value_WB;
            else
                rs1_value <= REG(to_integer(unsigned(rs1)));
            end if;

            -- 3. Synchronous reading of rs2, with bypass (Write_first)
            if (rs2 = "00000") then
                rs2_value <= (others => '0');
            elsif (rd_write_en_WB = '1' and rd_addr_WB /= "00000" and rd_addr_WB = rs2) then
                rs2_value<=rd_value_WB;
            else
                rs2_value <= REG(to_integer(unsigned(rs2)));
            end if;
            
            
        end if;
    end process;

end Behavioral;
