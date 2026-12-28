# 32-bit RISC-V Processor | RTL-to-GDSII

![Technology](https://img.shields.io/badge/Technology-SKY130A-blue)
![Architecture](https://img.shields.io/badge/Architecture-RV32I_Subset-orange)
![Clock](https://img.shields.io/badge/Clock-30_MHz-blue)
![Verification](https://img.shields.io/badge/Checks-501%2F501-green)
![License](https://img.shields.io/badge/License-MIT-yellow)

## Project Overview

A 32-bit single-cycle RISC-V processor designed
using Verilog HDL and implemented through a
complete RTL-to-GDSII ASIC design flow using
the SKY130A 130 nm process technology.

The project covers processor microarchitecture,
functional verification, logic synthesis,
physical design, multi-corner static timing
analysis and manual antenna ECO repair.

## Key Achievements

| Parameter | Final Result |
|---|---:|
| Architecture | 32-bit single-cycle |
| Instruction set | RV32I subset |
| Technology | SKY130A 130 nm |
| Integrated submodules | 11 |
| Target clock frequency | 30 MHz |
| Clock period | 33.333 ns |
| Die dimensions | 600 x 600 um |
| Die area | 0.36 mm2 |
| Standard cell area | 103614 um2 |
| Estimated power | 4.045 mW |
| Sequential cells | 1028 |
| Overall setup slack | +1.635 ns |
| Overall hold slack | +0.104 ns |
| Timing corners analyzed | 9 |

## Processor Architecture

![Processor Architecture](images/architecture/riscv_core_architecture.svg)

### Integrated Modules

1. Arithmetic Logic Unit
2. ALU Operand Selector
3. Branch Decision Unit
4. Control Unit
5. Immediate Generator
6. Instruction Decoder
7. Load Store Unit
8. Next PC Unit
9. Program Counter
10. Register File
11. Writeback Multiplexer

## Functional Verification

| Verification Stage | Passed | Failed |
|---|---:|---:|
| RTL Simulation | 246 | 0 |
| Post-Synthesis Simulation | 237 | 0 |
| Final SKY130 Gate-Level Simulation | 18 | 0 |
| Total Checks | 501 | 0 |

Verification covers arithmetic, logical operations,
branches, jumps, memory operations, illegal
instructions, alignment faults and reset recovery.

## ASIC Implementation Flow

RTL Design
-> Functional Verification
-> Logic Synthesis
-> Floorplanning
-> Power Distribution Network
-> Placement
-> Clock Tree Synthesis
-> Global Routing
-> Detailed Routing
-> Parasitic Extraction
-> Static Timing Analysis
-> Physical Verification
-> GDSII Generation

## Physical Signoff

| Verification Parameter | Violations |
|---|---:|
| Setup | 0 |
| Hold | 0 |
| Maximum Slew | 0 |
| Maximum Capacitance | 0 |
| Maximum Fanout | 0 |
| Antenna Nets | 0 |
| Antenna Pins | 0 |
| Magic DRC | 0 |
| KLayout DRC | 0 |
| LVS | 0 |
| GDSII XOR Differences | 0 |

LVS matched 10784 devices and 10709 nets.

## Manual Antenna ECO Repair

A residual antenna violation was identified on
net1423 after automated physical design repair.

The original antenna ratio was 456.78 against
a permitted ratio of 400.

A localized Engineering Change Order was
implemented using OpenDB and Tcl scripting.

The repair involved antenna diode insertion,
power and ground connectivity, localized via
connection, placement verification and renewed
physical signoff.

Final antenna net and pin violations: zero.

## Tools and Technologies

- Verilog HDL
- SystemVerilog
- Yosys
- Icarus Verilog
- GTKWave
- OpenLane 2
- OpenROAD
- OpenSTA
- Magic
- KLayout
- Netgen
- SKY130A PDK
- Tcl
- Python
- Linux / WSL

## Repository Structure

| Directory | Description |
|---|---|
| rtl | Processor RTL source files |
| tb | Functional verification testbenches |
| constraints | Timing constraints |
| scripts | Synthesis and ECO scripts |
| synthesis | Synthesized netlist |
| physical_design | GDSII, DEF, LEF and netlists |
| reports | Verification and signoff reports |
| images | Architecture and layout images |
| documentation | Technical project documentation |

## Verification Limitations

- Implements an RV32I subset, not the complete ISA.
- Formal equivalence checking was not performed.
- Final gate-level simulation was functional,
  without SDF timing annotation.
- Power consumption is tool-estimated.
- Complete external-memory system timing
  has not been verified.
- Two constant word-alignment address bits
  are reported as unconstrained endpoints.
- Fabrication readiness has not been established.
- Archived ECO scripts may require local
  environment and path adjustments.

## License

Original project source code is released under
the MIT License. Third-party tools, libraries
and PDK materials retain their respective licenses.
