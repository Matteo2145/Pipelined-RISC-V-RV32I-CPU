----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05.05.2026 09:50:05
-- Design Name: 
-- Module Name: ALU - Behavioral
-- Project Name: toni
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

entity ALU is
 Port ( 
    curr_pc: in STD_LOGIC_VECTOR(31 downto 0);
    rs1_value, rs2_value, immediate: IN STD_LOGIC_VECTOR(31 downto 0);
    a,b,f7, is_lui, clk:in STD_LOGIC; --f7 is the 5th bit of function7, used to distinguish between SUB and SLT
    alu_opcode: in STD_LOGIC_VECTOR(2 downto 0);
    
    
    --outputs
    alu_result, alu_pre_result: out STD_LOGIC_VECTOR(31 downto 0)
  );
end ALU;

architecture Behavioral of ALU is

    signal sig_1, sig_2, sig_alu_pre_result: STD_LOGIC_VECTOR(31 downto 0);
    -- Internal 4-bit ALU operation selector (Combines funct3 + modification flag)
    signal alu_ctrl : STD_LOGIC_VECTOR(3 downto 0);
    signal shamt : integer range 0 to 31; --save the shift amount (maximum a shift of 31 (5 bits))
    signal a_is_lui: std_logic_vector(1 downto 0);
    
    -- Signals used to unify Adder/Sub and Comparator (SLT/SLTU)
    signal do_sub   : STD_LOGIC;
    signal op1_ext, op2_ext, add_sub_res : signed(32 downto 0);
    signal slt_bit, sltu_bit : STD_LOGIC;
    
    -- Signals to unify SRL and SRA in a single Barrel Shifter
    signal sra_in   : signed(32 downto 0);
    signal sra_out  : signed(32 downto 0);
    
begin
    
    a_is_lui<=is_lui&a;
    with a_is_lui select
        sig_1<= curr_pc when "00",
                rs1_value when "01",
                (others=>'0') when others; --LUI is "10"
                
    
    sig_2<=immediate when (b='0') else rs2_value;
    shamt <= to_integer(unsigned(sig_2(4 downto 0))); --taking the 5 LSB of immediate (provided by sign extension)
    
    -- ALU_CONTROL selection
    alu_ctrl <= "1000" when (alu_opcode = "000" and f7 = '1' and b = '1') else --SUB
                "1101" when (alu_opcode = "101" and f7 = '1') else --SRA
                '0' & alu_opcode;
    
     -- 3. Unified Arithmetic Unit (ADD, SUB, SLT, SLTU in a single Carry Chain)
    -- subtraction operation if: SUB ("1000"), SLT ("0010") o SLTU ("0011")
    do_sub <= '1' when (alu_ctrl = "1000" or alu_ctrl = "0010" or alu_ctrl = "0011") else '0';
    
     -- 33 bit extension: with sign for SLT ("0010"), without sign for SLTU ("0011")
    op1_ext <= signed(sig_1(31) & sig_1) when (alu_ctrl = "0010") else signed('0' & sig_1);
    op2_ext <= signed(sig_2(31) & sig_2) when (alu_ctrl = "0010") else signed('0' & sig_2);
    add_sub_res <= (op1_ext - op2_ext) when (do_sub = '1') else (op1_ext + op2_ext);
    
    -- bit 32 of the difference gives us direclty the result of SLT and SLTU
    slt_bit  <= add_sub_res(32);
    sltu_bit <= add_sub_res(32);
    
     -- Unififed Right Barrel Shifter (SRL and SRA have the same network)
    sra_in  <= signed((sig_1(31) and f7) & sig_1);
    sra_out <= shift_right(sra_in, shamt);
    
    with alu_ctrl select
        sig_alu_pre_result <= std_logic_vector(add_sub_res(31 downto 0)) when "0000" | "1000", -- ADD / SUB
                              (31 downto 1 => '0') & slt_bit              when "0010",          -- SLT
                              (31 downto 1 => '0') & sltu_bit             when "0011",          -- SLTU
                              sig_1 xor sig_2                             when "0100",          -- XOR
                              sig_1 or  sig_2                             when "0110",          -- OR
                              sig_1 and sig_2                             when "0111",          -- AND
                              std_logic_vector(shift_left(unsigned(sig_1), shamt)) when "0001", -- SLL
                              std_logic_vector(sra_out(31 downto 0))      when "0101" | "1101", -- SRL / SRA
                              (others => '0')                             when others;
    
    
    
    process (clk)
    begin
        if rising_edge(clk) then
            alu_result<=sig_alu_pre_result;
            alu_pre_result<=sig_alu_pre_result;
        end if;
    end process;
    
    
end Behavioral;
