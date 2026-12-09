# Pipelined-RISC-V-RV32I-CPU
This repository contains the VHDL code used to create a Pipelined RV32I CPU.


## Softwares
I used Vivado 2022.2 as the main software during the developement of this project. In addition, Spike was employed to verify the behavior of the CPU created in Vivado (more in Verification section). 

## Pipeline Stages
Each instruction goes into 5 stages: Instruction Fetch (IF), Instruction Decode (ID), Instruction Execute (EX), Memory Access (MEM) and Data Write Back (WB). Between stages, signals are synnchronous, allowing them allowing them to arrive at the start of the cycle on time. In order to help the reader (as well as myself while I was working on this project), signals travelling from the current stage to the next one have a suffix like:
'''VHDL
    --IF/ID 
        signal sig_curr_pc_IF_ID, sig_next_pc_IF_ID: type_PC_12_bits;
        signal sig_instruction_IF_ID: STD_LOGIC_VECTOR(31 downto 0);

'''


## Results and Verification