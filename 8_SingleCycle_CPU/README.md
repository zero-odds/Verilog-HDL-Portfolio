# 8-Bit Single-Cycle CPU

## Overview
A structural 8-bit single-cycle CPU designed from scratch in Verilog HDL. It fetches 16-bit instructions from an on-chip ROM, decodes them in a combinational control unit, and executes arithmetic, logic, immediate, and memory instructions in one clock cycle each. Simulated and verified in Xilinx Vivado (2025.2).

## Architecture Datapath
![CPU Datapath Diagram](cpu_datapath.svg)

## Hardware Modules
| Module | File | Description |
|---|---|---|
| Program Counter | `src/program_counter.v` | 8-bit register, increments by 1 each cycle, async active-high reset. A `jump` input exists but is tied low (jump not yet implemented). |
| Instruction Memory | `src/Instruction_memory.v` | 256 x 16-bit ROM, asynchronous read, preloaded with the test program. |
| Control Unit | `src/control_unit.v` | Combinational decoder: 3-bit opcode -> `reg_write`, `alu_control`, `alu_src`, `mem_read`, `mem_write`, `mem_to_reg`. Unknown opcodes disable register and memory writes (`reg_write = 0`, `mem_write = 0`). |
| Register File | `src/register_file.v` | 8 x 8-bit registers, two asynchronous read ports, one synchronous write port. All registers are cleared on reset (`R0` is a normal register, not hardwired to zero). |
| Sign Extender | `src/sign_extender.v` | Extends the 4-bit signed immediate to 8 bits. |
| ALU | `src/alu_8bit.v` | 8-bit combinational ALU: `ADD`, `SUB`, `AND`, `OR`, with a zero flag (not yet used). |
| Data Memory | `src/data_memory.v` | 256 x 8-bit RAM, synchronous write, asynchronous read. |
| Top level | `src/cpu_single_cycle.v` | Connects all blocks, including the `ALUSrc` and `MemtoReg` muxes. |

## Instruction Set Architecture (ISA)
16-bit instructions:

| Bits | 15 | 14:11 | 10:8 | 7:5 | 4:2 | 1:0 |
|---|---|---|---|---|---|---|
| Field | op[2] | imm | rd | rs2 | rs1 | op[1:0] |

The control unit uses a 3-bit opcode `{instr[15], instr[1:0]}`.

| Opcode | Instruction | Operation |
|---|---|---|
| `000` | `ADD` | `rd = rs1 + rs2` |
| `001` | `SUB` | `rd = rs1 - rs2` |
| `010` | `AND` | `rd = rs1 & rs2` |
| `011` | `OR` | `rd = rs1 \| rs2` |
| `100` | `LOAD` | `rd = MEM[rs1 + imm]` |
| `101` | `STORE` | `MEM[rs1 + imm] = rs2` |
| `110` | `ADDI` | `rd = rs1 + imm` |

The immediate is a 4-bit signed value (`-8` to `+7`). Opcode `111` is unused and safely leaves `reg_write = 0` and `mem_write = 0`.

## Test Program
The ROM is preloaded with this program (`src/Instruction_memory.v`):

| Addr | Hex | Instruction | `alu_out` | Architectural Result |
|---|---|---|---|---|
| 0 | `A902` | `ADDI R1, R0, +5` | `0x05` | `R1 = 0x05` |
| 1 | `F206` | `ADDI R2, R1, -2` | `0x03` | `R2 = 0x03` |
| 2 | `9021` | `STORE R1, [R0 + 2]` | `0x02` | `RAM[2] = 0x05` |
| 3 | `9300` | `LOAD R3, [R0 + 2]` | `0x02` | `R3 = 0x05` |
| 4 | `044C` | `ADD R4, R3, R2` | `0x08` | `R4 = 0x08` |
| 5 | `0533` | `OR R5, R4, R1` | `0x0D` | `R5 = 0x0D` |
| 6 | `0655` | `SUB R6, R5, R2` | `0x0A` | `R6 = 0x0A` |
| 7 | `0756` | `AND R7, R5, R2` | `0x01` | `R7 = 0x01` |

For `STORE` and `LOAD`, `alu_out` displays the calculated RAM address (`0x02`), while the stored/loaded data (`0x05`) moves separately via `read_data2_sig` (write) and `read_data` / `regfile_write` (read).

Unused ROM locations hold `0x0000` (`ADD R0, R0, R0`), which acts as a NOP as long as `R0` remains `0x00` (since `R0` is not yet hardwired to zero; if a program writes a non-zero value to `R0`, subsequent `0x0000` instructions will repeatedly double `R0`).

## Simulation & Verification
- `sim/cpu_self_check_tb.v`: self-checking testbench. Runs the ROM program, then checks `R1`–`R7` and `RAM[2]` and prints `PASS`/`FAIL` for each, ending with `ALL TESTS PASSED`.
- `sim/cpu_rom_fetch_tb.v`: waveform testbench that runs the ROM program for viewing in Vivado.
- `sim/alu_test_tb.v`, `sim/register_file_tb.v`: unit-level testbenches.

### How to Run (Xilinx Vivado 2025.2)
1. Add all files in `src/` under **Design Sources** and your chosen testbench from `sim/` under **Simulation Sources**.
2. Set `cpu_rom_fetch_tb` (waveform view) or `cpu_self_check_tb` (automated checks) as the simulation top module.
3. Click **Run Behavioral Simulation** (`110 ns` covers reset, all 8 instructions, and one trailing idle cycle in `cpu_rom_fetch_tb`).

![CPU Waveform](cpu_waveform.png)

![CPU-Waveform](cpu_waveform_.png)

*Waveform: `instruction` and `alu_out` (`05 -> 03 -> 02 -> 02 -> 08 -> 0D -> 0A -> 01 -> 00`) while the ROM program runs.*

## Next Steps (Roadmap)
- [x] Instruction memory (ROM) with PC-driven fetch
- [x] Data memory with `LOAD` and `STORE`
- [x] `ADDI` immediate instruction
- [ ] `JUMP` / branch using the ALU zero flag
- [ ] Hardwire `R0` to zero
- [ ] Refactor into a 5-stage pipelined architecture with hazard handling
