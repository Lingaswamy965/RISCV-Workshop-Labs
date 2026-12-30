# Simulation Results

## Actual evidence

| Evidence | Observation |
|---|---|
| [Source and waveform](../screenshots/01_TL_Verilog_Source_and_Waveform.webp) | Correct operands, sum and Y = 0x36; valid propagation; error = 0 |
| [Architecture](../screenshots/02_TL_Verilog_Pipeline_Architecture.webp) | @0 input/control, @1 addition, @2 multiplication |
| [Simulation log](../screenshots/03_Makerchip_Simulation_Log.webp) | Simulation PASSED!!!; SandPiper status 1 / TLV Exit Code 1 |

| Parameter | Expected | Observed |
|---|---:|---:|
| A | 50 | 0x32 = 50 |
| B | 4 | 0x04 = 4 |
| C | 1 | 0x01 = 1 |
| D | 10 | 0x0A = 10 |
| Sum | 54 | 0x36 = 54 |
| Valid Y | 54 | 0x36 = 54 |
| Error | 0 | 0 |

The original run is a passing arithmetic simulation, not a warning-free compilation. The unused D operand is retained because all four operands must be derived. The first correct valid result ends simulation, so repeated alternate-cycle throughput is documented as theoretical rather than empirically verified. No new Makerchip execution was performed when packaging these screenshots.
