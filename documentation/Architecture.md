# Processor Microarchitecture

## Overview

The processor implements a 32-bit single-cycle
RV32I subset with separate external instruction
and data memory interfaces.

## Architecture Specifications

- Data width: 32 bits
- Instruction width: 32 bits
- Register file: 32 x 32 bits
- Register x0: Hardwired to zero
- Execution model: Single-cycle
- Integrated submodules: 11
- Clock target: 30 MHz

## Functional Modules

| Module | Function |
|---|---|
| ALU | Arithmetic and logical operations |
| ALU Operand Selector | Selects ALU operands |
| Branch Decision Unit | Evaluates branch conditions |
| Control Unit | Generates instruction control signals |
| Immediate Generator | Extracts and extends immediates |
| Instruction Decoder | Extracts instruction fields |
| Load Store Unit | Handles memory accesses |
| Next PC Unit | Calculates next instruction address |
| Program Counter | Stores current instruction address |
| Register File | Stores general-purpose registers |
| Writeback Mux | Selects register writeback data |

## Instruction Categories

- Register arithmetic and logical instructions
- Immediate arithmetic and logical instructions
- Conditional branches
- JAL and JALR
- LUI and AUIPC
- Byte, halfword and word loads
- Byte, halfword and word stores

## Fault Handling

The processor implements custom halt and fault
handling for unsupported instructions and
misaligned accesses.

This is not a complete privileged RISC-V
exception handling implementation.

## Synthesized Architecture

![Architecture](../images/architecture/riscv_core_architecture.svg)
