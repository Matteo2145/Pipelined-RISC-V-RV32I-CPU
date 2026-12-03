


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

--Decode the instruction given by the Instruction_Memory
entity decode is
  Port (instruction: in STD_LOGIC_VECTOR(31 downto 0);
        clk: in STD_LOGIC;
        PC_selection_EX_IF:in STD_LOGIC;
        stall: in STD_LOGIC;
        --outputs
        op_class, rd_addr_ID_EX: out STD_LOGIC_VECTOR(4 downto 0);
        alu_opcode, cond_opcode: out STD_LOGIC_VECTOR(2 downto 0);
        a,b: out STD_LOGIC;
        f7: out STD_LOGIC;
        is_lui: out STD_LOGIC;
        rd_write_en_ID_EX, MEM_write_en_ID_EX: out STD_LOGIC;
        select_wb_data_ID_EX: out STD_LOGIC_VECTOR(1 downto 0) -- this signal selects which  value (ALU, PC+4, MEM) is sent to the RegFile in the WB stage
                            --if 00 select MEM, if 01 select ALU, if 10 select PC+4        
    );
end decode;

architecture Behavioral of decode is
   signal sign_op_class: STD_LOGIC_VECTOR (4 downto 0);
   signal sign_alu_op, sign_cond_op: STD_LOGIC_VECTOR (2 downto 0);
   signal sign_a, sign_b, sign_f7: STD_LOGIC;
   signal sig_is_lui: STD_LOGIC;
   signal sig_rd_write_en_ID_EX: STD_LOGIC;
   signal sig_MEM_write_en_ID_EX: STD_LOGIC;
   signal sig_select_wb_data: STD_LOGIC_VECTOR(1 downto 0);
   signal sig_rd_addr_ID_EX: STD_LOGIC_VECTOR(4 downto 0);
   signal prev_flush: STD_LOGIC:='0'; --delays of pc_selection_EX_IF by 1 clk cycle
 --One-Hot encoding for operation class
   constant CLASS_J : std_logic_vector(4 downto 0) := "10000";
   constant CLASS_B : std_logic_vector(4 downto 0) := "01000";
   constant CLASS_L : std_logic_vector(4 downto 0) := "00100";
   constant CLASS_S : std_logic_vector(4 downto 0) := "00010";
   constant CLASS_O : std_logic_vector(4 downto 0) := "00001";
   constant CLASS_NONE : std_logic_vector(4 downto 0) := "00000";
   
    
    

begin
    --f7 is used only for Reg-Reg Op or SRAI
    sign_f7 <= instruction(30) when (instruction(4 downto 2)="100" and (instruction(5) = '1' or instruction(14 downto 12) = "101")) else '0';
   
    sign_cond_op<=instruction(14 downto 12); --only for Branch Operations
    
    --is function 3 only for OP-IMM and REG-REG OPs, otherwise is ADD("000")
    sign_alu_op<=instruction (14 downto 12) when (instruction(4 downto 2)="100") else "000";
    
    sig_is_lui<='1' when (instruction(6 downto 2)="01101") else '0'; --'1' when we have a LUI Instruction
    
    
    sig_rd_addr_ID_EX<=instruction(11 downto 7);
    
    --selection of op_class (O,S,L,B,J) based on the opcode using one-hot encoding
   process(instruction) --combinatory process
   begin
   --initialization
   
    
    sign_op_class<=CLASS_NONE; --default value
     
    
    sign_a<='-'; sign_b<='-';
    sig_rd_write_en_ID_EX<='-';
    sig_select_wb_data<=(others=>'-');
    sig_MEM_write_en_ID_EX<=('-');
    
    
        case instruction(6 downto 2) is -- Direclty use the 5 bits of the opcode
            -- BRANCHES (Opcode: 11000xx -> 11000)
            when "11000" =>
                sign_op_class <= CLASS_B;
                sign_a <= '0';
                sign_b <= '0';
                sig_rd_write_en_ID_EX<='0';
                sig_select_wb_data<=(others=>'-');
                sig_MEM_write_en_ID_EX<='0';
            -- LOAD (Opcode: 00000xx -> 00000)
            when "00000" =>
                sign_op_class <= CLASS_L;
                sign_a <= '1';
                sign_b <= '0';
                sig_rd_write_en_ID_EX<='1'; --we have to write rd in the REG_FILE
                sig_select_wb_data<="00"; --select the value given by the MEM
                sig_MEM_write_en_ID_EX<='0'; --won't modify the MEM

            -- STORE (Opcode: 01000xx -> 01000)
            when "01000" =>
                sign_op_class <= CLASS_S;
                sign_a <= '1';
                sign_b <= '0';
                sig_rd_write_en_ID_EX<='0'; --won't modify the REG_FILE
                sig_select_wb_data<="--"; --don't care about the value in WB
                sig_MEM_write_en_ID_EX<='1'; --modify the MEM

            -- JAL / JALR (Opcode: 11011 o 11001)
            when "11011" | "11001" =>
                sign_op_class <= CLASS_J;
                sign_a <= '0'when instruction(3)='1' else '1'; --JAL: pc+imm, JALR: rs1_value+imm
                sign_b <= '0';
                sig_rd_write_en_ID_EX<='1'; --save PC+4 in REG_FILE
                sig_select_wb_data<="10"; --save PC+4 in rd
                sig_MEM_write_en_ID_EX<='0'; --doesn't modify the MEM

            -- OP-IMM (Opcode: 00100)
            when "00100" =>
                sign_op_class <= CLASS_O;
                sign_a <= '1'; -- rs1, opcode(4) is 0
                sign_b <= '0'; -- imm, opcode(5) is 0, but we force the op-imm logic
                sig_rd_write_en_ID_EX<='1'; --save result in rd
                sig_select_wb_data<="01"; --select alu result
                sig_MEM_write_en_ID_EX<='0'; --doesn't modify the MEM
                
            when "00101" => --AUIPC 
                sign_op_class <=CLASS_O; 
                sign_a<='0'; --select curr_pc
                sign_b<='0'; --select immediate
                sig_rd_write_en_ID_EX<='1'; --save result in rd
                sig_select_wb_data<="01"; --select alu result
                sig_MEM_write_en_ID_EX<='0'; --doesn't modify the MEM
            when "01101" => --LUI
                sign_op_class <=CLASS_O; -- the class should be U according to the documentation
                sign_a<='-'; 
                sign_b<='0'; --select immediate 
                sig_rd_write_en_ID_EX<='1'; --save result in rd
                sig_select_wb_data<="01"; --select alu result
                sig_MEM_write_en_ID_EX<='0'; --doesn't modify the MEM
            -- OP Registro-Registro (Opcode: 01100)
            when "01100" =>
                sign_op_class <= CLASS_O;
                sign_a <= '1'; 
                sign_b <= '1'; 
                sig_rd_write_en_ID_EX<='1'; --save result in rd
                sig_select_wb_data<="01"; --select alu result
                sig_MEM_write_en_ID_EX<='0'; --doesn't modify the MEM

            when others =>
                sign_op_class <= CLASS_NONE;
                sig_rd_write_en_ID_EX<='0';
        end case;
    
    
   end process;
    
    
    process (clk) 
    begin
        if rising_edge(clk) then
        
            prev_flush<=PC_selection_EX_IF;
            
                if(PC_selection_EX_IF='1' or prev_flush='1' or stall='1') then
                    op_class<=CLASS_NONE;
                    rd_write_en_ID_EX<='0'; --it will arrive in the RegFIle in the WB stage
                    MEM_write_en_ID_EX<='0';
                else 
                    op_class<=sign_op_class;
                    rd_write_en_ID_EX<=sig_rd_write_en_ID_EX;
                     MEM_write_en_ID_EX<=sig_MEM_write_en_ID_EX;
                end if;
                
                alu_opcode<=sign_alu_op;
                cond_opcode<=sign_cond_op;
                a<=sign_a;
                b<=sign_b;
                f7<=sign_f7; --use this bit in order to distinguish between different operations
                is_lui<=sig_is_lui;
                
                select_wb_data_ID_EX<=sig_select_wb_data; 
               
                rd_addr_ID_EX<=sig_rd_addr_ID_EX;
                end if;
    end process;
    

end Behavioral;
