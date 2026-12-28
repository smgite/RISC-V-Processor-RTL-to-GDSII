# Physical Design Implementation

## Technology and Tools

- Technology: SKY130A 130 nm
- Standard cell library: sky130_fd_sc_hd
- Physical design flow: OpenLane 2
- Implementation engine: OpenROAD
- Final run: RISCV_CORE_RUN11_FINAL

## Implementation Stages

1. Logic synthesis
2. Technology mapping
3. Floorplanning
4. Power distribution network
5. Global placement
6. Detailed placement
7. Clock tree synthesis
8. Global routing
9. Detailed routing
10. Antenna ECO repair
11. Parasitic extraction
12. Static timing analysis
13. Physical verification
14. GDSII generation

## Final PPA Results

| Parameter | Value |
|---|---:|
| Target frequency | 30 MHz |
| Clock period | 33.333 ns |
| Die width | 600 um |
| Die height | 600 um |
| Die area | 0.36 mm2 |
| Standard cell area | 103614 um2 |
| Estimated power | 4.045 mW |
| Sequential cells | 1028 |

## Physical Verification

| Check | Violations |
|---|---:|
| Setup | 0 |
| Hold | 0 |
| Slew | 0 |
| Capacitance | 0 |
| Fanout | 0 |
| Antenna nets | 0 |
| Antenna pins | 0 |
| Magic DRC | 0 |
| KLayout DRC | 0 |
| LVS | 0 |
| GDSII XOR differences | 0 |

LVS matched 10784 devices and 10709 nets.

These results represent the configured physical
verification checks, not fabrication certification.

## Final Design Artifacts

- GDSII layout
- DEF placement and routing
- LEF abstract
- Technology-mapped netlist
- Power-connected netlist

See physical_design and reports directories.
