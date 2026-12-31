# Day 3 – VSD RISC-V MYTH Workshop

## Introduction

Day 3 introduces Transaction-Level Verilog (TL-Verilog) using Makerchip. The experiments cover combinational arithmetic, multiplexers, sequential calculation, counters, pipelines, validity, memory and behavioral hierarchy. These concepts prepare for building the datapath and control logic of a RISC-V processor.

## Objectives

- Understand arithmetic, operand widths, operation selection and reset.
- Learn sequential feedback and pipelining using TL-Verilog stages.
- Explore valid/when conditions, stored values and replicated logic.
- Document the original source, block diagram and waveform evidence using GitHub.

## Tools used

| Tool | Purpose |
|---|---|
| Makerchip | TL-Verilog editing, compilation, diagram generation and simulation |
| TL-Verilog | Hardware description |
| SandPiper | TL-Verilog translation |
| Verilator | HDL simulation |
| GitHub | Documentation and source organization |

## Original-file preservation

Every filename, file extension, folder path, photograph and source file is preserved exactly as provided in DAY-3.zip. This README is the only added file. No screenshot, code, or existing document was edited, renamed, reassigned or regenerated.

The following experiment headings and attachments follow the original file names, including their original spelling. Where an uploaded source and capture show different circuitry, the observation is recorded without correcting or moving the original files. The theory paragraphs describe the intended lab, not a claim that it was fully verified.

## Experiment index

| No. | Experiment (original name) | Original source |
| ---: | --- | --- |
| 01 | [Arthimetic](#experiment-01) | [Arthimetic.v](Arthimetic.v) |
| 02 | [caluclator1](#experiment-02) | [caluclator1.v](caluclator1.v) |
| 03 | [caluclator2](#experiment-03) | [caluclator2.v](caluclator2.v) |
| 04 | [pipelining](#experiment-04) | [pipelining.v](pipelining.v) |
| 05 | [counter](#experiment-05) | [counter.v](counter.v) |
| 06 | [mux](#experiment-06) | [mux.v](mux.v) |
| 07 | [counter & caluclator](#experiment-07) | [counter & caluclator.v](counter%20%26%20caluclator.v) |
| 08 | [cycle caluclator](#experiment-08) | [cycle caluclator.v](cycle%20caluclator.v) |
| 09 | [cycle caluclator with validation](#experiment-09) | [cycle caluclator with validation.v](cycle%20caluclator%20with%20validation.v) |
| 10 | [caluclator with single value memory](#experiment-10) | [caluclator with single value memory.v](caluclator%20with%20single%20value%20memory.v) |
| 11 | [Conway’s Game of Life](#experiment-11) | [Conway’s Game of Life.v](Conway%E2%80%99s%20Game%20of%20Life.v) |
| 12 | [3D Distance Calculation](#experiment-12) | [3D Distance Calculation.v](3D%20Distance%20Calculation.v) |

## Experiments

Each experiment includes detailed learning objectives, theory, signal descriptions, illustrative expected values, simulation checks and a conclusion. Original images and full source files are linked without alteration.

<a id="experiment-01"></a>

### Experiment 01 – Arthimetic

#### Aim

Perform addition, subtraction, multiplication and division, understand bit widths and read the output in a waveform.

#### Theory and working principle

Unsigned 4-bit inputs range from 0 through 15. Addition can produce 30, which requires five bits; multiplication can produce 225, which requires eight. A 32-bit result accommodates the example calculator operations. A two-bit operation selector can select a calculated result using conditional operators. Division should be tested only with a nonzero divisor unless a guard is implemented.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| a, b | Operands |
| sum, diff, prod, quot | Parallel arithmetic results |
| op | Select operation |
| out / cout | Selected result |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| 7 + 9 | 16 |
| 7 − 3 | 4 |
| 7 × 3 | 21 |
| 7 ÷ 3 | 2 (integer quotient) |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Inspect operand values against the selected arithmetic result. In a simple adder waveform, make sure carry-out is retained in the fifth bit. For calculator testing, use each selection and a nonzero denominator.
6. Save the verified source and screenshots.

#### Source code

[Arthimetic.v](Arthimetic.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   // Connect SV inputs to TLV pipesignals.
   $reset = *reset;
   $val1[31:0] = $rand1[3:0];
   $val2[31:0] = $rand2[3:0];

   $op[1:0] = 2'b00;

   $sum[31:0]  = $val1 + $val2;
   $diff[31:0] = $val1 - $val2;
   $prod[31:0] = $val1 * $val2;
   $quot[31:0] = $val1 / $val2;

   $cout[31:0] = 
      ($op == 0) ? $sum :
      ($op == 1) ? $diff :
      ($op == 2) ? $prod : $quot;
   //...
   
   // Assert these to end simulation (before the cycle limit).
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
\SV
   endmodule
```

</details>

#### Original screenshots

Only one screenshot was present under this experiment name; no separate image was created.

**Waveform — arthimetic.png**

![arthimetic.png](arthimetic.png)

#### File verification note

The saved code is a four-operation calculator with addition selected. The original capture shows a five-bit adder waveform, rather than a separate calculator diagram.

#### Learning outcome

The exercise introduces arithmetic expressions, bit widths and conditional selection, which are later used in the CPU ALU.

<a id="experiment-02"></a>

### Experiment 02 – caluclator1

#### Aim

Design a four-function calculator using arithmetic operators and a multiplexer.

#### Theory and working principle

Combinational logic responds to the current input values; it does not remember earlier inputs. Addition, subtraction, multiplication and division may be computed in parallel. A two-bit op signal controls a 4-to-1 multiplexer. The lab's fixed addition stimulus can demonstrate addition but does not exhaustively exercise the other selections.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| val1, val2 | First and second operands |
| op[1:0] | Operation selection |
| sum / diff / prod / quot | Arithmetic candidates |
| cout | Combinational result |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| 00: ADD, 8 and 2 | 10 |
| 01: SUB, 8 and 2 | 6 |
| 10: MUL, 8 and 2 | 16 |
| 11: DIV, 8 and 2 | 4 |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Change op and operands in an independent copy of the sandbox, and compare the selected output against the expected arithmetic. Confirm that output selection is not delayed by a state register.
6. Save the verified source and screenshots.

#### Source code

[caluclator1.v](caluclator1.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   // Connect SV inputs to TLV pipesignals.
   $reset = *reset;
   $reset = *reset;

   $val1[31:0] = >>1$out;
   $val2[31:0] = $rand2[3:0];
   $op[1:0] = $rand3[1:0];

   $sum[31:0] = $val1 + $val2;
   $diff[31:0] = $val1 - $val2;
   $prod[31:0] = $val1 * $val2;
   $quot[31:0] = ($val2 != 0) ? ($val1 / $val2) : 32'b0;

   $out[31:0] = $reset ? 32'b0 :
                ($op == 2'b00) ? $sum :
                ($op == 2'b01) ? $diff :
                ($op == 2'b10) ? $prod :
                                 $quot;

   
   // Assert these to end simulation (before the cycle limit).
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
\SV
   endmodule
```

</details>

#### Original screenshots

**Diagram — caluclator1.png**

![caluclator1.png](caluclator1.png)

**Waveform — caluclator1waveform.png**

![caluclator1waveform.png](caluclator1waveform.png)

#### File verification note

The supplied source is sequential with one-cycle feedback, whereas the photographs show the combinational calculator. The files are retained together exactly as named.

#### Learning outcome

The exercise demonstrates how an arithmetic datapath and a multiplexer work together. The original files remain unchanged.

<a id="experiment-03"></a>

### Experiment 03 – caluclator2

#### Aim

Introduce a one-cycle feedback path, reset and a running calculation.

#### Theory and working principle

A sequential circuit stores state. TL-Verilog's >>1 alignment can obtain the prior transaction's output; in a same-stage sequential feedback path this is the previous cycle. A selector chooses the arithmetic result. Reset establishes a known initial result so the accumulator does not depend on uninitialized state.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| reset | Initializes output |
| val1 | Previous output |
| val2 | New operand |
| op | Arithmetic operation |
| out | Stored calculation result |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| Reset | 0 |
| ADD 5 | 5 |
| ADD 3 | 8 |
| SUB 2 | 6 |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Follow the feedback path in DIAGRAM and check that a valid output is reused as the next first operand. Ignore undefined initialization cycles and confirm reset behavior.
6. Save the verified source and screenshots.

#### Source code

[caluclator2.v](caluclator2.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   // Connect SV inputs to TLV pipesignals.
   $reset = *reset;

   |comp
      @1
         $err1 = $bad_input || $illegal_op;
      @3
         $err2 = $err1 || $overflow;
      @6
         $err3 = $err2 || $div_by_zero;
   // Assert these to end simulation (before the cycle limit).
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
\SV
   endmodule
```

</details>

#### Original screenshots

**Diagram — caluclator2.png**

![caluclator2.png](caluclator2.png)

**Waveform — caluclator2waveform.png**

![caluclator2waveform.png](caluclator2waveform.png)

#### File verification note

The saved source contains a staged OR/error detector, while the supplied captures show a sequential calculator. No source or capture was substituted.

#### Learning outcome

This experiment explains the difference between stateful sequential computation and a combinational calculator.

<a id="experiment-04"></a>

### Experiment 04 – pipelining

#### Aim

Distribute error detection among stages @1, @3 and @6.

#### Theory and working principle

A pipeline divides a computation into stages. Transaction-Level Verilog inserts alignment registers when signals are consumed in later stages. In this exercise, err1 is the OR of bad input and illegal operation, err2 adds overflow, and err3 adds division-by-zero. Intermediate signals must align with the same transaction.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| bad_input, illegal_op | Initial errors |
| err1 | @1 result |
| overflow, err2 | @3 accumulated error |
| div_by_zero, err3 | @6 final error |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| No errors | err3 = 0 |
| Only bad input | err3 = 1 |
| Only overflow | err3 = 1 |
| Only division by zero | err3 = 1 |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Expand the pipeline in DIAGRAM and verify the three OR computations and intermediate register stages. Compare waveform values belonging to the same transaction rather than comparing every signal on the same displayed cycle.
6. Save the verified source and screenshots.

#### Source code

[pipelining.v](pipelining.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   // Connect SV inputs to TLV pipesignals.
   $out[4:0] = $in1 [3:0] + $in2 [3:0];
   // Assert these to end simulation (before the cycle limit).
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
\SV
   endmodule
```

</details>

#### Original screenshots

**Diagram — pipeliningdiagram.png**

![pipeliningdiagram.png](pipeliningdiagram.png)

**Waveform — pipelining waveform.png**

![pipelining waveform.png](pipelining%20waveform.png)

#### File verification note

The photographs show the error-detection pipeline. The supplied source is a combinational adder, so it does not match those screenshots.

#### Learning outcome

Pipeline partitioning and transaction alignment are central to later CPU pipeline stages.

<a id="experiment-05"></a>

### Experiment 05 – counter

#### Aim

Design a clocked up-counter with reset and increment-by-one feedback.

#### Theory and working principle

A counter needs a state value and an incrementer. On reset, its count is zero; on other active cycles, the next count is the previous count plus one. A width of N bits permits values 0 through 2^N−1, after which an unsigned counter wraps. A single-bit counter alternates between zero and one and can generate a periodic valid signal.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| reset | Active reset control |
| cnt | Stored count |
| >>1 cnt | Previous count |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| Reset | 0 |
| First active cycle | 1 |
| Second active cycle | 2 |
| Third active cycle | 3 |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Locate the count register and feedback path in the intended sandbox, then compare successive count values after reset. The supplied files named counter do not establish this behavior.
6. Save the verified source and screenshots.

#### Source code

[counter.v](counter.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   // Connect SV inputs to TLV pipesignals.
   $reset = *reset;
   $in1[7:0] = 47;
   $in2[7:0] = 45;
   $out[7:0] = $sel ? $in1[7:0] : $in2[7:0];
   
   // Assert these to end simulation (before the cycle limit).
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
\SV
   endmodule
```

</details>

#### Original screenshots

**Diagram — counter diagram.png**

![counter diagram.png](counter%20diagram.png)

**Waveform — counter waveform.png**

![counter waveform.png](counter%20waveform.png)

#### File verification note

The original named source is a multiplexer and the photographs show an adder. A counter implementation is not verified by these files.

#### Learning outcome

Counting provides the basis of cycle tracking, periodic enables and validity generation.

<a id="experiment-06"></a>

### Experiment 06 – mux

#### Aim

Select one of two inputs using a one-bit selection signal.

#### Theory and working principle

A multiplexer routes one of several data inputs to a single output. The 2-to-1 version selects in1 for sel = 1 and in2 for sel = 0. Both inputs and output have the same width. A MUX is combinational and is commonly used for ALU operands, write-back and next-PC selection.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| in1 | 8-bit input, 47 |
| in2 | 8-bit input, 45 |
| sel | One-bit control |
| out | Selected data |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| sel = 0 | 45 (0x2D) |
| sel = 1 | 47 (0x2F) |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Change sel and confirm the displayed output matches its selected operand. Note that the saved MUX screenshots show 0x2F and 0x2D.
6. Save the verified source and screenshots.

#### Source code

[mux.v](mux.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   // Connect SV inputs to TLV pipesignals.
   $reset = *reset;
   
   |calc
      @1
         $reset = *reset;

         // Single-bit counter
         $valid = $reset ? 1'b0 : !>>1$valid;

         // Calculator inputs
         $val1[31:0] = >>2$out;
         $val2[31:0] = 32'd3;
         $op[1:0] = 2'b00;

         // Arithmetic operations
         $sum[31:0] = $val1 + $val2;
         $diff[31:0] = $val1 - $val2;
         $prod[31:0] = $val1 * $val2;
         $quot[31:0] = ($val2 != 0) ?
                       ($val1 / $val2) : 32'b0;

      @2
         $out[31:0] = ($reset || !$valid) ? 32'b0 :
                      ($op == 2'b00) ? $sum :
                      ($op == 2'b01) ? $diff :
                      ($op == 2'b10) ? $prod :
                                       $quot;
   // Assert these to end simulation (before the cycle limit).
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
\SV
   endmodule
```

</details>

#### Original screenshots

**Diagram — mux diagram.png**

![mux diagram.png](mux%20diagram.png)

**Waveform — mux waveform.png**

![mux waveform.png](mux%20waveform.png)

#### File verification note

The captures show a 2:1 MUX with values 47 and 45. The supplied mux source is a two-cycle calculator; the original file remains unchanged.

#### Learning outcome

The MUX is a fundamental component of digital data routing.

<a id="experiment-07"></a>

### Experiment 07 – counter & caluclator

#### Aim

Combine a counter and sequential calculator in a named pipeline.

#### Theory and working principle

A named pipeline groups related transactions. A resettable counter and a feedback-based calculator can operate within stage @1. Count increments once per active cycle. Calculator output is fed back for the next operation. Using a fixed addition operand makes expected states predictable before random stimulus is applied.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| cnt | Count of active cycles |
| val1 | Prior calculator result |
| val2 | Second operand |
| out | Running result |
| reset | Reset state |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| Reset | cnt = 0, out = 0 |
| Cycle 1, ADD 3 | cnt = 1, out = 3 |
| Cycle 2, ADD 3 | cnt = 2, out = 6 |
| Cycle 3, ADD 3 | cnt = 3, out = 9 |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Verify both count and result at the intended stage, and check one-cycle feedback. The illustrative test assumes a constant second operand of 3 and addition.
6. Save the verified source and screenshots.

#### Source code

[counter & caluclator.v](counter%20%26%20caluclator.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   // Connect SV inputs to TLV pipesignals.
   
   |calc
      @1
         $reset = *reset;

         // Single-bit counter
         $valid = $reset ? 1'b0 : !>>1$valid;

         // Validity condition
         $valid_or_reset = $valid || $reset;

      ?$valid_or_reset
         @1
            // Calculator inputs
            $val1[31:0] = >>2$out;
            $val2[31:0] = 32'd3;

            // Three-bit operation selection
            $op[2:0] = 3'b000;

            // Arithmetic operations
            $sum[31:0] = $val1 + $val2;
            $diff[31:0] = $val1 - $val2;
            $prod[31:0] = $val1 * $val2;
            $quot[31:0] = ($val2 != 0) ?
                          ($val1 / $val2) : 32'b0;

         @2
            // Memory multiplexer
            $mem[31:0] = $reset ? 32'b0 :
                         ($op == 3'b101) ? $val1 :
                                          >>2$mem;

            // Calculator output multiplexer
            $out[31:0] = $reset ? 32'b0 :
                         ($op == 3'b000) ? $sum :
                         ($op == 3'b001) ? $diff :
                         ($op == 3'b010) ? $prod :
                         ($op == 3'b011) ? $quot :
                         ($op == 3'b100) ? >>2$mem :
                                          $val1;
   *failed = 1'b0;
\SV
   endmodule
```

</details>

#### Original screenshots

**Diagram — counter & caluclator diagram.png**

![counter & caluclator diagram.png](counter%20%26%20caluclator%20diagram.png)

**Waveform — counter & caluclator waveform.png**

![counter & caluclator waveform.png](counter%20%26%20caluclator%20waveform.png)

#### File verification note

The supplied source is a calculator with validity and a memory MUX. The screenshots depict a two-cycle calculator. The original same-name files have been retained.

#### Learning outcome

The exercise connects state, arithmetic and pipeline structure in a single design.

<a id="experiment-08"></a>

### Experiment 08 – cycle caluclator

#### Aim

Split the calculator into two stages and accept a useful calculation every alternate cycle.

#### Theory and working principle

At stage @1 the arithmetic candidates are computed. At stage @2 the result multiplexer selects the output. A one-bit toggle generates alternate validity, and >>2$out provides the earlier result for the next useful transaction. This retiming illustrates how sequential dependencies can be accommodated by spacing operations.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| valid | Alternate-transaction pulse |
| val1 | Two-transaction aligned feedback |
| val2 | Operand |
| sum / diff / prod / quot | @1 candidates |
| out | @2 selected result |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| Reset | 0 |
| Valid, ADD 3 | 3 |
| Invalid | 0 in the explicitly cleared-output version |
| Valid, ADD 3 | 6 |
| Next valid, ADD 3 | 9 |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Inspect the validity pulse and verify the aligned result at @2. The expected sequence assumes fixed addition and the version that clears invalid results; compare stage-aligned values.
6. Save the verified source and screenshots.

#### Source code

[cycle caluclator.v](cycle%20caluclator.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   |calc
      @1
         $reset = *reset;

         // Single-bit counter
         $valid = $reset ? 1'b0 : !>>1$valid;

         // Validity condition
         $valid_or_reset = $valid || $reset;

      ?$valid_or_reset
         @1
            // Calculator inputs
            $val1[31:0] = >>2$out;
            $val2[31:0] = 32'd3;

            // Three-bit operation selection
            $op[2:0] = 3'b000;

            // Arithmetic operations
            $sum[31:0] = $val1 + $val2;
            $diff[31:0] = $val1 - $val2;
            $prod[31:0] = $val1 * $val2;
            $quot[31:0] = ($val2 != 0) ?
                          ($val1 / $val2) : 32'b0;

         @2
            // Memory multiplexer
            $mem[31:0] = $reset ? 32'b0 :
                         ($op == 3'b101) ? $val1 :
                                          >>2$mem;

            // Calculator output multiplexer
            $out[31:0] = $reset ? 32'b0 :
                         ($op == 3'b000) ? $sum :
                         ($op == 3'b001) ? $diff :
                         ($op == 3'b010) ? $prod :
                         ($op == 3'b011) ? $quot :
                         ($op == 3'b100) ? >>2$mem :
                                          $val1;
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
\SV
   endmodule
```

</details>

#### Original screenshots

**Diagram — cycle caluclator diagram.png**

![cycle caluclator diagram.png](cycle%20caluclator%20diagram.png)

**Waveform — cycle caluclator waveform.png**

![cycle caluclator waveform.png](cycle%20caluclator%20waveform.png)

#### File verification note

The diagram and source contain a memory-capable calculator; the waveform shows the earlier two-cycle design. They should not be treated as evidence of an identical run.

#### Learning outcome

The exercise demonstrates two-stage retiming and the relationship between feedback delay and allowed transaction frequency.

<a id="experiment-09"></a>

### Experiment 09 – cycle caluclator with validation

#### Aim

Apply a when condition to qualify calculations and reset.

#### Theory and working principle

Valid is high on alternate transactions. valid_or_reset is the logical OR of validity and reset, which allows reset to initialize state even when valid is low. A TL-Verilog ? when scope identifies when signals are meaningful. Unlike explicit invalid-output clearing, an invalid transaction does not require a particular numerical data value.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| reset | Initialization |
| valid | Transaction validity |
| valid_or_reset | When condition |
| out | Result meaningful on qualified transactions |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| Reset, valid=0 | valid_or_reset=1; out=0 |
| Valid | valid_or_reset=1; execute |
| Invalid, reset=0 | valid_or_reset=0; result uninterpreted |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Observe valid and valid_or_reset together. Check that computations occur on the qualified transactions and that reset clears state. Avoid asserting that invalid data must equal zero.
6. Save the verified source and screenshots.

#### Source code

[cycle caluclator with validation.v](cycle%20caluclator%20with%20validation.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   `include "sqrt32.v";
   m4_makerchip_module
\TLV

   |calc
      
      // DUT
      /coord[1:0]
         @1
            $sq[9:0] = $value[3:0] ** 2;
      @2
         $cc_sq[10:0] = /coord[0]$sq + /coord[1]$sq;
      @3
         $cc[4:0] = sqrt($cc_sq);


      // Print
      @3
         \SV_plus
            always_ff @(posedge clk) begin
               \$display("sqrt((\%2d ^ 2) + (\%2d ^ 2)) = %2d", /coord[0]$value, /coord[1]$value, $cc);
            end

\SV
endmodule
```

</details>

#### Original screenshots

**Diagram — cycle caluclator with validation.png**

![cycle caluclator with validation.png](cycle%20caluclator%20with%20validation.png)

**Waveform — cycle caluclator with validation waveform .png**

![cycle caluclator with validation waveform .png](cycle%20caluclator%20with%20validation%20waveform%20.png)

#### File verification note

The screenshots show a validity-qualified calculator with memory. The same-name source is a two-coordinate distance calculation starter.

#### Learning outcome

Validity separates meaningful data from bubbles, a concept used throughout pipelined processors.

<a id="experiment-10"></a>

### Experiment 10 – caluclator with single value memory

#### Aim

Extend calculator operation selection and demonstrate store and recall.

#### Theory and working principle

A three-bit selector can encode six meaningful operations: four arithmetic operations, recall and store. A single 32-bit memory value uses feedback so that an unstored value is retained. Store copies the previous calculator result into memory; recall selects the stored value as calculator output. Both memory and output should initialize to zero on reset in the intended design.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| op[2:0] | 000 add; 001 subtract; 010 multiply; 011 divide; 100 recall; 101 store |
| mem | Retained memory value |
| out | Current calculation |
| valid_or_reset | Update qualification |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| Reset | out=0, mem=0 |
| ADD 5 | out=5, mem=0 |
| STORE | out=5, mem=5 |
| ADD 3 | out=8, mem=5 |
| RECALL | out=5, mem=5 |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Execute the suggested operation sequence in a verified memory-calculator sandbox. Confirm that memory does not change during arithmetic operations and recall retrieves the stored value.
6. Save the verified source and screenshots.

#### Source code

[caluclator with single value memory.v](caluclator%20with%20single%20value%20memory.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   `include "sqrt32.v";
   m4_makerchip_module
\TLV

   |calc
      
      // DUT
      /coord[1:0]
         @1
            $sq[9:0] = $value[3:0] ** 2;
      @2
         $cc_sq[10:0] = /coord[0]$sq + /coord[1]$sq;
      @3
         $cc[4:0] = sqrt($cc_sq);


      // Print
      @3
         \SV_plus
            always_ff @(posedge clk) begin
               \$display("sqrt((\%2d ^ 2) + (\%2d ^ 2)) = %2d", /coord[0]$value, /coord[1]$value, $cc);
            end

\SV
endmodule
```

</details>

#### Original screenshots

**Diagram — caluclator with single value memory diag.png**

![caluclator with single value memory diag.png](caluclator%20with%20single%20value%20memory%20diag.png)

**Waveform — caluclator with single value memory waveform.png**

![caluclator with single value memory waveform.png](caluclator%20with%20single%20value%20memory%20waveform.png)

#### File verification note

Both original photographs and the source show the two-coordinate distance calculation starter, not a memory calculator. The intended memory exercise is described above, but these files do not verify it.

#### Learning outcome

This lab introduces storage, selection and retention, which help explain CPU register and memory structures.

<a id="experiment-11"></a>

### Experiment 11 – Conway’s Game of Life

#### Aim

Model a cellular automaton using two-dimensional behavioral hierarchy.

#### Theory and working principle

The design uses replicated xx and yy scopes to represent a 10×10 grid. Each cell evaluates its neighbors at each generation. A live cell survives with two or three live neighbors, whereas a dead cell becomes alive with exactly three. Otherwise it is dead. The supplied code counts a 3×3 neighborhood including the current cell, so a live cell survives with an inclusive count of three or four. Edge guards prevent wraparound in the intended grid.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| alive | Current cell state |
| row_cnt | Three-cell row population |
| cnt | 3×3 population including center |
| alive_cnt | Total live cells |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| Dead cell; 3 live neighbors | Alive |
| Live cell; 2 or 3 live neighbors | Alive |
| Live cell; 0, 1 or 4–8 neighbors | Dead |
| Dead cell; other count | Dead |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Expand the cell hierarchy in WAVEFORM and inspect successive generations or printed grid output in LOG. The source has a commented initialization macro; confirm that initialization is driven in the intended tutorial environment.
6. Save the verified source and screenshots.

#### Source code

[Conway’s Game of Life.v](Conway%E2%80%99s%20Game%20of%20Life.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV

// --------------------------------------------------------------------
//
// This example implements Conway's Game of Life.
// In this "game", a grid of cells (10x10) are born and die based on the
// number of live neighbors they have in each step (clock cycle).
// A cell's neighbors are the surrounding 8 cells, which includes the
// diagonals.
//   - A cell is born if exactly 3 neighbors are alive.
//   - A cell dies from overcrowding or starvation if it have >3 or <2
//     neighbors.
//
// Output shows the grid in each step of simulation.
//
// This example shows:
//   - Use of SystemVerilog constants.
//   - Use of TL-Verilog "behavioral hierarchy".  (Eg, >xx[X_SIZE-1:0])
//   - That TL-Verilog is not just for pipelines!
//
// --------------------------------------------------------------------


m4_makerchip_module

// -------------------------
// Parameters

// Board size
localparam X_SIZE = 10;  // Note: There's a hardcoded X_SIZE in $display statement.
localparam Y_SIZE = 10;

/* verilator lint_off UNOPTFLAT */  // To silence Verilator warnings.

\TLV



   // -------------------------
   // Design

   |default
      @1
!        $reset = *reset;
      /yy[Y_SIZE-1:0]
         /xx[X_SIZE-1:0]
            @1
               // Cell logic

               // ===========
               // Population count ($cnt) of 3x3 square (with edge logic).
               
               // Sum left + me + right.
               $row_cnt[1:0] = {1'b0, (/xx[(xx + X_SIZE-1) % X_SIZE]>>1$alive & (xx > 0))} +
                               {1'b0, >>1$alive} +
                               {1'b0, (/xx[(xx + 1) % X_SIZE]>>1$alive & (xx < X_SIZE-1))};
               // Sum three $row_cnt's: above + mine + below.
               $cnt[3:0] = {2'b00, (/yy[(yy + Y_SIZE-1) % Y_SIZE]/xx$row_cnt & {2{(yy > 0)}})} +
                           {2'b00, $row_cnt[1:0]} +
                           {2'b00, (/yy[(yy + 1) % Y_SIZE]/xx$row_cnt & {2{(yy < Y_SIZE-1)}})};


               // ===========
               // Init state.
               
               //m4_rand($init_alive, 0, 0, (yy * xx) ^ ((3 * xx) + yy))


               // ===========
               // Am I alive?
               
               $alive = |default$reset ? $init_alive :           // init
                        >>1$alive ? ($cnt >= 3 && $cnt <= 4) :   // stay alive
                                    ($cnt == 3);                 // born






   // -------------------------
   // Embedded testbench
   //
   // Declare success when total live cells was above 25% and remains below 6.25% for 20 cycles.

   // Count live cells through accumulation, into $alive_cnt.
   // Accumulate right-to-left, then bottom-to-top through >yy[0].
   |default
      /tb
         @2
            /yy[Y_SIZE-1:0]
               /xx[X_SIZE-1:0]
                  \SV_plus
                     if (xx < X_SIZE - 1)
                        assign $$right_alive_accum[10:0] = /xx[xx + 1]$horiz_alive_accum;
                     else
                        assign $right_alive_accum[10:0] = 11'b0;
                  $horiz_alive_accum[10:0] = $right_alive_accum + {10'b0, |default/yy/xx$alive};
               \SV_plus
                  if (yy < Y_SIZE -1)
                     assign $$below_alive_accum[21:0] = /yy[yy + 1]$vert_alive_accum;
                  else
                     assign $below_alive_accum[21:0] = 22'b0;
               $vert_alive_accum[21:0] = $below_alive_accum + {11'b0, /xx[0]$horiz_alive_accum};
            $alive_cnt[21:0] = /yy[0]$vert_alive_accum;
            $above_min_start = $alive_cnt > (X_SIZE * Y_SIZE) >> 2;  // 1/4
            $below_max_stop  = $alive_cnt < (X_SIZE * Y_SIZE) >> 4;  // 1/16
            $start_ok = |default$reset ? 1'b0 : (>>1$start_ok || $above_min_start);
            $stop_cnt[7:0] = |default$reset  ? 8'b0 :
                             $below_max_stop ? >>1$stop_cnt + 8'b1 :
                                               8'b0;
            *passed = >>1$start_ok && (($alive_cnt == '0) || (>>1$stop_cnt > 8'd20));

      /print
         // Print
         @2
            \SV_plus
               always_ff @(posedge clk) begin
                  \$display("---------------");
                  for (int y = 0; y < Y_SIZE; y++) begin
                     if (! |default$reset) begin
                        \$display("    \%10b", |default/yy[y]/xx[*]$alive);
                     end
                  end
               end
\SV
endmodule
```

</details>

#### Original screenshots

**Diagram — Conway’s Game of Life diagram.png**

![Conway’s Game of Life diagram.png](Conway%E2%80%99s%20Game%20of%20Life%20diagram.png)

**Waveform — Conway’s Game of Life waveform.png**

![Conway’s Game of Life waveform.png](Conway%E2%80%99s%20Game%20of%20Life%20waveform.png)

#### File verification note

The source and diagram show the replicated hierarchy. The waveform panel is collapsed to clock and reset; cell-by-cell evolution is not visible.

#### Learning outcome

The example shows how behavioral hierarchy enables repeated logic without describing each cell individually.

<a id="experiment-12"></a>

### Experiment 12 – 3D Distance Calculation

#### Aim

Extend a pipelined two-coordinate Pythagorean calculation to three dimensions using behavioral hierarchy.

#### Theory and working principle

Each coordinate is squared in a replicated stage @1. Stage @2 sums the squares and @3 computes the integer square root. Three four-bit unsigned coordinates give a maximum sum of 3×225=675, and the integer square root is at most 25. A genuine three-coordinate version needs /coord[2:0], three squared terms and printing of all coordinates. The included original source is the two-coordinate starter and remains unchanged.

#### Signal description (intended experiment)

| Signal / field | Purpose |
| --- | --- |
| coord value | 4-bit coordinate |
| sq | Replicated squared value |
| cc_sq | Sum of squares |
| cc | Integer distance |

#### Expected behavior / illustrative test cases

The following are **theoretical checks**, not measurements or results obtained from a new simulation.

| Condition / input | Expected output / behavior |
| --- | --- |
| 2, 3, 6 | sqrt(49) = 7 |
| 0, 0, 0 | 0 |
| 15, 15, 15 | floor(sqrt(675)) = 25 |

#### Experiment procedure

1. Open the intended lab's saved Makerchip sandbox and verify the loaded source.
2. Compile and simulate the design. Inspect LOG for compiler warnings and errors.
3. Open DIAGRAM to identify the relevant datapath, stages and feedback.
4. Expand WAVEFORM signals and compare values with the expected behavior.
5. Use the hierarchy tutorial's sqrt32.v dependency and verify all three coordinate instances, their squared values, and integer distance. The original 2D screenshots do not demonstrate the 3D extension.
6. Save the verified source and screenshots.

#### Source code

[3D Distance Calculation.v](3D%20Distance%20Calculation.v)

<details>
<summary>View original TL-Verilog source</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   `include "sqrt32.v";
   m4_makerchip_module
\TLV

   |calc
      
      // DUT
      /coord[1:0]
         @1
            $sq[9:0] = $value[3:0] ** 2;
      @2
         $cc_sq[10:0] = /coord[0]$sq + /coord[1]$sq;
      @3
         $cc[4:0] = sqrt($cc_sq);


      // Print
      @3
         \SV_plus
            always_ff @(posedge clk) begin
               \$display("sqrt((\%2d ^ 2) + (\%2d ^ 2)) = %2d", /coord[0]$value, /coord[1]$value, $cc);
            end

\SV
endmodule
```

</details>

#### Original screenshots

**Diagram — 3D Distance Calculation diagram.png**

![3D Distance Calculation diagram.png](3D%20Distance%20Calculation%20diagram.png)

**Waveform — 3D Distance Calculation waveform.png**

![3D Distance Calculation waveform.png](3D%20Distance%20Calculation%20waveform.png)

#### File verification note

The supplied source and photographs actually show the two-coordinate starter /coord[1:0]. No third coordinate has been added to the original code and a 3D result is not verified.

#### Learning outcome

The intended extension demonstrates scaling replicated hardware and using arithmetic across pipeline stages.


## Makerchip project links

[Original riscv day3 links.md](riscv%20day3%20links.md)

The links document is kept in its original form, including any later-day entries. Project access and privacy settings have not been checked; review before making the repository public.

## Execution procedure

1. Open a saved project or paste the original source into Makerchip.
2. Ensure the TL-Verilog version declaration is the first line.
3. Compile and simulate.
4. Inspect LOG, DIAGRAM and WAVEFORM.
5. Compare actual values with the intended lab's equations and expected behavior. A cycle-count completion flag alone does not prove functionality.
6. If a source or capture does not correspond to the intended lab, verify the correct original sandbox before collecting new evidence.

## Conclusion

The Day 3 files document the workshop's progression toward TL-Verilog datapath and pipeline design. They retain the historical evidence as supplied. No new simulation has been performed while preparing this repository, and mismatched or incomplete captures are not described as verified results.
