<div align="center">

# Micro8
### An 8-bit Multicycle Processor in Verilog

**A processor-microarchitecture project focused on RTL design, datapath construction, control sequencing, and verification.**

![HDL](https://img.shields.io/badge/HDL-Verilog-blue)
![Status](https://img.shields.io/badge/Status-In%20Development-orange)
![Architecture](https://img.shields.io/badge/Architecture-Multicycle-informational)

</div>

---

## Table of Contents

- [Project Overview](#project-overview)
- [Architecture Specification](#architecture-specification)
- [Implementation Status](#implementation-status)
- [Datapath](#datapath)
- [ALU Operations](#alu-operations)
- [Controller Design](#controller-design)
- [RTL Module Reference](#rtl-module-reference)
- [Repository Structure](#repository-structure)
- [Verification](#verification)
- [Design Decisions and Current Limitations](#design-decisions-and-current-limitations)
- [Roadmap](#roadmap)
- [Tools and Technologies](#tools-and-technologies)

## Project Overview

Micro8 is an educational 8-bit processor being developed incrementally in Verilog. The project explores how a processor is organised internally: how operands move through a datapath, how an ALU performs operations, how registers are read and written, and how a multicycle controller sequences instruction execution.

The intended processor uses a multicycle architecture. An instruction will progress through multiple control states, allowing hardware resources to be reused across execution steps.

> **Current development status:** Micro8 is not yet a complete or integrated CPU. The ALU, register file, program counter, an initial ALU/register-file datapath, and controller next-state logic are present as separate RTL modules. Full controller outputs, processor integration, instruction decoding, and memory interfaces remain unfinished.

## Architecture Specification

The following table records the current architectural specification. A specification is not, by itself, evidence that the corresponding feature has been implemented.

| Parameter | Specification |
|---|---|
| Data width | 8 bits |
| Instruction width | 16 bits |
| Address width | 12 bits |
| General-purpose registers | 8 × 8-bit |
| Register-file ports | 2 read ports, 1 write port |
| Execution model | Multicycle |
| Memory organisation | Harvard |
| HDL | Verilog |

### Intended high-level organisation

```mermaid
flowchart LR
    IM[Instruction Memory] -. planned .-> IF[Instruction Fetch / Decode]
    IF -. opcode .-> CU[Control Unit]
    CU -. control signals .-> DP[Datapath]
    DP --> RF[Register File]
    RF --> ALU[ALU]
    ALU --> DP
    DP -. effective address / store data .-> DM[Data Memory]
    DM -. load data .-> DP
    PC[Program Counter] -. planned integration .-> IF
```

*Dashed connections and memory blocks represent planned integration, not completed RTL connections.*

## Implementation Status

| Component | What is present | Status |
|---|---|---|
| ALU | 8-bit arithmetic, logical, comparison, and shift operations with flags | RTL present |
| Register file | Parameterized register bank; two combinational read ports and one synchronous write port | RTL present |
| Program counter | 12-bit register with synchronous reset and enable | RTL present; standalone |
| Datapath | Register file connected to ALU, with selectable external/ALU write-back data | Partial RTL present |
| Controller | 15-state next-state logic and opcode-based state dispatch | Partial RTL present; outputs not implemented |
| Instruction path | Instruction register, complete instruction format, and decode path | Not implemented |
| Memory system | Separate instruction/data memory interfaces | Not implemented |
| Integrated processor | Controller, datapath, PC, and memories executing instructions together | Not implemented |

## Datapath

The current `micro8_datapath` module connects the register file and ALU.

- The register file provides two 8-bit operands to the ALU.
- The ALU performs the operation selected by `alu_control`.
- The write-back multiplexer selects either the ALU result or `external_wb_data`.
- The selected value is written to the register file when `wr_en` is asserted.

### Current datapath RTL

```mermaid
flowchart TD
    RA[Register File: Read Port A] --> ALU[8-bit ALU]
    RB[Register File: Read Port B] --> ALU
    AC[alu_control] --> ALU
    ALU --> Y[ALU Result]
    Y --> MUX[Write-back MUX]
    EXT[external_wb_data] --> MUX
    MUX -->|wb_data| RF[Register File: Write Port]
    WE[wr_en] --> RF
    WA[wr_addr] --> RF
```

The external write-back input is a datapath input; it is not yet connected to an implemented data-memory subsystem.

## ALU Operations

The ALU accepts a 4-bit `alu_control` input. The operation mapping below reflects the current `alu.v` implementation.

| alu_control | Operation | Behaviour |
|---|---|---|
| `0000` | ADD | `reg_a + reg_b` |
| `0001` | SUB | `reg_a - reg_b` |
| `0010` | AND | Bitwise AND |
| `0011` | OR | Bitwise OR |
| `0100` | XOR | Bitwise XOR |
| `0101` | NOT | Bitwise complement of `reg_a` |
| `0110` | Signed GT | Signed `reg_a > reg_b` |
| `0111` | EQ | Equality comparison |
| `1000` | Signed LT | Signed `reg_a < reg_b` |
| `1001` | Shift left | Logical left shift of `reg_a` by 1 |
| `1010` | Arithmetic shift right | Signed right shift of `reg_a` by 1 |
| `1011` | Logical shift right | Logical right shift of `reg_a` by 1 |
| `1100` | Unsigned LT | Unsigned `reg_a < reg_b` |
| `1101` | Unsigned GT | Unsigned `reg_a > reg_b` |

### ALU status flags

| Flag | Meaning in the current RTL |
|---|---|
| Z | Asserted when the 8-bit ALU result is zero |
| N | Copies the most-significant bit of the result |
| C | Carry-out for addition; no-borrow indication for subtraction |
| V | Signed overflow indication for addition and subtraction |

For operations other than ADD and SUB, the current RTL defaults C and V to zero. Z and N are derived from the final ALU result.

## Controller Design

The controller currently defines 15 one-hot states and next-state transitions. It accepts a 4-bit opcode and an `alu_zero` input.

### Opcode values currently declared

These are the opcode constants in `micro8_controller.v`. They are not yet a complete 16-bit instruction encoding or a fully implemented instruction decoder.

| Opcode | Instruction name |
|---|---|
| `0000` | NOP |
| `0001` | ADD |
| `0010` | SUB |
| `0011` | AND |
| `0100` | OR |
| `0101` | LD |
| `0110` | ST |
| `0111` | BEQ |
| `1000` | JMP |
| `1001` | HALT |

### Current next-state outline

```mermaid
stateDiagram-v2
    [*] --> FETCH
    FETCH --> DECODE
    DECODE --> FETCH: NOP
    DECODE --> EXEC_R: ADD / SUB / AND / OR
    EXEC_R --> WRITEBACK
    WRITEBACK --> FETCH
    DECODE --> MEM_ADDR: LD / ST
    MEM_ADDR --> MEM_READ: LD
    MEM_READ --> MEM_CAPTURE
    MEM_CAPTURE --> LOAD_WB
    LOAD_WB --> FETCH
    MEM_ADDR --> STORE_CAPTURE: ST
    STORE_CAPTURE --> MEM_WRITE
    MEM_WRITE --> FETCH
    DECODE --> BEQ_COMPARE: BEQ
    BEQ_COMPARE --> BEQ_TARGET
    BEQ_TARGET --> FETCH
    DECODE --> JUMP: JMP
    JUMP --> FETCH
    DECODE --> HALTED: HALT
    HALTED --> HALTED
    DECODE --> INVALID: Unsupported opcode
    INVALID --> FETCH
```

**Important implementation note:** The state-transition logic is present, but the declared control outputs (such as `pc_write`, `reg_write`, `mem_read`, `mem_write`, and `alu_control`) are not currently driven by the controller. The `alu_zero` input is also not yet used in the transition logic. Therefore, the diagram documents the current next-state skeleton; it does not indicate that instruction execution or conditional branching is functional.

## RTL Module Reference

| RTL file | Responsibility |
|---|---|
| `rtl/alu.v` | Combinational 8-bit ALU and result flags |
| `rtl/register_file.v` | Parameterized register bank with two asynchronous read ports and one synchronous write port |
| `rtl/program_counter.v` | 12-bit program counter with synchronous reset and enable |
| `rtl/micro8_datapath.v` | Initial register-file/ALU datapath and write-back selection |
| `rtl/micro8_controller.v` | One-hot controller state definitions and next-state logic |

## Repository Structure

```text
Micro-8/
├── rtl/
│   ├── alu.v
│   ├── micro8_controller.v
│   ├── micro8_datapath.v
│   ├── program_counter.v
│   └── register_file.v
├── tb/
│   ├── tb_alu.v
│   ├── tb_micro8_datapath.v
│   ├── tb_microcontroller.v
│   ├── tb_pc.v
│   └── tb_register_bank.v
├── sim/
│   └── waveforms/
└── README.md
```

## Verification

Module-level testbench files are present for the ALU, datapath, controller, program counter, and register bank.

The existence of a testbench does not establish that the associated RTL has passed verification. Simulation results and pass/fail evidence should be added here only after the tests have been run and checked.

### Verification still required

- ALU: arithmetic boundaries, signed overflow, carry/no-borrow, comparisons, shifts, and default control values.
- Register file: reset, valid and out-of-range addresses, simultaneous reads, and write enable behaviour.
- Program counter: reset priority, enabled update, and hold behaviour.
- Datapath: operand selection, ALU result, write-back selection, and register write behaviour.
- Controller: reset state, every opcode path, invalid opcode handling, state sequencing, and control-output assertions.
- Integrated CPU: instruction fetch/decode, register write-back, load/store, branch taken/not taken, jump, and HALT behaviour.

No processor-level pass rate, synthesis result, timing result, or FPGA result is claimed at this stage.

## Design Decisions and Current Limitations

- **Multicycle organisation:** the intended controller sequences operations over multiple cycles rather than requiring a separate datapath for every instruction.
- **Register-file organisation:** two asynchronous read ports and one synchronous write port support two-operand ALU operations.
- **Load/store addressing:** the planned effective address uses a base register plus a signed offset. Address-generation RTL is not yet integrated.
- **BEQ:** the planned comparison uses subtraction and the ALU zero flag. The controller does not yet consume `alu_zero`.
- **Harvard organisation:** separate instruction and data memory interfaces are part of the architecture plan; neither interface is implemented yet.
- **PC integration:** the program counter exists as a standalone module and is not yet connected to the controller or instruction path.

## Roadmap

- [x] Define initial processor parameters and architecture
- [x] Implement initial ALU RTL
- [x] Implement parameterized register-file RTL
- [x] Implement program-counter RTL
- [x] Build an initial ALU/register-file datapath
- [x] Define controller states and next-state transitions
- [ ] Implement and verify controller control outputs
- [ ] Finalize the 16-bit instruction format and decode path
- [ ] Integrate the program counter and instruction-fetch path
- [ ] Implement instruction and data memory interfaces
- [ ] Integrate controller and datapath
- [ ] Execute and verify a small instruction program
- [ ] Add processor-level directed tests and regression checks
- [ ] Synthesize the design and inspect resource/timing reports
- [ ] Evaluate the design on the DE10-Lite FPGA board

Checklist items track implementation progress, not correctness. Mark an item complete only after the work has been implemented and checked.

## Tools and Technologies

- Verilog HDL
- RTL simulation (document simulator, version, and reproducible commands as the project setup is finalized)
- Git and GitHub for version control

---

*Micro8 is a learning project under active development. The repository will be updated as the processor moves from standalone RTL blocks toward a verified multicycle implementation.*
