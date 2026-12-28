# Static Timing Analysis

## Clock Constraints

| Parameter | Value |
|---|---:|
| Clock period | 33.333 ns |
| Target frequency | 30 MHz |
| Clock uncertainty | 0.250 ns |
| Maximum input delay | 2 ns |
| Maximum output delay | 2 ns |
| Timing corners | 9 |

## Overall Timing Results

| Parameter | Result |
|---|---:|
| Worst setup slack | +1.635 ns |
| Worst hold slack | +0.104 ns |
| Setup violations | 0 |
| Hold violations | 0 |

## Critical Setup Path

- Startpoint: instr[21]
- Endpoint: mem_req
- Data arrival time: 29.45 ns
- Data required time: 31.08 ns
- Setup slack: approximately +1.63 ns

## Register-to-Register Audit

Corner: max_ss_100C_1v60

| Parameter | Result |
|---|---:|
| Register output pins | 1028 |
| Register data pins | 1028 |
| R2R setup slack | +10.76 ns |
| R2R hold slack | +0.89 ns |

The overall critical path is an input-to-output
path rather than a register-to-register path.

## Timing Coverage

Two constant word-alignment output bits,
mem_addr[0] and mem_addr[1], are reported as
unconstrained endpoints.

Full external-memory system timing has not
been verified.

## Supporting Reports

See reports/timing for the nine timing corners.
