# 8-Bit Single-Cycle CPU

**Status:** Complete (v1.0 — simulated and verified in Xilinx Vivado 2025.2)

## Overview
A structural 8-bit single-cycle CPU built from scratch in Verilog HDL. It fetches 16-bit instructions from an on-chip ROM, decodes them in a combinational control unit, and executes arithmetic, logic, immediate, and memory instructions in one clock cycle each.

## Architecture Datapath
![CPU Datapath Diagram](singlecycple_cpu_datapath.png)

## Hardware Modules
| Module | File | Description |
|---|---|---|
| Program Counter | `src/program_counter.v` | 8-bit register, increments by 1 each cycle, async active-high reset (`jump` port tied low to `1'b0`). |
| Instruction Memory | `src/Instruction_memory.v` | 256 x 16-bit ROM, asynchronous read, preloaded with the test program. |
| Control Unit | `src/control_unit.v` | Combinational decoder: 3-bit opcode → `reg_write`, `alu_control`, `alu_src`, `mem_read`, `mem_write`, `mem_to_reg`. Unknown opcodes disable register and memory writes (`reg_write = 0`, `mem_write = 0`). |
| Register File | `src/register_file.v` | 8 x 8-bit registers, two asynchronous read ports, one synchronous write port. All registers clear on reset (`R0` is a normal writable register). |
| Sign Extender | `src/sign_extender.v` | Sign-extends the 4-bit immediate (`instruction[14:11]`) to 8 bits. |
| ALU | `src/alu_8bit.v` | 8-bit combinational ALU: `ADD`, `SUB`, `AND`, `OR`, plus a `zero` flag output (unused in v1). |
| Data Memory | `src/data_memory.v` | 256 x 8-bit RAM, synchronous write (`posedge clk`), asynchronous read. |
| Top Level | `src/cpu_single_cycle.v` | Connects all blocks, including the `ALUSrc` and `MemtoReg` muxes. |

## Instruction Set Architecture (ISA)
16-bit instruction format:

| Bits | 15 | 14:11 | 10:8 | 7:5 | 4:2 | 1:0 |
|---|---|---|---|---|---|---|
| Field | op[2] | imm | rd | rs2 | rs1 | op[1:0] |

The control unit decodes the 3-bit opcode `{instr[15], instr[1:0]}`.

| Opcode | Instruction | Operation |
|---|---|---|
| `000` | `ADD` | `rd = rs1 + rs2` |
| `001` | `SUB` | `rd = rs1 - rs2` |
| `010` | `AND` | `rd = rs1 & rs2` |
| `011` | `OR` | `rd = rs1 \| rs2` |
| `100` | `LOAD` | `rd = MEM[rs1 + imm]` |
| `101` | `STORE` | `MEM[rs1 + imm] = rs2` |
| `110` | `ADDI` | `rd = rs1 + imm` |

The immediate is a 4-bit signed two's complement value (`-8` to `+7`). Opcode `111` is unused and safely holds `reg_write = 0` and `mem_write = 0`.

## Test Program
The ROM is preloaded with the following standalone sequence (`src/Instruction_memory.v`), requiring no backdoor register initialization:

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

For `STORE` and `LOAD`, `alu_out` shows the computed RAM address (`0x02`), while the data value (`0x05`) travels separately over `read_data2_sig` (write) and `read_data` / `regfile_write` (read).

## Simulation & Verification
- `sim/cpu_self_check_tb.v`: self-checking testbench that runs the ROM program, verifies `R1`–`R7` and `RAM[2]`, and prints `PASS`/`FAIL` ending with `ALL TESTS PASSED`.
- `sim/cpu_rom_fetch_tb.v`: waveform testbench running the full ROM program.
- `sim/alu_test_tb.v`, `sim/register_file_tb.v`: unit-level testbenches.

### How to Run (Xilinx Vivado 2025.2)
1. Add all files in `src/` under **Design Sources** and your chosen testbench from `sim/` under **Simulation Sources**.
2. Set `cpu_rom_fetch_tb` (waveform inspection) or `cpu_self_check_tb` (automated checks) as the simulation top module.
3. Click **Run Behavioral Simulation** (`110 ns` covers reset, all 8 instructions, and one trailing idle cycle in `cpu_rom_fetch_tb`).

![Full-ISA CPU Waveform — ALU Output](cpu_waveform.png)
*Waveform 1: `instruction[15:0]` and expanded `alu_out[7:0]` (`05 -> 03 -> 02 -> 02 -> 08 -> 0D -> 0A -> 01 -> 00`) across all 8 ROM instructions.*

![Full-ISA CPU Waveform — Instruction Bit Breakdown](cpu_waveform_.png)
*Waveform 2: bit-level view of `instruction[15:0]` alongside `alu_out[7:0]`, showing the split opcode `{[15], [1:0]}` and 4-bit immediate `[14:11]`.*

## Completed Scope & Design Notes
- [x] PC-driven instruction fetch from ROM
- [x] Register-register ALU operations (`ADD`, `SUB`, `AND`, `OR`)
- [x] Sign-extended immediate arithmetic (`ADDI` with positive and negative values)
- [x] Byte-addressed RAM with `STORE` and `LOAD`
- [x] Full-ISA Vivado waveform verification with zero backdoor preloading

**Known v1 limitations (intentionally out of scope for this baseline):**
- **No jump/branch instruction:** `program_counter`'s `jump` input is tied low and the ALU `zero` flag is unused.
- **`R0` is writable:** Unused ROM locations hold `0x0000` (`ADD R0, R0, R0`), which behaves as a NOP only while `R0` remains `0x00` (writing a non-zero value to `R0` causes subsequent `0x0000` slots to double `R0` each cycle).

Control flow, hardwired zero register, and pipelining are deferred to a separate follow-up CPU project so this single-cycle design stays intact as a clean baseline.
