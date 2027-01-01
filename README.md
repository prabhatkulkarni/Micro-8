# Micro8 — 8-bit Multicycle Processor

Micro8 is an educational processor-design project written in Verilog. The goal is to develop an 8-bit multicycle CPU incrementally, from individual RTL building blocks toward an integrated processor, while documenting the architectural decisions and verification work along the way.

> **Development stage:** Early RTL development. Several individual modules and module-level testbenches are present, but the processor is not yet integrated and is not currently a functioning CPU.

## Architecture at a Glance

| Feature | Current design |
|---|---|
| Data width | 8 bits |
| Instruction width | 16 bits (design specification) |
| Address width | 12 bits |
| General-purpose register file | 8 × 8-bit registers |
| Register-file ports | 2 asynchronous read ports, 1 synchronous write port |
| Processor organisation | Multicycle |
| Memory organisation | Harvard (architectural plan) |
| HDL | Verilog |

The instruction width, address width, multicycle organisation and Harvard memory organisation are architectural specifications. They should not be interpreted as evidence that instruction memory, data memory or a complete instruction-execution path has already been implemented.

## Design Decisions

The current architecture is being developed around the following decisions:

- **Multicycle execution:** instructions are intended to progress through multiple controller states rather than complete in one cycle.
- **Register-based datapath:** the processor uses eight 8-bit general-purpose registers.
- **Load/store addressing:** the planned effective address is formed from a base register and a signed offset.
- **Conditional branch:** the planned BEQ operation uses subtraction and the ALU zero flag to determine whether the operands are equal.
- **Harvard organisation:** instruction and data memory are intended to use separate interfaces.

These describe the design direction; integration and implementation are still in progress.

## RTL Modules

| File | Responsibility | Current status |
|---|---|---|
| `rtl/alu.v` | 8-bit arithmetic and logic operations; result flags | RTL present |
| `rtl/register_file.v` | Parameterized register bank with two combinational read ports and one clocked write port | RTL present |
| `rtl/program_counter.v` | 12-bit program counter with synchronous reset and enable | RTL present |
| `rtl/micro8_datapath.v` | Connects the register file and ALU, with write-back data selection | Partial datapath RTL present |
| `rtl/micro8_controller.v` | Defines multicycle controller states and next-state transitions | Work in progress; control-output logic and integration remain incomplete |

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

Module-level testbench files are included under `tb/` for the ALU, datapath, controller, program counter and register bank.

The presence of a testbench does not by itself mean that a module has passed verification. Test coverage, expected results and simulation outcomes should be recorded as they are run and checked. Processor-level instruction execution and integrated verification have not yet been completed.

## Development Roadmap

- [x] Define the initial processor architecture and design parameters
- [x] Write initial RTL for the ALU
- [x] Write initial RTL for the parameterized register file
- [x] Write initial RTL for the program counter
- [x] Create an initial ALU/register-file datapath
- [ ] Complete and review controller control-output logic
- [ ] Integrate the controller, datapath and program counter
- [ ] Define and implement the instruction format and instruction decode path
- [ ] Add instruction and data memory interfaces
- [ ] Execute a small program at processor level
- [ ] Build directed and integration-level verification, including reset, branch, load/store and write-back cases
- [ ] Run synthesis and review resource/timing reports
- [ ] Evaluate implementation on the Intel/Altera DE10-Lite FPGA board

Checklist items indicate development progress, not verified correctness. Update them only when the corresponding work has been implemented and checked.

## Project Objective

The objective is to learn processor microarchitecture and practical RTL engineering by designing, implementing, debugging and verifying a small multicycle processor. The project is being developed incrementally, with emphasis on clear interfaces, explicit control and datapath behaviour, and evidence-based verification.

## Tools

- Verilog HDL
- RTL simulation (tool and version to be documented with reproducible run instructions)

## Current Limitations

- The processor is not yet integrated into a complete CPU.
- The controller's state-transition logic is present, but its control outputs and full datapath interaction still need implementation.
- Instruction encoding, memory interfaces and processor-level execution remain future work.
- No synthesis, timing or FPGA implementation results are claimed yet.
