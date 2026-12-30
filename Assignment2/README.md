# Assignment 2 — Student-ID-Based Pipelined Arithmetic Using TL-Verilog

## Objective

Design and simulate a personalized, two-stage arithmetic pipeline using TL-Verilog in Makerchip. The selected student ID determines the arithmetic expression, number of arithmetic stages, operands and valid-control schedule.

## Student ID and assigned parameters

| Parameter | Value |
|---|---|
| Name | R.Linga Swamy |
| Full numerical student ID | 2550401 |
| Selected five-digit ID | 50401 |
| Last digit | 1 |
| Assigned operation | Y = (A + B) × C |
| Second-last digit | 0 |
| Arithmetic pipeline depth | 2 stages |
| First digit of selected ID | 5 |
| Valid-control condition | Alternate cycles (1, 0, 1, 0, ...) |

**ID selection:** The assignment defines operands for a five-digit ID. The last five digits are used here, following the class reference's reported faculty clarification; confirm that this convention applies to this submission. The assignment's selection tables, rather than its illustrative example, determine the operation and validity schedule.

### Operand derivation

| Operand | Rule | Calculation | Decimal | Hex |
|---|---|---|---:|---|
| A | First two digits | 10 × 5 + 0 | 50 | 0x32 |
| B | Middle digit | 4 | 4 | 0x04 |
| C | Last two digits | 10 × 0 + 1 | 1 | 0x01 |
| D | Sum of five digits | 5 + 0 + 4 + 0 + 1 | 10 | 0x0A |

D is derived as required but is not used by the assigned expression.

## Manual calculation

```text
S = A + B = 50 + 4 = 54
Y = S × C = 54 × 1 = 54
Y = 0x36 = 0b00110110
```

## Pipeline design

```mermaid
flowchart TD
    A["@0: operands A, B, C; toggle and valid_in"] --> B["@1: sum = A + B; valid_s1"]
    B --> C["@2: y = sum × C; valid_out"]
    C --> D["Compare valid output with 54"]
```

The @0 stage initializes the inputs and validity. @1 computes the 9-bit addition; @2 computes the 17-bit product. TL-Verilog stages the operands and valid signals together. The latency from @0 to @2 is two clock cycles, and the intended throughput is one valid result every two cycles after pipeline fill.

### Valid-control logic

```verilog
$toggle = $reset ? 1'b0 : !>>1$toggle;
$valid_in = !$reset && $toggle;
```

During reset, toggle and input validity are zero. After reset, the toggle inverts its value each cycle; valid_in therefore alternates high and low. The valid bit propagates through @1 and @2. Arithmetic data must be interpreted only when valid_out is high.

## Source code

[Complete TL-Verilog source (.tlv)](source/pipelined_arithmetic_2550401.tlv)

[Original uploaded source (.v)](source/pipelined_arithmetic_2550401.v)

Both files contain identical TL-Verilog source. The .v file retains the original upload name; the .tlv file uses the native TL-Verilog extension for Makerchip. Neither is a separate plain-Verilog implementation.

## Simulation procedure

1. Open [Makerchip IDE](https://makerchip.com/sandbox/).
2. Copy the contents of the .tlv source file into the editor.
3. Compile and simulate.
4. Inspect the DIAGRAM and WAVEFORM tabs.
5. Compare the hexadecimal output 36 with decimal 54.
6. Inspect the LOG tab for the simulator result.

## Actual simulation evidence

### Source code and waveform

![Actual source and waveform for ID 2550401](screenshots/01_TL_Verilog_Source_and_Waveform.webp)

The captured waveform shows A = 32, B = 4, C = 1, D = A (hexadecimal), the sum transitioning to 36 and Y becoming 36 while valid_out is asserted. The error signal is zero.

### Pipeline architecture

![Makerchip-generated architecture](screenshots/02_TL_Verilog_Pipeline_Architecture.webp)

The generated diagram shows @0, @1 and @2 and the forwarding of operands and validity through the pipeline. The two arithmetic stages are @1 and @2.

### Simulation log

![Actual Makerchip simulation log](screenshots/03_Makerchip_Simulation_Log.webp)

The captured log reports **Simulation PASSED!!!**. It also reports SandPiper status 1 / TLV Exit Code 1 and displays an unused-D warning context. The simulation completed successfully, but the run was not warning-free.

## Theoretical versus actual results

| Signal | Expected decimal | Observed hex | Result |
|---|---:|---|---|
| A | 50 | 32 | Match |
| B | 4 | 4 | Match |
| C | 1 | 1 | Match |
| D | 10 | A | Match |
| sum | 54 | 36 | Match |
| Y (valid) | 54 | 36 | Match |
| error | 0 | 0 | Match |

The original testbench ends when its first correct valid output is detected. Thus, the screenshots verify the first transaction and its valid propagation; the longer alternating sequence below is theoretical, not an extended simulation result.

## Cycle-by-cycle propagation

The following idealized schedule assumes reset has initialized the stages and is released in cycle 1. Only valid data slots are shown.

| Cycle | reset | valid_in | valid_s1 | valid_out | Valid sum | Valid Y |
|---:|---:|---:|---:|---:|---|---|
| 0 | 1 | 0 | 0 | 0 | — | — |
| 1 | 0 | 1 | 0 | 0 | — | — |
| 2 | 0 | 0 | 1 | 0 | 54 | — |
| 3 | 0 | 1 | 0 | 1 | — | 54 |
| 4 | 0 | 0 | 1 | 0 | 54 | — |
| 5 | 0 | 1 | 0 | 1 | — | 54 |
| 6 | 0 | 0 | 1 | 0 | 54 | — |
| 7 | 0 | 1 | 0 | 1 | — | 54 |

## Pipeline partitioning justification

The expression has two dependent arithmetic operations. Computing addition in @1 and multiplication in @2 respects the assigned depth and provides a register boundary between the operators. This can reduce the combinational path per stage compared with an unpipelined chain; actual clock speed is not measured in this simulation. A 9-bit sum accommodates two unsigned 8-bit values, and a 17-bit result accommodates the product of the 9-bit sum with an 8-bit operand. No arithmetic overflow occurs for the assigned operands.

## Documentation and verification

| File | Contents |
|---|---|
| [Assignment report](Documentation/Assignment_2_Report.md) | Consolidated assignment explanation |
| [Student ID derivation](Documentation/Student_ID_Derivation.md) | Parameter and operand selection |
| [Pipeline architecture](Documentation/Pipeline_Architecture.md) | Stage functions and widths |
| [Waveform analysis](Documentation/Waveform_Analysis.md) | Actual waveform interpretation |
| [Cycle-by-cycle analysis](Documentation/Cycle_by_Cycle_Analysis.md) | Theoretical timing and validity |
| [Questions and answers](Documentation/Questions_and_Answers.md) | Viva preparation |
| [Expected results](verification/Expected_Results.md) | Independent manual reference |
| [Simulation results](verification/Simulation_Results.md) | Observed evidence and limits |

## Repository structure

```text
Assignment2/
├── README.md
├── source/
│   ├── pipelined_arithmetic_2550401.tlv
│   └── pipelined_arithmetic_2550401.v
├── screenshots/
│   ├── 01_TL_Verilog_Source_and_Waveform.webp
│   ├── 02_TL_Verilog_Pipeline_Architecture.webp
│   └── 03_Makerchip_Simulation_Log.webp
├── Documentation/
│   ├── Assignment_2_Report.md
│   ├── Student_ID_Derivation.md
│   ├── Pipeline_Architecture.md
│   ├── Waveform_Analysis.md
│   ├── Cycle_by_Cycle_Analysis.md
│   └── Questions_and_Answers.md
└── verification/
    ├── Expected_Results.md
    └── Simulation_Results.md
```

## Conclusion

The student-specific two-stage TL-Verilog design produced the expected value 54 (0x36) at the first valid output, with zero arithmetic error and a passing Makerchip simulation. Alternate-cycle input acceptance is implemented by the toggle logic and explained by the theoretical timing table.
