# Pipelined RISC-V RV32I CPU

VHDL implementation of a five-stage pipelined RV32I CPU. The project is developed for Xilinx Vivado and includes a top-level testbench, instruction and data memories, forwarding and hazard-handling logic, and constraints for the Digilent Nexys 4 DDR board.

## Table of Contents

- [Development Tools](#development-tools)
- [Pipeline Architecture](#pipeline-architecture)
- [Supported Hazard Handling](#supported-hazard-handling)
- [Project Structure](#project-structure)
- [Simulation and Verification](#simulation-and-verification)
- [Synthesis and Implementation](#synthesis-and-implementation)

## Development Tools

- **HDL:** VHDL
- **Main development environment:** Xilinx Vivado 2022.2
- **Target board:** Digilent Nexys 4 DDR
- **Reference simulator:** RISC-V Spike

Spike was used to generate hexadecimal instructions from RV32I assembly and to provide a reference for the behavior observed in simulation.

## Pipeline Architecture

The processor implements the following five pipeline stages:

| Stage | Name | Main responsibility |
| --- | --- | --- |
| IF | Instruction Fetch | Fetches the instruction indicated by the program counter |
| ID | Instruction Decode | Decodes instructions and generates control signals |
| EX | Instruction Execute | Executes arithmetic, logic, and branch operations |
| MEM | Memory Access | Performs load and store operations |
| WB | Write Back | Writes the selected result into the register file |

Pipeline registers are named according to the stages they connect. For example, signals in the IF/ID register are identified with the `_IF_ID` suffix:

```vhdl
-- IF/ID
signal sig_curr_pc_IF_ID, sig_next_pc_IF_ID : type_PC_12_bits;
signal sig_instruction_IF_ID : STD_LOGIC_VECTOR(31 downto 0);
```

### Instruction Fetch

The Instruction Fetch stage reads an instruction from instruction memory using the current program counter (PC) value.

For each clock cycle, the next PC value is selected combinationally:

- `PC + 4` for sequential execution
- The current PC for a pipeline stall
- A branch or jump target for control-flow changes

### Instruction Decode

The Instruction Decode stage decodes the fetched instruction and generates the control signals required by the following stages. It also sign-extends immediate values and detects load-use read-after-write (RAW) hazards.

For example:

```riscv
# Read-after-write hazard for register a4
lw  a4, 0(a0)
add a4, a4, a5
```

In this case, the hazard unit stalls the pipeline until the loaded value is available.

### Instruction Execute

The Instruction Execute stage performs ALU operations and comparisons. It also implements data forwarding so that a result from the EX/MEM or MEM/WB stage can be used directly as an operand.

The forwarding unit reduces unnecessary stalls and helps the processor retain more useful cycles when an instruction depends on a recently written register.

### Memory Access

The Memory Access stage handles load and store instructions:

- **Load:** reads a value from data memory
- **Store:** writes a value to data memory

### Data Write Back

The final stage selects the value that will be written to the register file:

```vhdl
with select_WB_data_MEM_WB select
    rd_value_WB <= mem_out_MEM_WB    when "00", -- Load (LW, LH, LB, ...)
                   alu_result_MEM_WB when "01", -- ALU, LUI, AUIPC
                   next_pc_MEM_WB    when "10", -- JAL, JALR (PC + 4)
                   (others => '0')   when others;
```

The selected value is stored in the register addressed by `rd_addr_WB`.

## Supported Hazard Handling

- **Data forwarding:** forwards recent ALU results from the EX/MEM and MEM/WB stages.
- **Load-use detection:** stalls the pipeline when a load result is required before it becomes available.
- **Branch handling:** flushes or updates the pipeline according to the branch decision.
- **Reset:** initializes the fetch stage with a `NOP` instruction.

## Project Structure

```text
Design Sources/       CPU entities and pipeline stages
Simulation Sources/   Top-level VHDL testbench
Constraints/          Nexys 4 DDR Vivado constraints
```

The main entities are:

- `top_CPU.vhd`: top-level CPU integration
- `instruction_fetch.vhd`: instruction-fetch stage
- `instruction_decode.vhd`: instruction-decode stage
- `instruction_execute.vhd`: execute stage
- `memory_access.vhd`: memory-access stage
- `write_back.vhd`: write-back stage
- `Forwarding_Unit.vhd`: data-forwarding logic
- `Hazard_Detection_Unit.vhd`: load-use hazard detection
- `Instruction_Memory.vhd`: instruction-memory initialization

## Simulation and Verification

The project keeps a top-level testbench in `Simulation Sources/test_top_CPU.vhd`.

The testbench:

- generates a clock
- applies reset
- runs the CPU for a fixed simulation interval
- writes register and data-memory access traces to `cpu_vivado_trace.log`

Two programs are included in `Instruction_Memory.vhd`: `test1` and `test3`. `test3` is currently active, while `test1` is retained as a commented alternative.

For verification, the generated trace can be compared with results produced by Spike using the same RV32I assembly program.
![Left: Spice simulation. Right: Testbench test_top_CPU.vhd](/Images/Spice_and_Vivado_Comparison.png)
## Implementation

The included constraint file targets the Nexys 4 DDR board and defines the 100 MHz system clock and the debug LEDs. Vivado synthesis and implementation can be configured for this board using `Constraints/Nexys4ddr.xdc`.

The Design Timing Summary after the Implementation gives us this results:
| Setup | Hold | Pulse Width |
| --- | --- | --- |
| Worst Negative Slack (WNS): | Worst Hold Slack (WHS): | Worst Pulse Width Slack (WPWS):|
| 0,585 ns | 0,058 ns  | 3,750 ns |

The WNS is given by the combinatorial path starting from the output of the Data Memory and ending at the output of the ALU, this happens in case of Data Forwarding between these two stages.