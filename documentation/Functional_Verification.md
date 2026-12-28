# Functional Verification

## Verification Summary

| Stage | Passed | Failed |
|---|---:|---:|
| RTL Simulation | 246 | 0 |
| Post-Synthesis Simulation | 237 | 0 |
| Final SKY130 Gate-Level Simulation | 18 | 0 |
| Cumulative Checks | 501 | 0 |

## Regression Categories

| Test Suite | RTL | Post-Synthesis |
|---|---:|---:|
| Basic Processor | 20 | 20 |
| Arithmetic | 29 | 29 |
| Branch | 17 | 17 |
| Jump and Upper Immediate | 15 | 15 |
| Memory | 30 | 30 |
| Exception | 135 | 126 |
| Total | 246 | 237 |

The post-synthesis exception testbench uses
observable register preservation checks instead
of certain optimized internal control signals.

## Final Gate-Level Verification

The final technology-mapped netlist passed
18 functional smoke-test checks covering:

- Reset behavior
- Arithmetic execution
- Memory reads and writes
- Illegal instruction handling
- Halt behavior
- Reset recovery

## Limitations

The 501 checks are cumulative across verification
stages, not 501 distinct instruction test cases.

Formal equivalence was not performed.

Gate-level simulation was conducted without
SDF timing annotation.

## Supporting Evidence

See the reports/verification directory.
