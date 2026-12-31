# VSD RISC-V MYTH Workshop — Day 4
## Basic RISC-V CPU Microarchitecture

Day 4 builds the foundation of a 32-bit RISC-V processor using Transaction-Level Verilog (TL-Verilog) in Makerchip. The experiments progress from program counter generation and instruction fetch through instruction formats, immediate extraction, register access, ADD/ADDI execution, branch handling and functional verification.

The central exercise is a small integer processor that executes the workshop's sum-of-natural-numbers program. The design emphasizes how datapath components exchange control and data, how TL-Verilog describes pipeline stages and transaction alignment, and how a simulation can check architectural results.

**Tools:** Makerchip IDE, TL-Verilog, SandPiper, Verilator, the MYTH workshop shell library and GitHub.

**Scope:** An educational RV32I subset at this stage, not a complete RV32I processor. The full ALU, multi-stage hazards, byte/halfword memory access, jump execution and other extensions belong to later labs.

**Archive policy:** Every original source and screenshot filename and byte is retained exactly as uploaded, including spaces, underscores and the original .v extensions. Files are grouped into numbered experiment folders in workshop order. The Windows desktop.ini configuration file is omitted because it is unrelated to the labs. All figures below are the original Makerchip screenshots; no generated or edited screenshots are substituted. The source is TL-Verilog even though its saved extension is .v. Some named snapshots contain later lab logic or duplicate code; preserve these as documentation of the original archive rather than treating screenshots as proofs of an exact source revision.

## Contents

| # | Experiment | Original code |
|---:|---|---|
| 1 | [Next PC](#next-pc) | [next pc.v](01_Next_PC/next%20pc.v) |
| 2 | [Instruction Fetch](#fetch) | [fetch.v](02_Instruction_Fetch/fetch.v) |
| 3 | [Decoder — Instruction Types](#decoder) | [decoder.v](03_Decoder/decoder.v) |
| 4 | [Instruction Immediate Decode](#immediate) | [instruction immediate decode.v](04_Instruction_Immediate_Decode/instruction%20immediate%20decode.v) |
| 5 | [RISC V Instruction Decoder — Field Decode](#risc-v-fields) | [risc v instruction decoder.v](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder.v) |
| 6 | [Instruction Decoder — Individual Instructions](#individual) | [instruction_decoder.v](06_Instruction_Decoder/instruction_decoder.v) |
| 7 | [Register File Read](#rf-read) | [register file read.v](07_Register_File_Read/register%20file%20read.v) |
| 8 | [ALU Operations](#alu) | [alu operations.v](08_ALU_Operations/alu%20operations.v), [alu_operations.v](08_ALU_Operations/alu_operations.v) |
| 9 | [Register File Write](#rf-write) | [register file write.v](09_Register_File_Write/register%20file%20write.v) |
| 10 | [Branch and Testbench](#branch) | [branch and testbench.v](10_Branch_and_Testbench/branch%20and%20testbench.v) |


## Numbered experiment folders

Each folder contains its original code, diagram, waveform and visualization files. The branch lab also contains the original simulation log.

```text
DAY- 4/
├── README.md
├── 01_Next_PC/
├── 02_Instruction_Fetch/
├── 03_Decoder/
├── 04_Instruction_Immediate_Decode/
├── 05_RISC_V_Instruction_Field_Decoder/
├── 06_Instruction_Decoder/
├── 07_Register_File_Read/
├── 08_ALU_Operations/
├── 09_Register_File_Write/
└── 10_Branch_and_Testbench/
```

## Architecture and design methodology

```mermaid
flowchart LR
  PC["PC @0"] --> IM["Instruction memory @1"]
  IM --> DEC["Instruction decode"]
  DEC --> RF["Register file read"]
  DEC --> IMM["Immediate decode"]
  RF --> ALU["ALU and branch comparator"]
  IMM --> ALU
  ALU --> WB["Register write-back"]
  WB --> RF
  ALU -->|Taken branch / target| PC
  PC -->|PC + 4| PC
```

This **conceptual** flowchart is README documentation, not a substitute for the supplied Makerchip screenshots. In the Day 4 design the PC is at @0 and most remaining logic is placed at @1. It is not the fully partitioned Day 5 pipeline. The shell supplies assembler, instruction memory and visualization macros. Pipeline scope is expressed by `|cpu`; stage markers such as `@0` and `@1` describe logical timing. A signal reference with alignment such as `>>1` reads the preceding transaction when used in the same stage.

### Test program

The supplied assembler code initializes registers, adds successive integers and loops while the counter is less than ten. The first loop iteration adds zero; subsequent iterations add one through nine.

| PC (hex) | Instruction | Purpose |
|---|---|---|
| 0x00 | ADD x10, x0, x0 | Initialize return register |
| 0x04 | ADD x14, x10, x0 | Clear accumulated sum |
| 0x08 | ADDI x12, x10, 10 | Set limit |
| 0x0C | ADD x13, x10, x0 | Initialize counter |
| 0x10 | ADD x14, x13, x14 | Add counter to sum |
| 0x14 | ADDI x13, x13, 1 | Increment counter |
| 0x18 | BLT x13, x12, -8 | Repeat if counter < 10 |
| 0x1C | ADD x10, x14, x0 | Copy final sum |

Expected completed result: **45 (0x0000002D)**, with x12=10, x13=10 and x14=45. Early labs only fetch/decode instructions, so they cannot be expected to execute the complete loop.

### General execution procedure

1. Open the corresponding saved Makerchip project link from the lab section (these links were supplied by the student and have not been independently checked). Alternatively open the original code file and paste its contents into a TL-Verilog Makerchip project. Keep the version declaration on the first line.
2. Compile and simulate using the IDE. The imported workshop library must be accessible; preserve its original URL or use a separately documented working copy when troubleshooting.
3. Read the LOG first. Distinguish a nonfatal unused-signal warning from an actual translation or Verilator error.
4. Inspect the DIAGRAM for the required functional blocks and connections. Automatic diagram layout, zoom and selected hierarchy may differ from an older screenshot.
5. Expand the TLV hierarchy in WAVEFORM, align transactions at the appropriate stage and check the signals listed for that experiment.
6. Inspect VIZ for instruction and register state where relevant. Verify the final cycle rather than relying on a reset-cycle frame.
7. Record actual outcomes and save the sandbox before moving to a new version. Preserve the original downloaded code and snapshots as evidence.

### Verification convention

All expected values below are theoretical checks, not new simulation measurements. The original images record previous Makerchip views. No additional simulation was executed while preparing this repository. A cycle-based pass condition such as `*cyc_cnt > 20` or `> 40` indicates run completion, not correctness of arithmetic or decode. Functional verification requires comparisons against expected values and appropriate signal timing.


<a id="next-pc"></a>

## Experiment 01: Next PC

**Aim:** Implement the program counter (PC) and the sequential instruction-address path.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0Ypc6o) (student-provided link).

### Theory

The PC is a 32-bit byte address. Each instruction in this workshop is 32 bits (four bytes), so the next sequential PC is the current PC plus four. A reset-controlled multiplexer selects address zero after reset, otherwise the incremented address from the preceding transaction. TL-Verilog alignment notation describes transaction timing: at the same stage, `>>1` refers to the preceding cycle.

### Working principle

At @0, the reset is connected to the test harness and the PC feedback path is established. The PC travels to @1, where the saved source also connects instruction memory and classifies instruction types. Those additional blocks are later steps of the workshop, not prerequisites for understanding the PC.

### Key signals

| Signal | Function |
|---|---|
| `$reset` | Reset from the harness |
| `$pc[31:0]` | Current byte address |
| `$inc_pc[31:0]` | Sequential next address |

### Original source code

- [next pc.v](01_Next_PC/next%20pc.v)

> **Archive verification note:** This source includes fetch and six instruction-type flags as well as the PC. The images remain under their original Next PC names; they may show different saved stages.


<details>
<summary>View original code: next pc.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..9
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)
   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      //m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![next pc diagram.png](01_Next_PC/next%20pc%20diagram.png)

Original file: [next pc diagram.png](01_Next_PC/next%20pc%20diagram.png)


#### Waveform

![next pc waveform.png](01_Next_PC/next%20pc%20waveform.png)

Original file: [next pc waveform.png](01_Next_PC/next%20pc%20waveform.png)


#### Visualization

![next pc viz.png](01_Next_PC/next%20pc%20viz.png)

Original file: [next pc viz.png](01_Next_PC/next%20pc%20viz.png)


### Expected waveform and verification

After the previous-cycle reset becomes active, the PC is expected to start at zero, then advance 0, 4, 8, 12, 16, 20, 24, 28. Compare `$inc_pc` against `$pc + 4` in the same transaction. In an uninterrupted run the PC keeps incrementing; a small instruction memory can repeat its low-bit indices.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Implement the program counter (PC) and the sequential instruction-address path. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="fetch"></a>

## Experiment 02: Instruction Fetch

**Aim:** Connect the program counter to instruction memory and obtain the 32-bit instruction.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-05ncWo) (student-provided link).

### Theory

Instruction memory is indexed by words, whereas the PC addresses bytes. For eight entries the index uses PC bits [4:2]; the low two bits are dropped because instructions occupy four bytes. The macro M4_IMEM_INDEX_CNT derives the required address width from the instruction count. The read-enable signal qualifies the memory read during normal operation.

### Working principle

The instruction memory macro is enabled at @1. The PC from @0 supplies the address. The output of the read port is assigned to the fetched instruction. Decoding is then able to inspect the instruction fields without knowing how the instruction memory was constructed.

### Key signals

| Signal | Function |
|---|---|
| `$imem_rd_en` | Read enable |
| `$imem_rd_addr` | Instruction word index |
| `$imem_rd_data[31:0]` | Instruction read from memory |
| `$instr[31:0]` | Fetched instruction |

### Original source code

- [fetch.v](02_Instruction_Fetch/fetch.v)

> **Archive verification note:** The archived fetch.v includes instruction type and immediate decode in addition to fetch. The diagram and VIZ are not assumed to be exact recompilations of this file.


<details>
<summary>View original code: fetch.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..9
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)
   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      //m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![fetch diagram.png](02_Instruction_Fetch/fetch%20diagram.png)

Original file: [fetch diagram.png](02_Instruction_Fetch/fetch%20diagram.png)


#### Waveform

![fetch waveform.png](02_Instruction_Fetch/fetch%20waveform.png)

Original file: [fetch waveform.png](02_Instruction_Fetch/fetch%20waveform.png)


#### Visualization

![fetch viz.png](02_Instruction_Fetch/fetch%20viz.png)

Original file: [fetch viz.png](02_Instruction_Fetch/fetch%20viz.png)


### Expected waveform and verification

For PC values 0, 4, 8 and 12, expect word indices 0, 1, 2 and 3. Check that the instruction changes to the corresponding encoded program word and that reads are disabled during reset. Compare the instruction against the assembler program rather than relying on the diagram alone.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Connect the program counter to instruction memory and obtain the 32-bit instruction. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="decoder"></a>

## Experiment 03: Decoder — Instruction Types

**Aim:** Classify instructions into R, I, S, B, U and J formats.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-088cwk) (student-provided link).

### Theory

The seven-bit opcode occupies instruction bits [6:0]. The workshop uses bits [6:2] to distinguish major opcode groups, assuming ordinary 32-bit instructions with low bits 11. Wildcard equality (==?) treats x on the right-hand side as a don’t-care. The six format flags help later logic decide which instruction fields and immediate layout are relevant.

### Working principle

The instruction returned by IMEM is decoded at @1 using comparisons. Flags are combinational functions of that stage’s instruction. R-type identifies register operations; I-type includes immediate arithmetic and loads; S-type selects stores; B-type selects conditional branches; U-type selects upper-immediate operations; J-type selects JAL.

### Key signals

| Signal | Function |
|---|---|
| `$instr[6:2]` | Five-bit major opcode |
| `$is_r_instr / $is_i_instr` | Register or immediate format |
| `$is_s_instr / $is_b_instr` | Store or branch format |
| `$is_u_instr / $is_j_instr` | Upper immediate or jump format |

### Original source code

- [decoder.v](03_Decoder/decoder.v)

> **Archive verification note:** The saved decoder.v already includes immediate and register-field decoding. It is byte-identical to branch and testbench.v and risc v instruction decoder.v, as supplied.


<details>
<summary>View original code: decoder.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..9
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)
   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
         // Instruction Field Validity
         $rs1_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $rs2_valid = $is_r_instr || $is_s_instr || $is_b_instr;
         $rd_valid = $is_r_instr || $is_i_instr || $is_u_instr || $is_j_instr;
         $funct3_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $funct7_valid = $is_r_instr;

         // Opcode
         $opcode[6:0] = $instr[6:0];

         // Source Register 1
         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         // Source Register 2
         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         // Destination Register
         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         // Function 3
         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         // Function 7
         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      //m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![decoder diagram.png](03_Decoder/decoder%20diagram.png)

Original file: [decoder diagram.png](03_Decoder/decoder%20diagram.png)


#### Waveform

![decoder waveform.png](03_Decoder/decoder%20waveform.png)

Original file: [decoder waveform.png](03_Decoder/decoder%20waveform.png)


#### Visualization

![decoder viz.png](03_Decoder/decoder%20viz.png)

Original file: [decoder viz.png](03_Decoder/decoder%20viz.png)


### Expected waveform and verification

Check ADD (opcode 0x33) for R=1, ADDI (0x13) for I=1 and BLT (0x63) for B=1. The other format flags should be zero for each of these encodings. The workshop masks are a teaching decoder and are not a comprehensive legality check for every RISC-V encoding.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Classify instructions into R, I, S, B, U and J formats. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="immediate"></a>

## Experiment 04: Instruction Immediate Decode

**Aim:** Extract and sign-extend the immediate operand for each relevant instruction format.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-096cYj) (student-provided link).

### Theory

RISC-V distributes immediate fields differently depending on the instruction format. Sign extension replicates instruction bit 31 to fill the upper bits for I, S, B and J formats. Branch and jump offsets have an implicit zero low bit; U-type places its encoded twenty-bit value in the upper twenty bits with twelve lower zeros. The original source uses a multiplexer to select the appropriate 32-bit immediate, defaulting to zero.

### Working principle

Type flags select the appropriate concatenation at @1. For immediate arithmetic the output becomes an ALU input; for branches it will later be added to the current PC. Concatenation order matters because B- and J-type immediate bits are not stored in numeric order in the instruction.

### Key signals

| Signal | Function |
|---|---|
| `$imm[31:0]` | Reconstructed immediate |
| `$instr[31]` | Sign bit |
| `$is_i_instr / $is_s_instr / $is_b_instr` | Immediate selection conditions |
| `$is_u_instr / $is_j_instr` | Upper immediate and jump selection |

### Original source code

- [instruction immediate decode.v](04_Instruction_Immediate_Decode/instruction%20immediate%20decode.v)

> **Archive verification note:** The archived source already contains field extraction and the eight individual instruction decode flags. The original filenames are deliberately retained even where diagram and waveform snapshots reflect different revisions.


<details>
<summary>View original code: instruction immediate decode.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..10
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
         // Instruction Field Validity
         $rs1_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $rs2_valid = $is_r_instr || $is_s_instr || $is_b_instr;
         $rd_valid = $is_r_instr || $is_i_instr || $is_u_instr || $is_j_instr;
         $funct3_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $funct7_valid = $is_r_instr;

         // Opcode
         $opcode[6:0] = $instr[6:0];

         // Source Register 1
         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         // Source Register 2
         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         // Destination Register
         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         // Function 3
         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         // Function 7
         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];
                  // Instruction Decode
         $dec_bits[10:0] = {$funct7[5], $funct3, $opcode};

         // Branch Instructions
         $is_beq  = $dec_bits ==? 11'bx_000_1100011;
         $is_bne  = $dec_bits ==? 11'bx_001_1100011;
         $is_blt  = $dec_bits ==? 11'bx_100_1100011;
         $is_bge  = $dec_bits ==? 11'bx_101_1100011;
         $is_bltu = $dec_bits ==? 11'bx_110_1100011;
         $is_bgeu = $dec_bits ==? 11'bx_111_1100011;

         // Arithmetic Instructions
         $is_addi = $dec_bits ==? 11'bx_000_0010011;
         $is_add  = $dec_bits ==? 11'b0_000_0110011;

         // Suppress unused signal warnings
         `BOGUS_USE($is_beq $is_bne $is_blt $is_bge $is_bltu $is_bgeu $is_addi $is_add)
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      //m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![instruction immediate decode diagram.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode%20diagram.png)

Original file: [instruction immediate decode diagram.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode%20diagram.png)


#### Waveform

![instruction immediate decode_waveform.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode_waveform.png)

Original file: [instruction immediate decode_waveform.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode_waveform.png)


#### Visualization

![instruction immediate decode viz.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode%20viz.png)

Original file: [instruction immediate decode viz.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode%20viz.png)


### Expected waveform and verification

ADDI with immediate 10 should yield 0x0000000A; ADDI with immediate 1 yields 0x00000001. The supplied BLT loop offset of -8 yields 0xFFFFFFF8. ADD has no immediate and the saved MUX defaults to zero.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Extract and sign-extend the immediate operand for each relevant instruction format. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="risc-v-fields"></a>

## Experiment 05: RISC V Instruction Decoder — Field Decode

**Aim:** Extract register indices, function fields and opcode, with explicit field validity.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0qRc7x) (student-provided link).

### Theory

The fixed bit positions for register and function fields are reused across RISC-V formats, but their meaning depends on the format. For example, an I-type operand contains an immediate where an R-type instruction holds rs2. TL-Verilog when conditions, written with ?, indicate when a signal is meaningful. An invalid field need not be zero.

### Working principle

At @1, the logic builds validity flags from the format decoder and assigns each extracted field inside its when condition. The unconditional opcode identifies the major instruction category. Later instruction decode, register read and write modules can use these fields and their validity flags.

### Key signals

| Signal | Function |
|---|---|
| `$opcode[6:0]` | Instruction bits [6:0] |
| `$rd[4:0]` | Instruction bits [11:7] |
| `$funct3[2:0]` | Instruction bits [14:12] |
| `$rs1[4:0]` | Instruction bits [19:15] |
| `$rs2[4:0]` | Instruction bits [24:20] |
| `$funct7[6:0]` | Instruction bits [31:25] |

### Original source code

- [risc v instruction decoder.v](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder.v)

> **Archive verification note:** This source implements field decoding, not individual operation decoding or branch execution. It is byte-identical to decoder.v and branch and testbench.v.


<details>
<summary>View original code: risc v instruction decoder.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..9
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)
   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
         // Instruction Field Validity
         $rs1_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $rs2_valid = $is_r_instr || $is_s_instr || $is_b_instr;
         $rd_valid = $is_r_instr || $is_i_instr || $is_u_instr || $is_j_instr;
         $funct3_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $funct7_valid = $is_r_instr;

         // Opcode
         $opcode[6:0] = $instr[6:0];

         // Source Register 1
         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         // Source Register 2
         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         // Destination Register
         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         // Function 3
         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         // Function 7
         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      //m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![risc v instruction decoder diagram .png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20diagram%20.png)

Original file: [risc v instruction decoder diagram .png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20diagram%20.png)


#### Waveform

![risc v instruction decoder waveform.png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20waveform.png)

Original file: [risc v instruction decoder waveform.png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20waveform.png)


#### Visualization

![risc v instruction decoder viz.png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20viz.png)

Original file: [risc v instruction decoder viz.png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20viz.png)


### Expected waveform and verification

For ADD x10, x14, x0 (0x00070533), expect rs1=14, rs2=0, rd=10, funct3=0, funct7=0 and opcode=0x33. For ADDI, rs2_valid should be zero. For BLT, rd_valid should be zero.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Extract register indices, function fields and opcode, with explicit field validity. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="individual"></a>

## Experiment 06: Instruction Decoder — Individual Instructions

**Aim:** Identify ADD, ADDI and six conditional branch instructions from opcode and function bits.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0gYcY1) (student-provided link).

### Theory

The workshop forms an eleven-bit decode key from funct7[5] (instruction bit 30), funct3 and opcode. The opcode identifies the major operation group; funct3 distinguishes branch conditions and arithmetic functions. Wildcard comparisons allow branch and immediate instructions to ignore bit 30 where it is not relevant. Exact full funct7 checking would be needed for strict legality checking beyond this simplified decoder.

### Working principle

The instruction decode flags drive later execution selection. ADD and ADDI use the same arithmetic operation but take different second operands. Branch flags identify the comparison to perform when source values are available. Decode itself must not be confused with executing an instruction.

### Key signals

| Signal | Function |
|---|---|
| `$dec_bits[10:0]` | Concatenated decode key |
| `$is_add / $is_addi` | Arithmetic selection |
| `$is_beq / $is_bne` | Equality branch selection |
| `$is_blt / $is_bge` | Signed branch selection |
| `$is_bltu / $is_bgeu` | Unsigned branch selection |

### Original source code

- [instruction_decoder.v](06_Instruction_Decoder/instruction_decoder.v)

> **Archive verification note:** The archived instruction_decoder.v also includes register read and the ADD/ADDI ALU, but not explicit register write-back or branch PC redirection.


<details>
<summary>View original code: instruction_decoder.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..10
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
         // Instruction Field Validity
         $rs1_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $rs2_valid = $is_r_instr || $is_s_instr || $is_b_instr;
         $rd_valid = $is_r_instr || $is_i_instr || $is_u_instr || $is_j_instr;
         $funct3_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $funct7_valid = $is_r_instr;

         // Opcode
         $opcode[6:0] = $instr[6:0];

         // Source Register 1
         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         // Source Register 2
         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         // Destination Register
         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         // Function 3
         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         // Function 7
         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];
                  // Instruction Decode
         $dec_bits[10:0] = {$funct7[5], $funct3, $opcode};

         // Branch Instructions
         $is_beq  = $dec_bits ==? 11'bx_000_1100011;
         $is_bne  = $dec_bits ==? 11'bx_001_1100011;
         $is_blt  = $dec_bits ==? 11'bx_100_1100011;
         $is_bge  = $dec_bits ==? 11'bx_101_1100011;
         $is_bltu = $dec_bits ==? 11'bx_110_1100011;
         $is_bgeu = $dec_bits ==? 11'bx_111_1100011;

         // Arithmetic Instructions
         $is_addi = $dec_bits ==? 11'bx_000_0010011;
         $is_add  = $dec_bits ==? 11'b0_000_0110011;

         // Suppress unused signal warnings
         `BOGUS_USE($is_beq $is_bne $is_blt $is_bge $is_bltu $is_bgeu $is_addi $is_add)
                  // Register File Read

         $rf_rd_en1 = $rs1_valid;
         $rf_rd_index1[4:0] = $rs1[4:0];

         $rf_rd_en2 = $rs2_valid;
         $rf_rd_index2[4:0] = $rs2[4:0];

         // Source Register Values

         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;
         // ALU Operations
         $result[31:0] =
            $is_addi ? $src1_value + $imm :
            $is_add  ? $src1_value + $src2_value :
                       32'bx;
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![instruction_decoder diagram.png](06_Instruction_Decoder/instruction_decoder%20diagram.png)

Original file: [instruction_decoder diagram.png](06_Instruction_Decoder/instruction_decoder%20diagram.png)


#### Waveform

![instruction decoder waveform.png](06_Instruction_Decoder/instruction%20decoder%20waveform.png)

Original file: [instruction decoder waveform.png](06_Instruction_Decoder/instruction%20decoder%20waveform.png)


#### Visualization

![instruction_decoder_viz.png](06_Instruction_Decoder/instruction_decoder_viz.png)

Original file: [instruction_decoder_viz.png](06_Instruction_Decoder/instruction_decoder_viz.png)


### Expected waveform and verification

Check ADD at opcode 0x33 and funct3=000, ADDI at opcode 0x13 and funct3=000, and BLT at opcode 0x63 and funct3=100. Ensure only the appropriate operation flag asserts for the program’s supported instructions.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Identify ADD, ADDI and six conditional branch instructions from opcode and function bits. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="rf-read"></a>

## Experiment 07: Register File Read

**Aim:** Read up to two 32-bit source operands from the 32-entry register file.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0jQcyz) (student-provided link).

### Theory

RV32I provides 32 architectural registers, each 32 bits wide. x0 is hardwired to zero. A five-bit index selects one of 32 entries. Register read enables indicate whether the corresponding source register exists in the decoded format. The workshop library encapsulates the storage and read ports so the CPU logic can focus on connecting them.

### Working principle

The decoded rs1 and rs2 indices are connected to the two read ports at @1. The returned data is assigned to source operand signals. R-type arithmetic and branches require both operands; immediate arithmetic generally uses only rs1. The register-file macro takes the read and write stage as arguments.

### Key signals

| Signal | Function |
|---|---|
| `$rs1 / $rs2` | Source register indices |
| `$rf_rd_en1 / $rf_rd_en2` | Read qualifiers |
| `$rf_rd_index1 / $rf_rd_index2` | Five-bit read addresses |
| `$rf_rd_data1 / $rf_rd_data2` | Register data |
| `$src1_value / $src2_value` | ALU input operands |

### Original source code

- [register file read.v](07_Register_File_Read/register%20file%20read.v)

> **Archive verification note:** The archived read source already includes ALU, write-back, branch redirection and a result-based testbench. It is byte-identical to register file write.v. Its screenshots are kept under their original read names.


<details>
<summary>View original code: register file read.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..10
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         $reset = *reset;

         // Program Counter
         // Program Counter with Branch Support
         $pc[31:0] =
            >>1$reset    ? 32'b0 :
            >>1$taken_br ? >>1$br_tgt_pc :
                           >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
         // Instruction Field Validity
         $rs1_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $rs2_valid = $is_r_instr || $is_s_instr || $is_b_instr;
         $rd_valid = $is_r_instr || $is_i_instr || $is_u_instr || $is_j_instr;
         $funct3_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $funct7_valid = $is_r_instr;

         // Opcode
         $opcode[6:0] = $instr[6:0];

         // Source Register 1
         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         // Source Register 2
         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         // Destination Register
         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         // Function 3
         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         // Function 7
         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];
                  // Instruction Decode
         $dec_bits[10:0] = {$funct7[5], $funct3, $opcode};

         // Branch Instructions
         $is_beq  = $dec_bits ==? 11'bx_000_1100011;
         $is_bne  = $dec_bits ==? 11'bx_001_1100011;
         $is_blt  = $dec_bits ==? 11'bx_100_1100011;
         $is_bge  = $dec_bits ==? 11'bx_101_1100011;
         $is_bltu = $dec_bits ==? 11'bx_110_1100011;
         $is_bgeu = $dec_bits ==? 11'bx_111_1100011;

         // Arithmetic Instructions
         $is_addi = $dec_bits ==? 11'bx_000_0010011;
         $is_add  = $dec_bits ==? 11'b0_000_0110011;

         // Suppress unused signal warnings
         `BOGUS_USE($is_beq $is_bne $is_blt $is_bge $is_bltu $is_bgeu $is_addi $is_add)
                  // Register File Read

         $rf_rd_en1 = $rs1_valid;
         $rf_rd_index1[4:0] = $rs1[4:0];

         $rf_rd_en2 = $rs2_valid;
         $rf_rd_index2[4:0] = $rs2[4:0];

         // Source Register Values

         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;
         // ALU Operations
         $result[31:0] =
            $is_addi ? $src1_value + $imm :
            $is_add  ? $src1_value + $src2_value :
                       32'bx;
         // Register File Write
         $rf_wr_en = $rd_valid && ($rd != 5'd0) && !$reset &&
                     ($is_add || $is_addi);
         $rf_wr_index[4:0] = $rd;
         $rf_wr_data[31:0] = $result;
         // Branch Instructions
         $taken_br =
            $is_beq  ? ($src1_value == $src2_value) :
            $is_bne  ? ($src1_value != $src2_value) :
            $is_blt  ? (($src1_value < $src2_value) ^
                        ($src1_value[31] != $src2_value[31])) :
            $is_bge  ? (($src1_value >= $src2_value) ^
                        ($src1_value[31] != $src2_value[31])) :
            $is_bltu ? ($src1_value < $src2_value) :
            $is_bgeu ? ($src1_value >= $src2_value) :
                       1'b0;
         // Branch Target PC
         $br_tgt_pc[31:0] = $pc + $imm;

         // Testbench
         *passed = |cpu/xreg[10]>>5$value == 32'd45;
   |cpu
      m4+imem(@1)    // Args: (read stage)
      m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![register file read diagram.png](07_Register_File_Read/register%20file%20read%20diagram.png)

Original file: [register file read diagram.png](07_Register_File_Read/register%20file%20read%20diagram.png)


#### Waveform

![register file read waveform.png](07_Register_File_Read/register%20file%20read%20waveform.png)

Original file: [register file read waveform.png](07_Register_File_Read/register%20file%20read%20waveform.png)


#### Visualization

![register file read viz.png](07_Register_File_Read/register%20file%20read%20viz.png)

Original file: [register file read viz.png](07_Register_File_Read/register%20file%20read%20viz.png)


### Expected waveform and verification

For a transaction reading x13 and x14, confirm the read indices match 13 and 14 and that both read enables are active. Compare data with current register contents at the aligned cycle; do not assume index equals value after writes. The workshop register file may initialize nonzero registers to their indices on reset.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Read up to two 32-bit source operands from the 32-entry register file. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="alu"></a>

## Experiment 08: ALU Operations

**Aim:** Perform integer addition for register and immediate instructions.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0VpcPm) (student-provided link).

### Theory

The ALU accepts source register data and selects a second operand based on the decoded operation. ADD adds rs1 and rs2; ADDI adds rs1 and the sign-extended immediate. Arithmetic is 32-bit modulo 2^32. Other operations return an unspecified result in this introductory implementation, so unsupported operations should not be allowed to write back a meaningful result.

### Working principle

At @1, the ALU uses the source values obtained from the read ports and the decoded immediate. A conditional expression selects the correct sum and assigns it to result. Register write-back, when enabled, stores this output into the destination register. The workshop later expands this ALU to other operations.

### Key signals

| Signal | Function |
|---|---|
| `$is_add / $is_addi` | ALU control flags |
| `$src1_value` | First operand |
| `$src2_value` | Register second operand |
| `$imm` | Immediate second operand |
| `$result[31:0]` | Output sum |

### Original source code

- [alu operations.v](08_ALU_Operations/alu%20operations.v)
- [alu_operations.v](08_ALU_Operations/alu_operations.v)

> **Archive verification note:** There are two distinct original ALU source filenames. alu operations.v contains only PC and fetch; alu_operations.v contains ADD/ADDI execution and register write-back. Both are preserved and listed individually. The latter does not yet implement branch execution.


<details>
<summary>View original code: alu operations.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..9
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)
   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Memory Read Enable
         $imem_rd_en = !$reset;

         // Instruction Memory Read Address
         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         // Fetch Instruction
         $instr[31:0] = $imem_rd_data;
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      //m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


<details>
<summary>View original code: alu_operations.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..10
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
         // Instruction Field Validity
         $rs1_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $rs2_valid = $is_r_instr || $is_s_instr || $is_b_instr;
         $rd_valid = $is_r_instr || $is_i_instr || $is_u_instr || $is_j_instr;
         $funct3_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $funct7_valid = $is_r_instr;

         // Opcode
         $opcode[6:0] = $instr[6:0];

         // Source Register 1
         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         // Source Register 2
         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         // Destination Register
         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         // Function 3
         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         // Function 7
         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];
                  // Instruction Decode
         $dec_bits[10:0] = {$funct7[5], $funct3, $opcode};

         // Branch Instructions
         $is_beq  = $dec_bits ==? 11'bx_000_1100011;
         $is_bne  = $dec_bits ==? 11'bx_001_1100011;
         $is_blt  = $dec_bits ==? 11'bx_100_1100011;
         $is_bge  = $dec_bits ==? 11'bx_101_1100011;
         $is_bltu = $dec_bits ==? 11'bx_110_1100011;
         $is_bgeu = $dec_bits ==? 11'bx_111_1100011;

         // Arithmetic Instructions
         $is_addi = $dec_bits ==? 11'bx_000_0010011;
         $is_add  = $dec_bits ==? 11'b0_000_0110011;

         // Suppress unused signal warnings
         `BOGUS_USE($is_beq $is_bne $is_blt $is_bge $is_bltu $is_bgeu $is_addi $is_add)
                  // Register File Read

         $rf_rd_en1 = $rs1_valid;
         $rf_rd_index1[4:0] = $rs1[4:0];

         $rf_rd_en2 = $rs2_valid;
         $rf_rd_index2[4:0] = $rs2[4:0];

         // Source Register Values

         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;
         // ALU Operations
         $result[31:0] =
            $is_addi ? $src1_value + $imm :
            $is_add  ? $src1_value + $src2_value :
                       32'bx;
         // Register File Write
         $rf_wr_en = $rd_valid && ($rd != 5'd0) && !$reset;
         $rf_wr_index[4:0] = $rd;
         $rf_wr_data[31:0] = $result;
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![alu_operations diagram.png](08_ALU_Operations/alu_operations%20diagram.png)

Original file: [alu_operations diagram.png](08_ALU_Operations/alu_operations%20diagram.png)


#### Waveform

![alu_operations waveform.png](08_ALU_Operations/alu_operations%20waveform.png)

Original file: [alu_operations waveform.png](08_ALU_Operations/alu_operations%20waveform.png)


#### Visualization

![alu operations viz.png](08_ALU_Operations/alu%20operations%20viz.png)

Original file: [alu operations viz.png](08_ALU_Operations/alu%20operations%20viz.png)


### Expected waveform and verification

For ADD with operands 5 and 3 expect 8; for ADDI with rs1=5 and imm=10 expect 15. Inspect `$result` only when the corresponding decode flag is asserted. An unknown result on an unsupported opcode is not evidence of failing addition.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Perform integer addition for register and immediate instructions. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="rf-write"></a>

## Experiment 09: Register File Write

**Aim:** Write supported ALU results into the selected architectural destination register.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0lQczx) (student-provided link).

### Theory

Register write-back is the state-changing step of arithmetic execution. A write-enable signal qualifies the transaction; a five-bit destination index selects the register; the 32-bit write-data signal contains the result. Register x0 must always remain zero. Branch and store instructions have no architectural destination register and must not trigger normal register write-back.

### Working principle

In the saved design, the write enable checks rd validity, nonzero destination, reset and supported ADD/ADDI operation. The result travels directly to the register write data port. The register file macro uses @1 for both read and write; the supplied library handles storage across cycles. This lab precedes the explicitly partitioned pipeline studied on Day 5.

### Key signals

| Signal | Function |
|---|---|
| `$rd_valid` | Destination field is meaningful |
| `$rd[4:0]` | Destination register |
| `$rf_wr_en` | Write enable |
| `$rf_wr_index[4:0]` | Register write address |
| `$rf_wr_data[31:0]` | Value to store |

### Original source code

- [register file write.v](09_Register_File_Write/register%20file%20write.v)

> **Archive verification note:** The original file includes branch execution and the x10 result test as well. It is identical to register file read.v.


<details>
<summary>View original code: register file write.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..10
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         $reset = *reset;

         // Program Counter
         // Program Counter with Branch Support
         $pc[31:0] =
            >>1$reset    ? 32'b0 :
            >>1$taken_br ? >>1$br_tgt_pc :
                           >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
         // Instruction Field Validity
         $rs1_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $rs2_valid = $is_r_instr || $is_s_instr || $is_b_instr;
         $rd_valid = $is_r_instr || $is_i_instr || $is_u_instr || $is_j_instr;
         $funct3_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $funct7_valid = $is_r_instr;

         // Opcode
         $opcode[6:0] = $instr[6:0];

         // Source Register 1
         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         // Source Register 2
         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         // Destination Register
         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         // Function 3
         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         // Function 7
         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];
                  // Instruction Decode
         $dec_bits[10:0] = {$funct7[5], $funct3, $opcode};

         // Branch Instructions
         $is_beq  = $dec_bits ==? 11'bx_000_1100011;
         $is_bne  = $dec_bits ==? 11'bx_001_1100011;
         $is_blt  = $dec_bits ==? 11'bx_100_1100011;
         $is_bge  = $dec_bits ==? 11'bx_101_1100011;
         $is_bltu = $dec_bits ==? 11'bx_110_1100011;
         $is_bgeu = $dec_bits ==? 11'bx_111_1100011;

         // Arithmetic Instructions
         $is_addi = $dec_bits ==? 11'bx_000_0010011;
         $is_add  = $dec_bits ==? 11'b0_000_0110011;

         // Suppress unused signal warnings
         `BOGUS_USE($is_beq $is_bne $is_blt $is_bge $is_bltu $is_bgeu $is_addi $is_add)
                  // Register File Read

         $rf_rd_en1 = $rs1_valid;
         $rf_rd_index1[4:0] = $rs1[4:0];

         $rf_rd_en2 = $rs2_valid;
         $rf_rd_index2[4:0] = $rs2[4:0];

         // Source Register Values

         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;
         // ALU Operations
         $result[31:0] =
            $is_addi ? $src1_value + $imm :
            $is_add  ? $src1_value + $src2_value :
                       32'bx;
         // Register File Write
         $rf_wr_en = $rd_valid && ($rd != 5'd0) && !$reset &&
                     ($is_add || $is_addi);
         $rf_wr_index[4:0] = $rd;
         $rf_wr_data[31:0] = $result;
         // Branch Instructions
         $taken_br =
            $is_beq  ? ($src1_value == $src2_value) :
            $is_bne  ? ($src1_value != $src2_value) :
            $is_blt  ? (($src1_value < $src2_value) ^
                        ($src1_value[31] != $src2_value[31])) :
            $is_bge  ? (($src1_value >= $src2_value) ^
                        ($src1_value[31] != $src2_value[31])) :
            $is_bltu ? ($src1_value < $src2_value) :
            $is_bgeu ? ($src1_value >= $src2_value) :
                       1'b0;
         // Branch Target PC
         $br_tgt_pc[31:0] = $pc + $imm;

         // Testbench
         *passed = |cpu/xreg[10]>>5$value == 32'd45;
   |cpu
      m4+imem(@1)    // Args: (read stage)
      m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![register file write diagram.png](09_Register_File_Write/register%20file%20write%20diagram.png)

Original file: [register file write diagram.png](09_Register_File_Write/register%20file%20write%20diagram.png)


#### Waveform

![register file write waveform.png](09_Register_File_Write/register%20file%20write%20waveform.png)

Original file: [register file write waveform.png](09_Register_File_Write/register%20file%20write%20waveform.png)


#### Visualization

![register file write viz.png](09_Register_File_Write/register%20file%20write%20viz.png)

Original file: [register file write viz.png](09_Register_File_Write/register%20file%20write%20viz.png)


### Expected waveform and verification

When a supported ADD or ADDI targets a nonzero rd outside reset, check write enable and data. Confirm x0 remains zero even if rd is encoded as zero. For BLT, confirm no register write occurs. Check the updated register at the appropriate following cycle.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Write supported ALU results into the selected architectural destination register. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---

<a id="branch"></a>

## Experiment 10: Branch and Testbench

**Aim:** Complete conditional branch control and verify the sum-of-natural-numbers program.

**Makerchip project:** [Open saved project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0nQc6N) (student-provided link).

### Theory

Branches compare two registers and choose between sequential execution and a target address. BEQ and BNE compare equality; BLT and BGE compare signed values; BLTU and BGEU compare unsigned values. For signed comparisons without casting, the sign bits can be used to correct an unsigned comparison when signs differ. The target is the current PC plus the sign-extended B-type immediate, not PC+4 plus the offset.

### Working principle

The intended Day 4 branch implementation computes taken_br and br_tgt_pc at @1 and feeds them back to the PC MUX at @0. The loop returns to the accumulating ADD instruction while the counter is below ten. The functional testbench should examine x10 after write-back and assert passed only when it equals 45. The original register file read.v and register file write.v include these equations.

### Key signals

| Signal | Function |
|---|---|
| `$taken_br` | Selected branch condition result |
| `$br_tgt_pc[31:0]` | PC + signed immediate |
| `$pc` | Chosen next instruction address |
| `$rf_wr_en` | Register write qualification |
| `*passed` | Simulation pass indication |

### Original source code

- [branch and testbench.v](10_Branch_and_Testbench/branch%20and%20testbench.v)

> **Archive verification note:** Important: branch and testbench.v itself is byte-identical to decoder.v and ends at field decode with a cycle-count test. It does not contain branch execution or a result test. The branch diagram and VIZ visibly include branch logic and the result-based check, and the supplied register file read.v and register file write.v contain that later implementation. All files and images remain in their original name groups.


<details>
<summary>View original code: branch and testbench.v</summary>

```verilog
\m4_TLV_version 1d: tl-x.org
\SV
   // This code can be found in: https://github.com/stevehoover/RISC-V_MYTH_Workshop
   
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module   // (Expanded in Nav-TLV pane.)
\TLV

   // /====================\
   // | Sum 1 to 9 Program |
   // \====================/
   //
   // Program for MYTH Workshop to test RV32I
   // Add 1,2,3,...,9 (in that order).
   //
   // Regs:
   //  r10 (a0): In: 0, Out: final sum
   //  r12 (a2): 10
   //  r13 (a3): 1..9
   //  r14 (a4): Sum
   // 
   // External to function:
   m4_asm(ADD, r10, r0, r0)             // Initialize r10 (a0) to 0.
   // Function:
   m4_asm(ADD, r14, r10, r0)            // Initialize sum register a4 with 0x0
   m4_asm(ADDI, r12, r10, 1010)         // Store count of 10 in register a2.
   m4_asm(ADD, r13, r10, r0)            // Initialize intermediate sum register a3 with 0
   // Loop:
   m4_asm(ADD, r14, r13, r14)           // Incremental addition
   m4_asm(ADDI, r13, r13, 1)            // Increment intermediate register by 1
   m4_asm(BLT, r13, r12, 1111111111000) // If a3 is less than a2, branch to label named <loop>
   m4_asm(ADD, r10, r14, r0)            // Store final result to register a0 so that it can be read by main program
   
   // Optional:
   // m4_asm(JAL, r7, 00000000000000000000) // Done. Jump to itself (infinite loop). (Up to 20-bit signed immediate plus implicit 0 bit (unlike JALR) provides byte address; last immediate bit should also be 0)
   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)
   |cpu
      @0
         $reset = *reset;

         // Program Counter
         $pc[31:0] = >>1$reset ? 32'b0 : >>1$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // Instruction Types Decode

         // I-Type Instruction
         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction
         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction
         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction
         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // Instruction Immediate Decode
         $imm[31:0] =
            $is_i_instr ? {{21{$instr[31]}},
                           $instr[30:20]} :

            $is_s_instr ? {{21{$instr[31]}},
                           $instr[30:25],
                           $instr[11:7]} :

            $is_b_instr ? {{20{$instr[31]}},
                           $instr[7],
                           $instr[30:25],
                           $instr[11:8],
                           1'b0} :

            $is_u_instr ? {$instr[31:12],
                           12'b0} :

            $is_j_instr ? {{12{$instr[31]}},
                           $instr[19:12],
                           $instr[20],
                           $instr[30:21],
                           1'b0} :

            32'b0;
         // Instruction Field Validity
         $rs1_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $rs2_valid = $is_r_instr || $is_s_instr || $is_b_instr;
         $rd_valid = $is_r_instr || $is_i_instr || $is_u_instr || $is_j_instr;
         $funct3_valid = $is_r_instr || $is_i_instr || $is_s_instr || $is_b_instr;
         $funct7_valid = $is_r_instr;

         // Opcode
         $opcode[6:0] = $instr[6:0];

         // Source Register 1
         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         // Source Register 2
         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         // Destination Register
         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         // Function 3
         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         // Function 7
         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];
   *passed = *cyc_cnt > 20;
   *failed = 1'b0;
   
   // Macro instantiations for:
   //  o instruction memory
   //  o register file
   //  o data memory
   //  o CPU visualization
   |cpu
      m4+imem(@1)    // Args: (read stage)
      //m4+rf(@1, @1)  // Args: (read stage, write stage) - if equal, no register bypass is required
      //m4+dmem(@4)    // Args: (read/write stage)

   m4+cpu_viz(@4)    // For visualisation, argument should be at least equal to the last stage of CPU logic. @4 would work for all labs.
\SV
   endmodule
```

</details>


### Original Makerchip screenshots


#### Block diagram

![branch and testbench diagram.png](10_Branch_and_Testbench/branch%20and%20testbench%20diagram.png)

Original file: [branch and testbench diagram.png](10_Branch_and_Testbench/branch%20and%20testbench%20diagram.png)


#### Waveform

![branch and testbench waveform.png](10_Branch_and_Testbench/branch%20and%20testbench%20waveform.png)

Original file: [branch and testbench waveform.png](10_Branch_and_Testbench/branch%20and%20testbench%20waveform.png)


#### Visualization

![branch and testbench viz.png](10_Branch_and_Testbench/branch%20and%20testbench%20viz.png)

Original file: [branch and testbench viz.png](10_Branch_and_Testbench/branch%20and%20testbench%20viz.png)


#### Simulation log

![branch and testbench simulation .png](10_Branch_and_Testbench/branch%20and%20testbench%20simulation%20.png)

Original file: [branch and testbench simulation .png](10_Branch_and_Testbench/branch%20and%20testbench%20simulation%20.png)


### Expected waveform and verification

Expect repeated visits to PC addresses 16, 20 and 24 while BLT is taken, then PC=28 for the final copy. At completion r12=10, r13=10, r14=45 and r10=45. The sum is 1+2+...+9=45 (0x0000002D). The supplied simulation screenshot shows a PASSED message for a captured run; verify the register value separately.

**Procedure:** Open the archived source in Makerchip, compile it, expand the corresponding signals from the table and compare with the expected behavior. Use the original images for comparison, noting that their editor state or diagram arrangement may differ.

**Learning outcome:** Complete conditional branch control and verify the sum-of-natural-numbers program. A completed check should be supported by the observed signal values, not the filename or a pass banner alone.

[Back to contents](#contents)

---


## Source and screenshot inventory notes

The archive contains 11 source files and 31 screenshots in ten named experiment groups. The original source naming does not form a perfect progression: some saved files have extra logic and some are duplicates. The following two sets have identical original bytes:

- `decoder.v`, `branch and testbench.v`, `risc v instruction decoder.v`
- `register file read.v`, `register file write.v`

The first set is a field-decoding snapshot and does not include a functional branch result test. The second set includes branch logic and `*passed = |cpu/xreg[10]>>5$value == 32'd45;`. This distinction matters when reproducing the screenshots. The result-based source does not explicitly assign a timeout/failure condition in its archived text; the harness behavior should be checked during a fresh run. No original content has been repaired or replaced.

The two ALU files, `alu operations.v` and `alu_operations.v`, are different; do not confuse the names.

### Original archive checksums

The SHA-256 digests below document the original bytes. All 42 original source and screenshot files were preserved byte-for-byte. Only their directory paths changed; the Windows desktop.ini configuration file was omitted. This README documents the organized repository.

| Original filename | Bytes | SHA-256 |
|---|---:|---|

| [alu operations viz.png](08_ALU_Operations/alu%20operations%20viz.png) | 310801 | `8b830a0971fc13dade9d90fa5df8d488ba5f577157c664f7178855d613fd3847` |

| [alu operations.v](08_ALU_Operations/alu%20operations.v) | 2652 | `e6ca76cb56b0be60340a6b7a722158de79483a1023c28c9e9e690c1b27fecc5f` |

| [alu_operations diagram.png](08_ALU_Operations/alu_operations%20diagram.png) | 302587 | `d1ae751caf4911815eb6d082386c59e7061e557ff2b4a899be81cfd277183794` |

| [alu_operations waveform.png](08_ALU_Operations/alu_operations%20waveform.png) | 315965 | `24daec416f3908f2167581dc767c61fba1ba3f3f14e3cb663f2820c057052249` |

| [alu_operations.v](08_ALU_Operations/alu_operations.v) | 6378 | `30d986c627677df2be278cbaa569a7c1537a8d9bc25e22fd3caba5945fede069` |

| [branch and testbench diagram.png](10_Branch_and_Testbench/branch%20and%20testbench%20diagram.png) | 344929 | `727dcfccabb47cc5c780055222be1ba3d81b07dae519c1bfab2429a116b97ba7` |

| [branch and testbench simulation .png](10_Branch_and_Testbench/branch%20and%20testbench%20simulation%20.png) | 215900 | `cb00e94c90f57a83a29c81ace0e0c2a3efdb6d55bd5eb17476fd19fbbc2d5169` |

| [branch and testbench viz.png](10_Branch_and_Testbench/branch%20and%20testbench%20viz.png) | 323238 | `89b9882f968b0c1eebbeccd27eb46a38d229029810011e3b2972a982a3b6b51e` |

| [branch and testbench waveform.png](10_Branch_and_Testbench/branch%20and%20testbench%20waveform.png) | 240299 | `5c3317329d1acfa3edbdbc439236d1828c01374723b7cc1a8b95c0cca6293fdd` |

| [branch and testbench.v](10_Branch_and_Testbench/branch%20and%20testbench.v) | 4996 | `7aa50e2247ed896e66325001d4e75590fea2620e0db62ca6e565b91bab184af8` |

| [decoder diagram.png](03_Decoder/decoder%20diagram.png) | 280276 | `baa411305bef8695116ed288f4981fae975f2bef6b340e44278320f7170520c8` |

| [decoder viz.png](03_Decoder/decoder%20viz.png) | 254442 | `4474d329ff1e56727d6499fdfeed37ce2436b61a8b46502da886937fece03119` |

| [decoder waveform.png](03_Decoder/decoder%20waveform.png) | 310742 | `b6f6dd565a5161ef3b7ed77fbbb80cd39ff17a7857e75f10d7db29734b992d70` |

| [decoder.v](03_Decoder/decoder.v) | 4996 | `7aa50e2247ed896e66325001d4e75590fea2620e0db62ca6e565b91bab184af8` |


| [fetch diagram.png](02_Instruction_Fetch/fetch%20diagram.png) | 269629 | `9a5ba682d4467fec856658402702738f1a448e2fc8edf69a5998de7143b8c9a1` |

| [fetch viz.png](02_Instruction_Fetch/fetch%20viz.png) | 60131 | `02a20a02635e516adfa6df4d028fb318f1a7d4bc0277fc22269658011f46793d` |

| [fetch waveform.png](02_Instruction_Fetch/fetch%20waveform.png) | 285956 | `b92219edfd9d44257793df01b6000df0471e696a30a941273cae592d7e87d558` |

| [fetch.v](02_Instruction_Fetch/fetch.v) | 4102 | `b9e852ad02944fc60cfef15743ebffd88dfc78ac6526f351a0854248d63c1c6d` |

| [instruction decoder waveform.png](06_Instruction_Decoder/instruction%20decoder%20waveform.png) | 292763 | `5ae20c15fbe3e01cbc8ec2ae8144e81066cb7238bb4e5a4d2543ce9f005626f3` |

| [instruction immediate decode diagram.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode%20diagram.png) | 278778 | `9939a4616dfefba79193c5177fcc88892b7616b523e79c40682b43463105c321` |

| [instruction immediate decode viz.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode%20viz.png) | 276714 | `48e7bce19e55315e8cebc46b1ed3322d1a811fb3be1250fb1008c8366f71b892` |

| [instruction immediate decode.v](04_Instruction_Immediate_Decode/instruction%20immediate%20decode.v) | 5724 | `765356b6e9f6a50e125251018fe91f61e8a2f015d99b0b5edaa3abe197c099b5` |

| [instruction immediate decode_waveform.png](04_Instruction_Immediate_Decode/instruction%20immediate%20decode_waveform.png) | 351783 | `681bfe9eea1f6b98d97ee3a0848f0807eac6ee19ade45afe154827ac381b5563` |

| [instruction_decoder diagram.png](06_Instruction_Decoder/instruction_decoder%20diagram.png) | 325554 | `63c759a75877a6f11767238f5d8bb786962cf96c2e09e8e367be1c7d31701ad6` |

| [instruction_decoder.v](06_Instruction_Decoder/instruction_decoder.v) | 6214 | `8b959309e59453f64dec3a654a1fd49fe7227004ddf49e0ea078d3446c426bfa` |

| [instruction_decoder_viz.png](06_Instruction_Decoder/instruction_decoder_viz.png) | 212566 | `bf6be9ff145b0ed818169b3807c850a2832f0bb5f095f847f593eec64e629117` |

| [next pc diagram.png](01_Next_PC/next%20pc%20diagram.png) | 245394 | `a69813c6ca861861944834bd8d5b7d9721d90aa781ade22b19d0e26878b6d7d5` |

| [next pc viz.png](01_Next_PC/next%20pc%20viz.png) | 275403 | `ab6f8f42d728c51e84fddccfd40845216496c9f03227f57c0d78f9cf40ba5b14` |

| [next pc waveform.png](01_Next_PC/next%20pc%20waveform.png) | 292388 | `3e7118adb82fcb46a52adf351bd57eb9356d801e9df76aa46c33938bc5e401f6` |

| [next pc.v](01_Next_PC/next%20pc.v) | 3313 | `e48a6979c7c72466a3511a3eb86a4744bb28e1180a16434ea4eaabb12a357b06` |

| [register file read diagram.png](07_Register_File_Read/register%20file%20read%20diagram.png) | 333095 | `fcf53f7a8190e31866af4a11051071356899188444fea89b4d8306a34d9eee31` |

| [register file read viz.png](07_Register_File_Read/register%20file%20read%20viz.png) | 253369 | `4c57781a287afae896bd6ee5a20e717c5e08847b8436f539e29e56f71b779b26` |

| [register file read waveform.png](07_Register_File_Read/register%20file%20read%20waveform.png) | 356388 | `5d211e0fedb3cfacb4e968570a6c54c8586501f60576ed0dfe1bc3c884524d1f` |

| [register file read.v](07_Register_File_Read/register%20file%20read.v) | 7054 | `64e54b595b9aa039ff30b38558d37d33536cb4ce224936bd6ffcafa42546e94d` |

| [register file write diagram.png](09_Register_File_Write/register%20file%20write%20diagram.png) | 353919 | `acca1170ed36e76193bac48ae8d727d1f0daadbe1777bdfada11b9fcb893b7ab` |

| [register file write viz.png](09_Register_File_Write/register%20file%20write%20viz.png) | 327284 | `778f1a0f51608b0165bb7022616caa3febf9ebeb093bd6015308f8538eea2a85` |

| [register file write waveform.png](09_Register_File_Write/register%20file%20write%20waveform.png) | 95233 | `f99a4ac77ee01999aff8345b2276afc770bd7faecea74270d08171fbfed20007` |

| [register file write.v](09_Register_File_Write/register%20file%20write.v) | 7054 | `64e54b595b9aa039ff30b38558d37d33536cb4ce224936bd6ffcafa42546e94d` |

| [risc v instruction decoder diagram .png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20diagram%20.png) | 292880 | `dbc6eb799692e3589cb8b1aa3d43e5702c1f44b1b7d744efa0c9e026fe6cec94` |

| [risc v instruction decoder viz.png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20viz.png) | 195010 | `90bba8d464c217e189de90c8e7d59cf678d644d084d447aecac6dd7f17dd0682` |

| [risc v instruction decoder waveform.png](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder%20waveform.png) | 250560 | `4c869e87cceb84e4a8d43c22aac1699242bc2b33a30820d1e40309a2cac8b59e` |

| [risc v instruction decoder.v](05_RISC_V_Instruction_Field_Decoder/risc%20v%20instruction%20decoder.v) | 4996 | `7aa50e2247ed896e66325001d4e75590fea2620e0db62ca6e565b91bab184af8` |


## Conclusion

The Day 4 experiments introduce the major datapath and control components of a basic RISC-V processor: PC, instruction memory, decoding, immediate generation, register file, arithmetic and conditional branches. The sum loop connects these concepts to architectural result verification. The saved work provides a foundation for Day 5, where valid signals, pipeline partitioning, forwarding and memory-access hazards become important.

## References and acknowledgements

- [RISC-V MYTH Workshop](https://github.com/stevehoover/RISC-V_MYTH_Workshop) — workshop starter material, credited in the original source.
- [Makerchip](https://makerchip.com/) — TL-Verilog design and simulation environment.
- [TL-Verilog](https://tl-x.org/) — language information.
- [RISC-V International](https://riscv.org/) — instruction-set architecture information.

Original code and screenshots are supplied by the student. Workshop library attribution and original source comments are retained. No additional license is asserted for third-party material.
