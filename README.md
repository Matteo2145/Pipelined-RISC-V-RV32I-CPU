# Pipelined-RISC-V-RV32I-CPU
This repository contains the VHDL code used to create a Pipelined RV32I CPU.


## Softwares
I used Xilinx Vivado 2022.2 as the main software during the developement of this project. In addition, Spike was employed to verify the behavior of the CPU created in Vivado (more in Verification section). 

## Pipeline Stages
Each instruction goes into 5 stages: Instruction Fetch (IF), Instruction Decode (ID), Instruction Execute (EX), Memory Access (MEM) and Data Write Back (WB). Between stages, signals are synnchronous, allowing them allowing them to arrive at the start of the cycle on time. In order to help the reader (as well as myself while I was working on this project), signals travelling from the current stage to the next one have a suffix like:
```vhdl
--IF/ID 
    signal sig_curr_pc_IF_ID, sig_next_pc_IF_ID: type_PC_12_bits;
    signal sig_instruction_IF_ID: STD_LOGIC_VECTOR(31 downto 0);
```

### Instruction Fetch
As the name suggests, in this stage the Instruction is fetched from the Instruction Memory based on the current Program Counter's value. 
Every clock cycle, a combinatorial network assigns the value of the PC for the next clock cycle. Usually the value is simply PC+4, but the PC could remain the same as the previous cycle (STALL) or completely change (BRANCH and JUMP operations).

### Instruction Decode
This stage is responsible for decoding the instruction and assign the control signals that are fundamental for the next stages, such as Write Enable signals, Selection Signals used in the ALU and following stages. 
The Immediate values are Sign Extended and RAW Hazard are detected, for example:
```riscv
# Read after Write Hazard for Register number 14
    lw      a4, 0(a0)
    add     a4, a4, a5
    
```
in this case the previous stages are stalled, allowing the value to be retrieved from the Data Memory.
### Instruction Execute
In this stage ALU operation and Comparison take place, as well as Data Forwarding, which allows the CPU to waste less cycles by forwarding, when possible, a value from EX/MEM, MEM/WB direclty as operand for an ALU/Comparison operation.

### Memory Access
In this Stage the instruction simply Writes (Store operation) or Reads (Load Operation) a value in the Data Memory.

### Data Write Back
In the final stage one value is selected between: Data Memory output, ALU output or PC+4
```vhdl

with select_WB_data_MEM_WB select
rd_value_WB <= mem_out_MEM_WB    when "00", -- Load (LW, LH, LB...)
                alu_result_MEM_WB when "01", -- Operazioni ALU / LUI / AUIPC
                next_pc_MEM_WB    when "10", -- JAL / JALR (PC + 4)
                (others => '0')   when others;
```
this value will be saved in the Register File at adress rd_addr_WB.

## Results and Verification
The result and behavior of each entity has been checked using ad hoc testbench, however, I decided to have in the repo only the testbench used to verify the CPU in its entirety. Two tests are present in Instruction_Memory.vhd, test1 and test3. 
In order to check how the CPU behaves, I used the Risc-V Spike simulator for two reasons:
-it generates instructions in Hexadecimal starting from code in RV32I assembly 
-it simulates a RV32I CPU
Thanks to the simulation, it's easier to compare the result obtained in Vivado. 

### Spike Simulation

### Testbench

## Synthesis and Implementation
