# Assignment 2: Student-ID-Based Pipelined Arithmetic Using TL-Verilog

**Student ID:** 2550401  
**Selected ID:** 50401  
**Tool:** Makerchip IDE (TL-Verilog, SandPiper and Verilator)

## Aim

Implement the assigned arithmetic expression with an ID-derived pipeline depth and input validity condition; calculate the reference result and verify against the simulation.

## Design specifications and theory

The five-digit selection 50401 uses the last-five-digit convention reported in the class reference and should be confirmed with faculty. The last digit 1 selects Y=(A+B)×C. The second-last digit 0 selects two stages; the first digit 5 selects alternate-cycle validity.

A=10×5+0=50, B=4, C=10×0+1=1, D=5+0+4+0+1=10.

Manual calculation: (50+4)×1=54 decimal = 0x36.

The input preparation stage @0 initializes the operands and toggles the valid control. The first arithmetic stage @1 computes the sum and the second @2 multiplies the sum by C. The validity bit travels with each transaction. The 9-bit sum and 17-bit result accommodate the unsigned operand widths without overflow.

## Implementation and evidence

- [Complete TL-Verilog program](../source/pipelined_arithmetic_2550401.tlv)
- [Source and actual waveform](../screenshots/01_TL_Verilog_Source_and_Waveform.webp)
- [Actual pipeline architecture](../screenshots/02_TL_Verilog_Pipeline_Architecture.webp)
- [Actual simulation log](../screenshots/03_Makerchip_Simulation_Log.webp)

## Results

The actual waveform shows a sum and valid output of 0x36 (54) and zero error. The log reports Simulation PASSED!!!, as well as TLV Exit Code 1 and unused-D warning context. The observed arithmetic agrees with manual calculation.

The complete [waveform analysis](Waveform_Analysis.md) explains the first valid output. The [cycle-by-cycle table](Cycle_by_Cycle_Analysis.md) shows the theoretical longer sequence, since the original simulation ends at its first successful valid output.

## Justification

The separate addition and multiplication stages respect the required pipeline depth and provide a boundary between the dependent operations. The valid signals and forwarded C maintain transaction alignment. The latency is two cycles, and the intended throughput is one accepted result every two cycles. Actual frequency and extended alternating throughput are not measured.

## Conclusion

The personalized TL-Verilog implementation produced the expected first valid arithmetic result of 54 and passed Makerchip simulation. The source implements the required alternating input validity and the documentation explains its intended behavior.

## Submission checklist

| Assignment requirement | Evidence |
|---|---|
| 1. ID and operands | [Derivation](Student_ID_Derivation.md) |
| 2. Assigned operation | Derivation and manual calculation |
| 3. Pipeline depth | [Architecture](Pipeline_Architecture.md) |
| 4. Valid-control implementation | Source and architecture |
| 5. Makerchip design and simulation | Screenshots and source |
| 6. Manual expected result | [Expected results](../verification/Expected_Results.md) |
| 7. Complete source and waveform | Source and waveform files |
| 8. Theoretical and actual correlation | [Waveform analysis](Waveform_Analysis.md) |
| 9. Cycle-by-cycle propagation | [Cycle-by-cycle analysis](Cycle_by_Cycle_Analysis.md) |
| 10. Partitioning justification | Architecture and report |
