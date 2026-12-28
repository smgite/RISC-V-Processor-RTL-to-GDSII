# Manual Antenna ECO Repair

## Problem Identification

A residual antenna violation remained after
automated physical design optimization.

- Affected net: net1423
- Affected sink: _09831_/A1
- Affected metal layer: met1
- Original antenna ratio: 456.78
- Original permitted ratio: 400

## Localized ECO Strategy

Instead of repeating complete detailed routing,
a localized physical design modification was
performed using OpenDB and Tcl.

## Repair Procedure

1. Inspect the violating net and sink.
2. Remove filler cells temporarily.
3. Identify available legal placement space.
4. Insert an antenna protection diode.
5. Connect the diode to the violating net.
6. Connect power and ground terminals.
7. Add the required physical via connection.
8. Verify placement preservation.
9. Restore filler cells.
10. Regenerate and verify final physical artifacts.

## Diode Specifications

Instance: ECO11_ANTENNA_DIODE_1

Master: sky130_fd_sc_hd__diode_2

Location: 206.540 um, 573.920 um

Orientation: MX

## Connectivity

| Pin | Connected Net |
|---|---|
| DIODE | net1423 |
| VGND | VGND |
| VNB | VGND |
| VPB | VPWR |
| VPWR | VPWR |

## Local Via Repair

Via: L1M1_PR_MR

Location: 207.000 um, 575.110 um

The via connects the diode's local interconnect
to the existing metal-1 routing.

## Final Results

- Existing placed cells displaced during
  diode insertion: 0
- Final antenna net violations: 0
- Final antenna pin violations: 0
- DRC errors: 0
- LVS errors: 0
- Timing violations: 0

## Engineering Learning

Logical net connectivity alone is insufficient
for antenna repair. The protection diode must
also be connected through valid physical
routing.

Supporting scripts and reports are available
in scripts/eco and reports/antenna.
