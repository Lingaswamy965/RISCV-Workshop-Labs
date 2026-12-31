# DAY-5 — Pipelined RISC-V CPU Implementation in TL-Verilog

## Introduction

Day 5 of the RISC-V MYTH workshop builds on the single-cycle datapath of Day 4. It introduces valid transactions, pipeline partitioning, forwarding, control-hazard recovery, extended RV32I-style decode, arithmetic and logic operations, word-memory access, and jump control. TL-Verilog expresses transaction stages using alignment and behavioral hierarchy. Makerchip provides block diagrams, CPU visualization, waveforms and simulation logs.

## Objectives

- Develop the pipelined RISC-V datapath from fetch through writeback.
- Understand validity, data bypass and control-hazard recovery.
- Extend instruction decoding and ALU operations; explore loads, stores and jumps.
- Analyze the original program, signals and saved simulation evidence.

## Pipeline overview

| Stage | Typical role in later designs |
| --- | --- |
| @0 | Reset, program counter and next PC |
| @1 | Instruction memory and fetch |
| @2 | Decode and register-file read |
| @3 | Operand selection, ALU, branch and writeback control |
| @4 | Data memory (memory-enabled snapshots) |
| @5 | Load data (memory-enabled snapshots) |

Earlier validity-controlled design concentrates execution at @1. Stage organization varies by snapshot.

## Reference test program

The base program initializes x10 and x14 to zero, sets x12 to 10, and uses x13 as a counter. ADD accumulates x13 into x14, ADDI increments the counter, and BLT repeats until x13 reaches 10. The final ADD copies the sum to x10. The expected result is **45 decimal (0x0000002D)**. Later memory-enabled snapshots add SW/LW; one also tests JAL.

## Experiment index

| No. | Experiment | Original source | Makerchip project |
| --- | --- | --- | --- |
| 01 | [Valid Signal](#01-valid-signal) | [valid_signal.v](01_Valid_Signal/valid_signal.v) | Link not supplied |
| 02 | [3-Cycle RISC-V Processor](#02-3-cycle-risc-v-processor) | [3_cycle_riscv.v](02_3_Cycle_RISCV/3_cycle_riscv.v) | Link not supplied |
| 03 | [3-Cycle RISC-V — Register Bypass](#03-3-cycle-risc-v--register-bypass) | [3 cycle riscv.v](03_3_Cycle_RISCV_Continued/3%20cycle%20riscv.v) | Link not supplied |
| 04 | [Branch Instructions and Control Hazards](#04-branch-instructions-and-control-hazards) | [branch.v](04_Branch/branch.v) | Link not supplied |
| 05 | [Complete Instruction Decode](#05-complete-instruction-decode) | [complete_instruction_decode.v](05_Complete_Instruction_Decode/complete_instruction_decode.v) | [Open project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0pwcOz) |
| 06 | [Complete ALU](#06-complete-alu) | [complete_ALU.v](06_Complete_ALU/complete_ALU.v) | [Open project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0oRcPr) |
| 07 | [Load Data from Data Memory](#07-load-data-from-data-memory) | [Load_Data.v](07_Load_Data/Load_Data.v) | [Open project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-096c2j) |
| 08 | [Redirect Loads](#08-redirect-loads) | [redirect loads.v](08_Redirect_Loads/redirect%20loads.v) | [Open project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0mRcW4) |
| 09 | [Load Data — Compact Implementation](#09-load-data--compact-implementation) | [load_data_compact.v](09_Load_Data_Compact/load_data_compact.v) | [Open project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0nQc3q) |
| 10 | [Load and Store in the Test Program](#10-load-and-store-in-the-test-program) | [load_store_in_program.v](10_Load_Store_in_Program/load_store_in_program.v) | Link not supplied |
| 11 | [Jump Instructions (JAL / JALR)](#11-jump-instructions-jal--jalr) | [Jumps.v](11_Jumps/Jumps.v) | [Open project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0kQc5x) |

## How to run the original designs

1. Open a saved Makerchip project below, or paste the entire original source into a TL-Verilog sandbox. The .v extension is preserved; these are TL-Verilog/m4 sources rather than plain Verilog.
2. Keep the first version line and library import. The designs use RISC-V shell macros for instruction memory, register file, and where enabled, data memory.
3. Execute in Makerchip and inspect compilation and simulation logs. Select the Diagram, Viz and Waveform panels.
4. Compare the actual register value and waveform with the test condition in each experiment.

**Source preservation:** All 55 original files (11 source files and 44 screenshots) have been retained unchanged, in numbered experiment folders. Original spaces, capitalization and spelling are intentional. Some saved sources are identical or do not match the exercise name; notes below identify these limitations. Six Day 5 project URLs were supplied; other URLs are not guessed. Screenshots are saved evidence; no new simulation was run.

---

## 01. Valid Signal

### Aim

Introduce valid transactions and prevent invalid instructions from updating architectural state.

### Theory and implementation

Reset and start logic generate a valid transaction which recirculates through a three-cycle alignment. PC selects its aligned increment or taken branch target. Register writes are gated by valid, destination validity, reset and the ADD/ADDI decode. Execution remains at @1 with the same-stage register-file macro.

### Source code

- Original file: [valid_signal.v](01_Valid_Signal/valid_signal.v)
- Makerchip: Exact saved project URL not supplied; use the original source.

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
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
         // Reset
         $reset = *reset;

         // Start Pulse
         $start = >>1$reset && !$reset;

         // 3-Cycle Valid Signal
         $valid = $reset ? 1'b0 :
                  $start ? 1'b1 :
                           >>3$valid;

         // Program Counter
         $pc[31:0] =
            >>1$reset          ? 32'b0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
                                 >>3$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // Instruction Fetch
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // ===================================
         // Instruction Type Decode
         // ===================================

         // I-Type
         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         // R-Type
         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         // S-Type
         $is_s_instr =
            ($instr[6:2] ==? 5'b0100x);

         // B-Type
         $is_b_instr =
            ($instr[6:2] ==? 5'b11000);

         // U-Type
         $is_u_instr =
            ($instr[6:2] ==? 5'b0x101);

         // J-Type
         $is_j_instr =
            ($instr[6:2] ==? 5'b11011);

         // ===================================
         // Immediate Decode
         // ===================================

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

         // ===================================
         // Instruction Field Validity
         // ===================================

         $rs1_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $rs2_valid =
            $is_r_instr || $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr || $is_i_instr ||
            $is_u_instr || $is_j_instr;

         $funct3_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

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

         // ===================================
         // Instruction Decode
         // ===================================

         $dec_bits[10:0] =
            {$instr[30], $funct3, $opcode};

         // Branch Instructions
         $is_beq  = $dec_bits ==? 11'bx_000_1100011;
         $is_bne  = $dec_bits ==? 11'bx_001_1100011;
         $is_blt  = $dec_bits ==? 11'bx_100_1100011;
         $is_bge  = $dec_bits ==? 11'bx_101_1100011;
         $is_bltu = $dec_bits ==? 11'bx_110_1100011;
         $is_bgeu = $dec_bits ==? 11'bx_111_1100011;

         // Arithmetic Instructions
         $is_addi = $dec_bits ==? 11'bx_000_0010011;

         $is_add = ($opcode == 7'b0110011) &&
                   ($funct3 == 3'b000) &&
                   ($funct7 == 7'b0000000);

         // ===================================
         // Register File Read
         // ===================================

         $rf_rd_en1 = $rs1_valid;
         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_en2 = $rs2_valid;
         $rf_rd_index2[4:0] = $rs2;

         // Source Register Values
         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;

         // ===================================
         // ALU Operations
         // ===================================

         $result[31:0] =
            $is_addi ? $src1_value + $imm :
            $is_add  ? $src1_value + $src2_value :
                       32'bx;

         // ===================================
         // Register File Write
         // ===================================

         $rf_wr_en =
            $valid &&
            $rd_valid &&
            ($rd != 5'd0) &&
            !$reset &&
            ($is_add || $is_addi);

         $rf_wr_index[4:0] = $rd;
         $rf_wr_data[31:0] = $result;

         // ===================================
         // Branch Execution
         // ===================================

         $taken_br =
            $is_beq  ? ($src1_value == $src2_value) :

            $is_bne  ? ($src1_value != $src2_value) :

            $is_blt  ? (($src1_value < $src2_value) ^
                        ($src1_value[31] !=
                         $src2_value[31])) :

            $is_bge  ? (($src1_value >= $src2_value) ^
                        ($src1_value[31] !=
                         $src2_value[31])) :

            $is_bltu ? ($src1_value < $src2_value) :

            $is_bgeu ? ($src1_value >= $src2_value) :

                       1'b0;

         // Valid Branch Control
         $valid_taken_br = $valid && $taken_br;

         // Branch Target Address
         $br_tgt_pc[31:0] = $pc + $imm;

         // ===================================
         // Testbench
         // ===================================

         *passed = |cpu/xreg[10]>>5$value == 32'd45;

   *failed = !*passed && (*cyc_cnt > 200);

      // YOUR CODE HERE
      // ...

      // Note: Because of the magic we are using for visualisation, if visualisation is enabled below,
      //       be sure to avoid having unassigned signals (which you might be using for random inputs)
      //       other than those specifically expected in the labs. You'll get strange errors for these.

   
   // Assert these to end simulation (before Makerchip cycle limit).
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

### Block diagram

![Valid Signal — original block diagram](01_Valid_Signal/valid_signal_diagram.png)

### CPU visualization

![Valid Signal — original cpu visualization](01_Valid_Signal/valid_signal_viz.png)

### Waveform

![Valid Signal — original waveform](01_Valid_Signal/valid_signal_waveform.png)

### Simulation output

![Valid Signal — original simulation output](01_Valid_Signal/valid_signal_simualtion.png)

### Verification and observations

Inspect reset, start, valid, PC and register write enable. Expected x10 = 45. The saved source contains both a result-based and a cycle-count pass/fail assignment; this may cause an error or make the test ambiguous.

---

## 02. 3-Cycle RISC-V Processor

### Aim

Partition instruction processing into stages and issue valid instructions at three-cycle intervals.

### Theory and implementation

PC and validity originate at @0; fetch runs at @1, decode and register read at @2, ALU, branch and register write at @3. The register-file macro uses read @2 and write @3. Three-cycle spacing reduces overlapping instruction dependencies.

### Source code

- Original file: [3_cycle_riscv.v](02_3_Cycle_RISCV/3_cycle_riscv.v)
- Makerchip: Exact saved project URL not supplied; use the original source.

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module

\TLV

   // ==========================================
   // Sum of 1 to 9 Program
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu

      // =======================================
      // Stage @0: Program Counter and Valid
      // =======================================

      @0
         $reset = *reset;

         // Start Signal
         $start = >>1$reset && !$reset;

         // Valid Signal Generation
         $valid =
            $reset ? 1'b0 :
            $start ? 1'b1 :
                     >>3$valid;

         // Program Counter
         $pc[31:0] =
            >>1$reset          ? 32'b0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
                                 >>3$inc_pc;

         // Increment Program Counter
         $inc_pc[31:0] = $pc + 32'd4;


      // =======================================
      // Stage @1: Instruction Fetch and Decode
      // =======================================

      @1

         // Instruction Memory Read
         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;


         // ====================================
         // Instruction Type Decode
         // ====================================

         // I-Type
         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         // R-Type
         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         // S-Type
         $is_s_instr =
            ($instr[6:2] ==? 5'b0100x);

         // B-Type
         $is_b_instr =
            ($instr[6:2] ==? 5'b11000);

         // U-Type
         $is_u_instr =
            ($instr[6:2] ==? 5'b0x101);

         // J-Type
         $is_j_instr =
            ($instr[6:2] ==? 5'b11011);


         // ====================================
         // Immediate Decode
         // ====================================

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


         // ====================================
         // Instruction Field Validity
         // ====================================

         $rs1_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rs2_valid =
            $is_r_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_u_instr ||
            $is_j_instr;

         $funct3_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $funct7_valid = $is_r_instr;


         // ====================================
         // Instruction Field Extraction
         // ====================================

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


         // ====================================
         // Individual Instruction Decode
         // ====================================

         $dec_bits[10:0] =
            {$funct7[5], $funct3, $opcode};


         // Branch Instructions
         $is_beq =
            $dec_bits ==? 11'bx_000_1100011;

         $is_bne =
            $dec_bits ==? 11'bx_001_1100011;

         $is_blt =
            $dec_bits ==? 11'bx_100_1100011;

         $is_bge =
            $dec_bits ==? 11'bx_101_1100011;

         $is_bltu =
            $dec_bits ==? 11'bx_110_1100011;

         $is_bgeu =
            $dec_bits ==? 11'bx_111_1100011;


         // Arithmetic Instructions
         $is_addi =
            $dec_bits ==? 11'bx_000_0010011;

         $is_add =
            $dec_bits ==? 11'b0_000_0110011;


      // =======================================
      // Stage @2: Register File Read
      // =======================================

      @2

         // Register File Read Port 1
         $rf_rd_en1 = $rs1_valid;
         $rf_rd_index1[4:0] = $rs1;

         // Register File Read Port 2
         $rf_rd_en2 = $rs2_valid;
         $rf_rd_index2[4:0] = $rs2;


         // Source Register Values
         $src1_value[31:0] = $rf_rd_data1;
         $src2_value[31:0] = $rf_rd_data2;


         // Branch Target PC
         $br_tgt_pc[31:0] = $pc + $imm;


      // =======================================
      // Stage @3: ALU and Register File Write
      // =======================================

      @3

         // ALU Operations
         $result[31:0] =

            $is_addi ? $src1_value + $imm :

            $is_add  ? $src1_value + $src2_value :

                       32'bx;


         // ====================================
         // Branch Execution
         // ====================================

         $taken_br =

            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               (($src1_value < $src2_value) ^
                ($src1_value[31] !=
                 $src2_value[31])) :

            $is_bge ?
               (($src1_value >= $src2_value) ^
                ($src1_value[31] !=
                 $src2_value[31])) :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

               1'b0;


         // Valid Branch
         $valid_taken_br = $valid && $taken_br;


         // ====================================
         // Register File Write
         // ====================================

         $rf_wr_en =
            $valid &&
            $rd_valid &&
            ($rd != 5'd0) &&
            !$reset &&
            ($is_add || $is_addi);

         $rf_wr_index[4:0] = $rd;

         $rf_wr_data[31:0] = $result;


         // ====================================
         // Testbench
         // ====================================

         *passed =
            |cpu/xreg[10]>>5$value == 32'd45;

   *failed = 1'b0;


   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)

      m4+rf(@2, @3)

      //m4+dmem(@4)


   // CPU Visualization
   m4+cpu_viz(@4)

\SV
   endmodule
```

</details>

### Block diagram

![3-Cycle RISC-V Processor — original block diagram](02_3_Cycle_RISCV/3_cycle_riscv_diagram.png)

### CPU visualization

![3-Cycle RISC-V Processor — original cpu visualization](02_3_Cycle_RISCV/3_cycle_riscv_viz.png)

### Waveform

![3-Cycle RISC-V Processor — original waveform](02_3_Cycle_RISCV/3_cycle_riscv_waveform.png)

### Simulation output

![3-Cycle RISC-V Processor — original simulation output](02_3_Cycle_RISCV/3_cycle_riscv_simulation.png)

### Verification and observations

Track delayed PC, operands, ALU result, branch target and write enable. Testbench checks x10 = 45; failed is constant zero, so inspect the result and termination.

---

## 03. 3-Cycle RISC-V — Register Bypass

### Aim

Allow overlapping instructions and resolve register data dependencies by forwarding.

### Theory and implementation

The sequential PC advances each cycle and a taken branch selects the aligned branch target. Operand multiplexers use the preceding register write when the relevant register index matches rather than stale read data. Validity suppresses younger instructions after a taken branch.

### Source code

- Original file: [3 cycle riscv.v](03_3_Cycle_RISCV_Continued/3%20cycle%20riscv.v)
- Makerchip: Exact saved project URL not supplied; use the original source.

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module

\TLV

   // ==========================================
   // Lab: Branches
   // Sum of numbers from 1 to 9
   // Expected Result: 45
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // ====================================
         // Reset
         // ====================================

         $reset = *reset;

         // ====================================
         // Program Counter
         // ====================================

         $pc[31:0] =
            >>1$reset ? 32'b0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>1$inc_pc;

         // Increment PC every clock cycle

         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // ====================================
         // Instruction Fetch
         // ====================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // ====================================
         // Instruction Type Decode
         // ====================================

         // I-Type Instruction

         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction

         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction

         $is_s_instr =
            ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction

         $is_b_instr =
            ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction

         $is_u_instr =
            ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction

         $is_j_instr =
            ($instr[6:2] ==? 5'b11011);

         // ====================================
         // Immediate Decode
         // ====================================

         $imm[31:0] =
            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12],
                12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'b0;

         // ====================================
         // Instruction Field Validity
         // ====================================

         $rs1_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rs2_valid =
            $is_r_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_u_instr ||
            $is_j_instr;

         $funct3_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $funct7_valid = $is_r_instr;

         // ====================================
         // Instruction Fields
         // ====================================

         $opcode[6:0] = $instr[6:0];

         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];

         // ====================================
         // Instruction Decode
         // ====================================

         $dec_bits[10:0] =
            {$instr[30],
             $instr[14:12],
             $opcode};

         // Branch Instructions

         $is_beq =
            $dec_bits ==? 11'bx_000_1100011;

         $is_bne =
            $dec_bits ==? 11'bx_001_1100011;

         $is_blt =
            $dec_bits ==? 11'bx_100_1100011;

         $is_bge =
            $dec_bits ==? 11'bx_101_1100011;

         $is_bltu =
            $dec_bits ==? 11'bx_110_1100011;

         $is_bgeu =
            $dec_bits ==? 11'bx_111_1100011;

         // Arithmetic Instructions

         $is_addi =
            $dec_bits ==? 11'bx_000_0010011;

         $is_add =
            $dec_bits ==? 11'b0_000_0110011;

         `BOGUS_USE($funct3 $funct7)

      @2
         // ====================================
         // Register File Read
         // ====================================

         $rf_rd_en1 = $rs1_valid;

         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_en2 = $rs2_valid;

         $rf_rd_index2[4:0] = $rs2;

         // ====================================
         // Branch Target Address
         // ====================================

         $br_tgt_pc[31:0] = $pc + $imm;

      @3
         // ====================================
         // Register File Bypass
         // ====================================

         $src1_value[31:0] =
            (>>1$rf_wr_en &&
             (>>1$rd == $rs1)) ?
               >>1$result :
               $rf_rd_data1;

         $src2_value[31:0] =
            (>>1$rf_wr_en &&
             (>>1$rd == $rs2)) ?
               >>1$result :
               $rf_rd_data2;

         // ====================================
         // ALU Operations
         // ====================================

         $result[31:0] =
            $is_addi ?
               $src1_value + $imm :

            $is_add ?
               $src1_value + $src2_value :

            32'b0;

         // ====================================
         // Branch Operations
         // Signed comparison without $signed()
         // ====================================

         $taken_br =
            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  $src1_value[31] :
                  ($src1_value < $src2_value)) :

            $is_bge ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  $src2_value[31] :
                  ($src1_value >= $src2_value)) :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         // ====================================
         // Valid Signal Generation
         // Invalidate two wrong-path instructions
         // ====================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br;

         // Valid Taken Branch

         $valid_taken_br =
            $valid && $taken_br;

         // ====================================
         // Register File Write
         // ====================================

         $rf_wr_en =
            $valid &&
            !$reset &&
            $rd_valid &&
            ($rd != 5'd0) &&
            ($is_add || $is_addi);

         $rf_wr_index[4:0] = $rd;

         $rf_wr_data[31:0] = $result;

         // ====================================
         // Testbench Result Detection
         // ====================================

         $test_pass =
            $rf_wr_en &&
            ($rf_wr_index == 5'd10) &&
            ($rf_wr_data == 32'd45);

   // ==========================================
   // Testbench
   // Explicit cross-pipeline alignment
   // ==========================================
   *passed = |cpu>>3$test_pass;

   *failed = *cyc_cnt > 200;
   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      //m4+dmem(@4)

   m4+cpu_viz(@4)

\SV
   endmodule
```

</details>

### Block diagram

![3-Cycle RISC-V — Register Bypass — original block diagram](03_3_Cycle_RISCV_Continued/3%20cycle%20riscv_diagram.png)

### CPU visualization

![3-Cycle RISC-V — Register Bypass — original cpu visualization](03_3_Cycle_RISCV_Continued/3%20cycle%20riscv_viz.png)

### Waveform

![3-Cycle RISC-V — Register Bypass — original waveform](03_3_Cycle_RISCV_Continued/3%20cycle%20riscv_waveform.png)

### Simulation output

![3-Cycle RISC-V — Register Bypass — original simulation output](03_3_Cycle_RISCV_Continued/3%20cycle%20riscv_simulation.png)

### Verification and observations

Inspect register indices, selected operands, valid and taken branch. The pass condition is a write of 45 to x10, with a 200-cycle timeout. This source is identical to branch.v; screenshots remain separate.

---

## 04. Branch Instructions and Control Hazards

### Aim

Evaluate conditional branches and invalidate instructions on the wrong path.

### Theory and implementation

Decode BEQ, BNE, BLT, BGE, BLTU and BGEU. Signed comparisons use sign-bit logic; unsigned comparisons use magnitude. The target is PC + immediate. A valid taken branch redirects PC and masks younger transactions. The design also includes operand bypassing.

### Source code

- Original file: [branch.v](04_Branch/branch.v)
- Makerchip: Exact saved project URL not supplied; use the original source.

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module

\TLV

   // ==========================================
   // Lab: Branches
   // Sum of numbers from 1 to 9
   // Expected Result: 45
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // ====================================
         // Reset
         // ====================================

         $reset = *reset;

         // ====================================
         // Program Counter
         // ====================================

         $pc[31:0] =
            >>1$reset ? 32'b0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>1$inc_pc;

         // Increment PC every clock cycle

         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // ====================================
         // Instruction Fetch
         // ====================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // ====================================
         // Instruction Type Decode
         // ====================================

         // I-Type Instruction

         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         // R-Type Instruction

         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         // S-Type Instruction

         $is_s_instr =
            ($instr[6:2] ==? 5'b0100x);

         // B-Type Instruction

         $is_b_instr =
            ($instr[6:2] ==? 5'b11000);

         // U-Type Instruction

         $is_u_instr =
            ($instr[6:2] ==? 5'b0x101);

         // J-Type Instruction

         $is_j_instr =
            ($instr[6:2] ==? 5'b11011);

         // ====================================
         // Immediate Decode
         // ====================================

         $imm[31:0] =
            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12],
                12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'b0;

         // ====================================
         // Instruction Field Validity
         // ====================================

         $rs1_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rs2_valid =
            $is_r_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_u_instr ||
            $is_j_instr;

         $funct3_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $funct7_valid = $is_r_instr;

         // ====================================
         // Instruction Fields
         // ====================================

         $opcode[6:0] = $instr[6:0];

         ?$rs1_valid
            $rs1[4:0] = $instr[19:15];

         ?$rs2_valid
            $rs2[4:0] = $instr[24:20];

         ?$rd_valid
            $rd[4:0] = $instr[11:7];

         ?$funct3_valid
            $funct3[2:0] = $instr[14:12];

         ?$funct7_valid
            $funct7[6:0] = $instr[31:25];

         // ====================================
         // Instruction Decode
         // ====================================

         $dec_bits[10:0] =
            {$instr[30],
             $instr[14:12],
             $opcode};

         // Branch Instructions

         $is_beq =
            $dec_bits ==? 11'bx_000_1100011;

         $is_bne =
            $dec_bits ==? 11'bx_001_1100011;

         $is_blt =
            $dec_bits ==? 11'bx_100_1100011;

         $is_bge =
            $dec_bits ==? 11'bx_101_1100011;

         $is_bltu =
            $dec_bits ==? 11'bx_110_1100011;

         $is_bgeu =
            $dec_bits ==? 11'bx_111_1100011;

         // Arithmetic Instructions

         $is_addi =
            $dec_bits ==? 11'bx_000_0010011;

         $is_add =
            $dec_bits ==? 11'b0_000_0110011;

         `BOGUS_USE($funct3 $funct7)

      @2
         // ====================================
         // Register File Read
         // ====================================

         $rf_rd_en1 = $rs1_valid;

         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_en2 = $rs2_valid;

         $rf_rd_index2[4:0] = $rs2;

         // ====================================
         // Branch Target Address
         // ====================================

         $br_tgt_pc[31:0] = $pc + $imm;

      @3
         // ====================================
         // Register File Bypass
         // ====================================

         $src1_value[31:0] =
            (>>1$rf_wr_en &&
             (>>1$rd == $rs1)) ?
               >>1$result :
               $rf_rd_data1;

         $src2_value[31:0] =
            (>>1$rf_wr_en &&
             (>>1$rd == $rs2)) ?
               >>1$result :
               $rf_rd_data2;

         // ====================================
         // ALU Operations
         // ====================================

         $result[31:0] =
            $is_addi ?
               $src1_value + $imm :

            $is_add ?
               $src1_value + $src2_value :

            32'b0;

         // ====================================
         // Branch Operations
         // Signed comparison without $signed()
         // ====================================

         $taken_br =
            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  $src1_value[31] :
                  ($src1_value < $src2_value)) :

            $is_bge ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  $src2_value[31] :
                  ($src1_value >= $src2_value)) :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         // ====================================
         // Valid Signal Generation
         // Invalidate two wrong-path instructions
         // ====================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br;

         // Valid Taken Branch

         $valid_taken_br =
            $valid && $taken_br;

         // ====================================
         // Register File Write
         // ====================================

         $rf_wr_en =
            $valid &&
            !$reset &&
            $rd_valid &&
            ($rd != 5'd0) &&
            ($is_add || $is_addi);

         $rf_wr_index[4:0] = $rd;

         $rf_wr_data[31:0] = $result;

         // ====================================
         // Testbench Result Detection
         // ====================================

         $test_pass =
            $rf_wr_en &&
            ($rf_wr_index == 5'd10) &&
            ($rf_wr_data == 32'd45);

   // ==========================================
   // Testbench
   // Explicit cross-pipeline alignment
   // ==========================================
   *passed = |cpu>>3$test_pass;

   *failed = *cyc_cnt > 200;
   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      //m4+dmem(@4)

   m4+cpu_viz(@4)

\SV
   endmodule
```

</details>

### Block diagram

![Branch Instructions and Control Hazards — original block diagram](04_Branch/branch_diagram.png)

### CPU visualization

![Branch Instructions and Control Hazards — original cpu visualization](04_Branch/branch_viz.png)

### Waveform

![Branch Instructions and Control Hazards — original waveform](04_Branch/branch_waveform.png)

### Simulation output

![Branch Instructions and Control Hazards — original simulation output](04_Branch/branch_simulation.png)

### Verification and observations

BLT repeats the sum loop until the counter reaches 10. Observe taken_br, valid_taken_br, br_tgt_pc and the write of 45 to x10. The source is identical to 3 cycle riscv.v.

---

## 05. Complete Instruction Decode

### Aim

Expand instruction classification beyond basic arithmetic and branches.

### Theory and implementation

Instruction types and opcode, funct3, funct7 and immediates feed the decode logic. The source includes arithmetic, logical, shift, compare, upper-immediate, branch, load/store and jump decode signals, bypass and a broader ALU result mux.

### Source code

- Original file: [complete_instruction_decode.v](05_Complete_Instruction_Decode/complete_instruction_decode.v)
- Makerchip: [Open and run saved project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0pwcOz)

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module



\TLV

   // ==========================================
   // RISC-V MYTH Workshop
   // Day 5 - Complete ALU
   // ==========================================

   // ==========================================
   // Sum of 1 to 9 Program
   // Expected Result = 45
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu

      @0

         // =====================================
         // Reset and Program Counter
         // =====================================

         $reset = *reset;

         $pc[31:0] =
            >>1$reset ? 32'b0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

      @1

         // =====================================
         // Instruction Fetch
         // =====================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // =====================================
         // Instruction Type Decode
         // =====================================

         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         $is_s_instr =
            ($instr[6:2] ==? 5'b0100x);

         $is_b_instr =
            ($instr[6:2] ==? 5'b11000);

         $is_u_instr =
            ($instr[6:2] ==? 5'b0x101);

         $is_j_instr =
            ($instr[6:2] ==? 5'b11011);

         // =====================================
         // Immediate Decode
         // =====================================

         $imm[31:0] =

            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12], 12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'b0;

         // =====================================
         // Instruction Field Validity
         // =====================================

         $rs1_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rs2_valid =
            $is_r_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_u_instr ||
            $is_j_instr;

         $funct3_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $funct7_valid = $is_r_instr;

         // =====================================
         // Instruction Fields
         // =====================================

         $opcode[6:0] = $instr[6:0];

         $rs1[4:0] = $instr[19:15];

         $rs2[4:0] = $instr[24:20];

         $rd[4:0] = $instr[11:7];

         $funct3[2:0] = $instr[14:12];

         $funct7[6:0] = $instr[31:25];

         // =====================================
         // Complete Instruction Decode
         // =====================================

         $dec_bits[10:0] =
            {$funct7[5], $funct3, $opcode};

         // Branch Instructions

         $is_beq =
            $dec_bits ==? 11'bx_000_1100011;

         $is_bne =
            $dec_bits ==? 11'bx_001_1100011;

         $is_blt =
            $dec_bits ==? 11'bx_100_1100011;

         $is_bge =
            $dec_bits ==? 11'bx_101_1100011;

         $is_bltu =
            $dec_bits ==? 11'bx_110_1100011;

         $is_bgeu =
            $dec_bits ==? 11'bx_111_1100011;

         // Immediate Arithmetic Instructions

         $is_addi =
            $dec_bits ==? 11'bx_000_0010011;

         $is_slti =
            $dec_bits ==? 11'bx_010_0010011;

         $is_sltiu =
            $dec_bits ==? 11'bx_011_0010011;

         $is_xori =
            $dec_bits ==? 11'bx_100_0010011;

         $is_ori =
            $dec_bits ==? 11'bx_110_0010011;

         $is_andi =
            $dec_bits ==? 11'bx_111_0010011;

         $is_slli =
            $dec_bits ==? 11'b0_001_0010011;

         $is_srli =
            $dec_bits ==? 11'b0_101_0010011;

         $is_srai =
            $dec_bits ==? 11'b1_101_0010011;

         // Register Arithmetic Instructions

         $is_add =
            $dec_bits ==? 11'b0_000_0110011;

         $is_sub =
            $dec_bits ==? 11'b1_000_0110011;

         $is_sll =
            $dec_bits ==? 11'b0_001_0110011;

         $is_slt =
            $dec_bits ==? 11'b0_010_0110011;

         $is_sltu =
            $dec_bits ==? 11'b0_011_0110011;

         $is_xor =
            $dec_bits ==? 11'b0_100_0110011;

         $is_srl =
            $dec_bits ==? 11'b0_101_0110011;

         $is_sra =
            $dec_bits ==? 11'b1_101_0110011;

         $is_or =
            $dec_bits ==? 11'b0_110_0110011;

         $is_and =
            $dec_bits ==? 11'b0_111_0110011;

         // Upper Immediate Instructions

         $is_lui =
            $opcode == 7'b0110111;

         $is_auipc =
            $opcode == 7'b0010111;

         // Jump Instructions

         $is_jal =
            $opcode == 7'b1101111;

         $is_jalr =
            $dec_bits ==? 11'bx_000_1100111;

         // Load Instruction

         $is_load =
            $opcode == 7'b0000011;

         // Store Instructions

         $is_sb =
            $dec_bits ==? 11'bx_000_0100011;

         $is_sh =
            $dec_bits ==? 11'bx_001_0100011;

         $is_sw =
            $dec_bits ==? 11'bx_010_0100011;

         $is_store =
            $is_sb || $is_sh || $is_sw;

         // Suppress warnings for signals
         // reserved for subsequent labs.

         `BOGUS_USE($is_store $funct3_valid $funct7_valid)

      @2

         // =====================================
         // Register File Read
         // =====================================

         $rf_rd_en1 = $rs1_valid;

         $rf_rd_en2 = $rs2_valid;

         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_index2[4:0] = $rs2;

         // Branch Target Address

         $br_tgt_pc[31:0] = $pc + $imm;

      @3

         // =====================================
         // Valid Signal Generation
         // =====================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br;

         // =====================================
         // Register File Bypass
         // =====================================

         $src1_value[31:0] =
            ($rs1 == 5'd0) ? 32'b0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs1)) ?
               >>1$result :
               $rf_rd_data1;

         $src2_value[31:0] =
            ($rs2 == 5'd0) ? 32'b0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs2)) ?
               >>1$result :
               $rf_rd_data2;

         // =====================================
         // Unsigned Comparison Results
         // =====================================

         $sltu_rslt[31:0] =
            {31'b0, ($src1_value < $src2_value)};

         $sltiu_rslt[31:0] =
            {31'b0, ($src1_value < $imm)};

         // =====================================
         // Arithmetic Right Shift Results
         // =====================================

         $sra_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $src2_value[4:0];

         $srai_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $imm[4:0];

         // =====================================
         // Complete ALU
         // =====================================

         $result[31:0] =

            // Arithmetic Operations

            $is_add ?
               ($src1_value + $src2_value) :

            $is_addi ?
               ($src1_value + $imm) :

            $is_sub ?
               ($src1_value - $src2_value) :

            // Logical AND

            $is_and ?
               ($src1_value & $src2_value) :

            $is_andi ?
               ($src1_value & $imm) :

            // Logical OR

            $is_or ?
               ($src1_value | $src2_value) :

            $is_ori ?
               ($src1_value | $imm) :

            // Logical XOR

            $is_xor ?
               ($src1_value ^ $src2_value) :

            $is_xori ?
               ($src1_value ^ $imm) :

            // Logical Left Shift

            $is_sll ?
               ($src1_value << $src2_value[4:0]) :

            $is_slli ?
               ($src1_value << $imm[4:0]) :

            // Logical Right Shift

            $is_srl ?
               ($src1_value >> $src2_value[4:0]) :

            $is_srli ?
               ($src1_value >> $imm[4:0]) :

            // Arithmetic Right Shift

            $is_sra ?
               $sra_ext[31:0] :

            $is_srai ?
               $srai_ext[31:0] :

            // Unsigned Comparisons

            $is_sltu ?
               $sltu_rslt :

            $is_sltiu ?
               $sltiu_rslt :

            // Signed Comparisons

            $is_slt ?
               (($src1_value[31] ==
                 $src2_value[31]) ?
                  $sltu_rslt :
                  {31'b0, $src1_value[31]}) :

            $is_slti ?
               (($src1_value[31] ==
                 $imm[31]) ?
                  $sltiu_rslt :
                  {31'b0, $src1_value[31]}) :

            // Upper Immediate Instructions

            $is_lui ?
               $imm :

            $is_auipc ?
               ($pc + $imm) :

            // Jump Return Address

            $is_jal ?
               ($pc + 32'd4) :

            $is_jalr ?
               ($pc + 32'd4) :

            32'b0;

         // =====================================
         // Branch Condition Evaluation
         // =====================================

         $signed = $is_blt || $is_bge;

         `BOGUS_USE($signed)

         $taken_br =

            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  $src1_value[31] :
                  ($src1_value < $src2_value)) :

            $is_bge ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  !$src1_value[31] :
                  ($src1_value >= $src2_value)) :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         $valid_taken_br = $valid && $taken_br;

         // =====================================
         // Register File Write Back
         // =====================================

         $alu_instr =
            $is_add  || $is_addi ||
            $is_sub  ||
            $is_and  || $is_andi ||
            $is_or   || $is_ori ||
            $is_xor  || $is_xori ||
            $is_sll  || $is_slli ||
            $is_srl  || $is_srli ||
            $is_sra  || $is_srai ||
            $is_slt  || $is_slti ||
            $is_sltu || $is_sltiu ||
            $is_lui  || $is_auipc ||
            $is_jal  || $is_jalr;

         $rf_wr_en =
            $valid &&
            $rd_valid &&
            !$is_load &&
            $alu_instr &&
            ($rd != 5'd0);

         $rf_wr_index[4:0] = $rd;

         $rf_wr_data[31:0] = $result;

         // =====================================
         // Testbench Result Verification
         // =====================================

         $test_pass =
            $rf_wr_en &&
            ($rf_wr_index == 5'd10) &&
            ($rf_wr_data == 32'd45);

   // ==========================================
   // Testbench
   // ==========================================

   *passed = |cpu>>3$test_pass;

   *failed = *cyc_cnt > 200;

   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      //m4+dmem(@4)

   m4+cpu_viz(@4)

\SV
   endmodule
```

</details>

### Block diagram

![Complete Instruction Decode — original block diagram](05_Complete_Instruction_Decode/complete_instruction_decode_diagram.png)

### CPU visualization

![Complete Instruction Decode — original cpu visualization](05_Complete_Instruction_Decode/complete_instruction_decode_viz.png)

### Waveform

![Complete Instruction Decode — original waveform](05_Complete_Instruction_Decode/complete_instruction_decode_waveform.png)

### Simulation output

![Complete Instruction Decode — original simulation output](05_Complete_Instruction_Decode/complete_instruction_decode_simulation.png)

### Verification and observations

Observe opcode, individual is_* flags, ALU result and the write of 45 to x10. The sum program does not exercise all instructions. No active data-memory macro; identical to load_data_compact.v and load_store_in_program.v.

---

## 06. Complete ALU

### Aim

Expand execution for arithmetic, logic, shifts and comparisons.

### Theory and implementation

The ALU selects results by decode flags and computes effective addresses for memory instructions. The saved source also includes word-memory access at @4, load data at @5, and delayed writeback.

### Source code

- Original file: [complete_ALU.v](06_Complete_ALU/complete_ALU.v)
- Makerchip: [Open and run saved project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0oRcPr)

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module

\TLV

   // Sum of numbers from 1 to 9
   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   // Store and Load Data
   m4_asm(SW, r0, r10, 10000)
   m4_asm(LW, r17, r0, 10000)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // ==========================================
         // Program Counter and Load Redirect
         // ==========================================

         $reset = *reset;

         $pc[31:0] =
            >>1$reset ? 32'd0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>3$valid_load ? >>3$inc_pc :
            >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // ==========================================
         // Instruction Fetch
         // ==========================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // ==========================================
         // Instruction Type Decode
         // ==========================================

         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         $is_s_instr = ($instr[6:2] ==? 5'b0100x);
         $is_b_instr = ($instr[6:2] ==? 5'b11000);
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // ==========================================
         // Immediate Decode
         // ==========================================

         $imm[31:0] =
            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12], 12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'd0;

         // ==========================================
         // Instruction Field Validity
         // ==========================================

         $rs1_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $rs2_valid =
            $is_r_instr || $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr || $is_i_instr ||
            $is_u_instr || $is_j_instr;

         $funct3_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $funct7_valid = $is_r_instr;

         // ==========================================
         // Instruction Fields
         // ==========================================

         $opcode[6:0] = $instr[6:0];
         $rs1[4:0] = $instr[19:15];
         $rs2[4:0] = $instr[24:20];
         $rd[4:0] = $instr[11:7];
         $funct3[2:0] = $instr[14:12];
         $funct7[6:0] = $instr[31:25];

         $dec_bits[10:0] =
            {$funct7[5], $funct3, $opcode};

         // ==========================================
         // Branch Instructions
         // ==========================================

         $is_beq  = ($dec_bits ==? 11'bx_000_1100011);
         $is_bne  = ($dec_bits ==? 11'bx_001_1100011);
         $is_blt  = ($dec_bits ==? 11'bx_100_1100011);
         $is_bge  = ($dec_bits ==? 11'bx_101_1100011);
         $is_bltu = ($dec_bits ==? 11'bx_110_1100011);
         $is_bgeu = ($dec_bits ==? 11'bx_111_1100011);

         // ==========================================
         // R-Type Arithmetic Instructions
         // ==========================================

         $is_add  = ($dec_bits ==? 11'b0_000_0110011);
         $is_sub  = ($dec_bits ==? 11'b1_000_0110011);
         $is_sll  = ($dec_bits ==? 11'b0_001_0110011);
         $is_slt  = ($dec_bits ==? 11'b0_010_0110011);
         $is_sltu = ($dec_bits ==? 11'b0_011_0110011);
         $is_xor  = ($dec_bits ==? 11'b0_100_0110011);
         $is_srl  = ($dec_bits ==? 11'b0_101_0110011);
         $is_sra  = ($dec_bits ==? 11'b1_101_0110011);
         $is_or   = ($dec_bits ==? 11'b0_110_0110011);
         $is_and  = ($dec_bits ==? 11'b0_111_0110011);

         // ==========================================
         // I-Type Arithmetic Instructions
         // ==========================================

         $is_addi  = ($dec_bits ==? 11'bx_000_0010011);
         $is_slli  = ($dec_bits ==? 11'b0_001_0010011);
         $is_slti  = ($dec_bits ==? 11'bx_010_0010011);
         $is_sltiu = ($dec_bits ==? 11'bx_011_0010011);
         $is_xori  = ($dec_bits ==? 11'bx_100_0010011);
         $is_srli  = ($dec_bits ==? 11'b0_101_0010011);
         $is_srai  = ($dec_bits ==? 11'b1_101_0010011);
         $is_ori   = ($dec_bits ==? 11'bx_110_0010011);
         $is_andi  = ($dec_bits ==? 11'bx_111_0010011);

         // ==========================================
         // Upper Immediate and Jump Decode
         // ==========================================

         $is_lui   = ($opcode == 7'b0110111);
         $is_auipc = ($opcode == 7'b0010111);
         $is_jal   = ($opcode == 7'b1101111);
         $is_jalr  = ($dec_bits ==? 11'bx_000_1100111);

         // ==========================================
         // Load and Store Decode
         // ==========================================

         $is_load = ($opcode == 7'b0000011);

         $is_lw = ($dec_bits ==? 11'bx_010_0000011);

         $is_sb = ($dec_bits ==? 11'bx_000_0100011);
         $is_sh = ($dec_bits ==? 11'bx_001_0100011);
         $is_sw = ($dec_bits ==? 11'bx_010_0100011);

         $is_store = $is_sb || $is_sh || $is_sw;

         `BOGUS_USE($is_store $funct3_valid $funct7_valid $is_jal $is_jalr)

      @2
         // ==========================================
         // Register File Read
         // ==========================================

         $rf_rd_en1 = $rs1_valid && !$reset;
         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_en2 = $rs2_valid && !$reset;
         $rf_rd_index2[4:0] = $rs2;

         // Branch Target PC
         $br_tgt_pc[31:0] = $pc + $imm;

      @3
         // ==========================================
         // Valid Instruction Logic
         // ==========================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br &&
            !>>1$valid_load &&
            !>>2$valid_load;

         // ==========================================
         // Register File Bypass
         // ==========================================

         $src1_value[31:0] =
            ($rs1 == 5'd0) ? 32'd0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs1)) ?
               >>1$rf_wr_data :
               $rf_rd_data1;

         $src2_value[31:0] =
            ($rs2 == 5'd0) ? 32'd0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs2)) ?
               >>1$rf_wr_data :
               $rf_rd_data2;

         // ==========================================
         // Signed Comparison
         // ==========================================

         $lt_signed =
            ($src1_value < $src2_value) ^
            ($src1_value[31] != $src2_value[31]);

         $lt_imm_signed =
            ($src1_value < $imm) ^
            ($src1_value[31] != $imm[31]);

         // ==========================================
         // Arithmetic Right Shift
         // ==========================================

         $sra_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $src2_value[4:0];

         $srai_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $imm[4:0];

         // ==========================================
         // Complete ALU Operations
         // ==========================================

         $result[31:0] =

            ($is_addi || $is_load || $is_s_instr) ?
               ($src1_value + $imm) :

            $is_add ?
               ($src1_value + $src2_value) :

            $is_sub ?
               ($src1_value - $src2_value) :

            $is_sll ?
               ($src1_value << $src2_value[4:0]) :

            $is_slli ?
               ($src1_value << $imm[4:0]) :

            $is_srl ?
               ($src1_value >> $src2_value[4:0]) :

            $is_srli ?
               ($src1_value >> $imm[4:0]) :

            $is_sra ?
               $sra_ext[31:0] :

            $is_srai ?
               $srai_ext[31:0] :

            $is_slt ?
               {31'b0, $lt_signed} :

            $is_slti ?
               {31'b0, $lt_imm_signed} :

            $is_sltu ?
               {31'b0, ($src1_value < $src2_value)} :

            $is_sltiu ?
               {31'b0, ($src1_value < $imm)} :

            $is_xor ?
               ($src1_value ^ $src2_value) :

            $is_xori ?
               ($src1_value ^ $imm) :

            $is_or ?
               ($src1_value | $src2_value) :

            $is_ori ?
               ($src1_value | $imm) :

            $is_and ?
               ($src1_value & $src2_value) :

            $is_andi ?
               ($src1_value & $imm) :

            $is_lui ?
               $imm :

            $is_auipc ?
               ($pc + $imm) :

            32'd0;

         // ==========================================
         // Branch Decision Logic
         // ==========================================

         $taken_br =

            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               $lt_signed :

            $is_bge ?
               !$lt_signed :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         $valid_taken_br = $valid && $taken_br;

         // ==========================================
         // Load Data Control
         // ==========================================

         $valid_load = $valid && $is_lw;

         $load_wb = >>2$valid_load;

         // ==========================================
         // ALU Instruction Validity
         // ==========================================

         $alu_instr =
            $is_add || $is_sub || $is_sll ||
            $is_slt || $is_sltu || $is_xor ||
            $is_srl || $is_sra || $is_or ||
            $is_and || $is_addi || $is_slli ||
            $is_slti || $is_sltiu || $is_xori ||
            $is_srli || $is_srai || $is_ori ||
            $is_andi || $is_lui || $is_auipc;

         // ==========================================
         // Register File Write
         // ==========================================

         $rf_wr_en =
            !$reset &&
            (($valid && $rd_valid &&
              !$is_load && $alu_instr &&
              ($rd != 5'd0)) ||
             ($load_wb && (>>2$rd != 5'd0)));

         $rf_wr_index[4:0] =
            $load_wb ? >>2$rd : $rd;

         $rf_wr_data[31:0] =
            $load_wb ? >>2$ld_data : $result;

         // ==========================================
         // Testbench
         // ==========================================

         $test_pass =
            $load_wb &&
            $rf_wr_en &&
            ($rf_wr_index == 5'd17) &&
            ($rf_wr_data == 32'd45);

      @4
         // ==========================================
         // Data Memory: 16 Entries, 32 Bits
         // ==========================================

         // Store Enable
         $dmem_wr_en = $valid && $is_sw;

         // Word Address
         $dmem_addr[3:0] = $result[5:2];

         // Store Data
         $dmem_wr_data[31:0] = $src2_value;

         // Load Enable
         $dmem_rd_en = $valid_load;

      @5
         // ==========================================
         // Load Data from Data Memory
         // ==========================================

         $ld_data[31:0] = $dmem_rd_data;

   // ==========================================
   // Simulation Status
   // ==========================================

   *passed = |cpu>>3$test_pass;

   *failed = (*cyc_cnt > 200) && !*passed;

   // ==========================================
   // Memory and Register File Macros
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      m4+dmem(@4)

   // CPU Visualization

   m4+cpu_viz(@5)

\SV
   endmodule
```

</details>

### Block diagram

![Complete ALU — original block diagram](06_Complete_ALU/complete_ALU_diagram.png)

### CPU visualization

![Complete ALU — original cpu visualization](06_Complete_ALU/complete_ALU_viz.png)

### Waveform

![Complete ALU — original waveform](06_Complete_ALU/complete_ALU_waveform.png)

### Simulation output

![Complete ALU — original simulation output](06_Complete_ALU/complete_ALU_simulation.png)

### Verification and observations

The program stores the sum at byte address 16 (word index 4) and loads it into x17. The test checks a write of 45 to x17. Observe ALU result and memory/writeback signals; the test does not individually exercise every ALU opcode.

---

## 07. Load Data from Data Memory

### Aim

Add word store and load, and write loaded data to the destination register.

### Theory and implementation

Effective address = rs1 + immediate. At @4, result[5:2] selects a word address; SW writes src2_value and LW enables a read. Load data at @5 is aligned with the delayed writeback selection. PC and validity logic account for a preceding load.

### Source code

- Original file: [Load_Data.v](07_Load_Data/Load_Data.v)
- Makerchip: [Open and run saved project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-096c2j)

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module
\TLV

   // ==========================================
   // Sum of Numbers from 1 to 9
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   // Store and Load Data
   m4_asm(SW, r0, r10, 10000)
   m4_asm(LW, r17, r0, 10000)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // ==========================================
         // Reset and Program Counter
         // ==========================================

         $reset = *reset;

         $pc[31:0] =
            >>1$reset ? 32'd0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>3$valid_load ? >>3$inc_pc :
            >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // ==========================================
         // Instruction Fetch
         // ==========================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // ==========================================
         // Instruction Types
         // ==========================================

         $is_i_instr = ($instr[6:2] ==? 5'b0000x) ||
                       ($instr[6:2] ==? 5'b001x0) ||
                       ($instr[6:2] ==? 5'b11001);

         $is_r_instr = ($instr[6:2] ==? 5'b01011) ||
                       ($instr[6:2] ==? 5'b011x0) ||
                       ($instr[6:2] ==? 5'b10100);

         $is_s_instr = ($instr[6:2] ==? 5'b0100x);

         $is_b_instr = ($instr[6:2] ==? 5'b11000);

         $is_u_instr = ($instr[6:2] ==? 5'b0x101);

         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // ==========================================
         // Immediate Decode
         // ==========================================

         $imm[31:0] =

            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12], 12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'd0;

         // ==========================================
         // Instruction Field Validity
         // ==========================================

         $rs1_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $rs2_valid =
            $is_r_instr || $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr || $is_i_instr ||
            $is_u_instr || $is_j_instr;

         $funct3_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $funct7_valid = $is_r_instr;

         // ==========================================
         // Instruction Fields
         // ==========================================

         $opcode[6:0] = $instr[6:0];

         $rs1[4:0] = $instr[19:15];

         $rs2[4:0] = $instr[24:20];

         $rd[4:0] = $instr[11:7];

         $funct3[2:0] = $instr[14:12];

         $funct7[6:0] = $instr[31:25];

         $dec_bits[10:0] =
            {$funct7[5], $funct3, $opcode};

         // ==========================================
         // Branch Instructions
         // ==========================================

         $is_beq  = ($dec_bits ==? 11'bx_000_1100011);
         $is_bne  = ($dec_bits ==? 11'bx_001_1100011);
         $is_blt  = ($dec_bits ==? 11'bx_100_1100011);
         $is_bge  = ($dec_bits ==? 11'bx_101_1100011);
         $is_bltu = ($dec_bits ==? 11'bx_110_1100011);
         $is_bgeu = ($dec_bits ==? 11'bx_111_1100011);

         // ==========================================
         // R-Type ALU Instructions
         // ==========================================

         $is_add  = ($dec_bits ==? 11'b0_000_0110011);
         $is_sub  = ($dec_bits ==? 11'b1_000_0110011);
         $is_sll  = ($dec_bits ==? 11'b0_001_0110011);
         $is_slt  = ($dec_bits ==? 11'b0_010_0110011);
         $is_sltu = ($dec_bits ==? 11'b0_011_0110011);
         $is_xor  = ($dec_bits ==? 11'b0_100_0110011);
         $is_srl  = ($dec_bits ==? 11'b0_101_0110011);
         $is_sra  = ($dec_bits ==? 11'b1_101_0110011);
         $is_or   = ($dec_bits ==? 11'b0_110_0110011);
         $is_and  = ($dec_bits ==? 11'b0_111_0110011);

         // ==========================================
         // I-Type ALU Instructions
         // ==========================================

         $is_addi  = ($dec_bits ==? 11'bx_000_0010011);
         $is_slli  = ($dec_bits ==? 11'b0_001_0010011);
         $is_slti  = ($dec_bits ==? 11'bx_010_0010011);
         $is_sltiu = ($dec_bits ==? 11'bx_011_0010011);
         $is_xori  = ($dec_bits ==? 11'bx_100_0010011);
         $is_srli  = ($dec_bits ==? 11'b0_101_0010011);
         $is_srai  = ($dec_bits ==? 11'b1_101_0010011);
         $is_ori   = ($dec_bits ==? 11'bx_110_0010011);
         $is_andi  = ($dec_bits ==? 11'bx_111_0010011);

         // ==========================================
         // Upper Immediate Instructions
         // ==========================================

         $is_lui   = ($opcode == 7'b0110111);
         $is_auipc = ($opcode == 7'b0010111);

         // Jump Instruction Decode
         $is_jal   = ($opcode == 7'b1101111);
         $is_jalr  = ($dec_bits ==? 11'bx_000_1100111);

         // ==========================================
         // Load and Store Instructions
         // ==========================================

         $is_load = ($opcode == 7'b0000011);

         $is_lw = ($dec_bits ==? 11'bx_010_0000011);

         $is_sb = ($dec_bits ==? 11'bx_000_0100011);
         $is_sh = ($dec_bits ==? 11'bx_001_0100011);
         $is_sw = ($dec_bits ==? 11'bx_010_0100011);

         $is_store = $is_sb || $is_sh || $is_sw;

         `BOGUS_USE($is_store $funct3_valid $funct7_valid $is_jal $is_jalr)

      @2
         // ==========================================
         // Register File Read
         // ==========================================

         $rf_rd_en1 = $rs1_valid && !$reset;

         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_en2 = $rs2_valid && !$reset;

         $rf_rd_index2[4:0] = $rs2;

         // Branch Target PC

         $br_tgt_pc[31:0] = $pc + $imm;

      @3
         // ==========================================
         // Redirect Loads and Branches
         // ==========================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br &&
            !>>1$valid_load &&
            !>>2$valid_load;

         // ==========================================
         // Register File Bypassing
         // ==========================================

         $src1_value[31:0] =
            ($rs1 == 5'd0) ? 32'd0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs1)) ?
               >>1$rf_wr_data :
               $rf_rd_data1;

         $src2_value[31:0] =
            ($rs2 == 5'd0) ? 32'd0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs2)) ?
               >>1$rf_wr_data :
               $rf_rd_data2;

         // ==========================================
         // Signed Comparison
         // ==========================================

         $lt_signed =
            ($src1_value < $src2_value) ^
            ($src1_value[31] != $src2_value[31]);

         $lt_imm_signed =
            ($src1_value < $imm) ^
            ($src1_value[31] != $imm[31]);

         // ==========================================
         // Arithmetic Right Shift
         // ==========================================

         $sra_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $src2_value[4:0];

         $srai_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $imm[4:0];

         // ==========================================
         // ALU Operations
         // ==========================================

         $result[31:0] =

            ($is_addi || $is_load || $is_s_instr) ?
               ($src1_value + $imm) :

            $is_add ?
               ($src1_value + $src2_value) :

            $is_sub ?
               ($src1_value - $src2_value) :

            $is_sll ?
               ($src1_value << $src2_value[4:0]) :

            $is_slli ?
               ($src1_value << $imm[4:0]) :

            $is_srl ?
               ($src1_value >> $src2_value[4:0]) :

            $is_srli ?
               ($src1_value >> $imm[4:0]) :

            $is_sra ?
               $sra_ext[31:0] :

            $is_srai ?
               $srai_ext[31:0] :

            $is_slt ?
               {31'b0, $lt_signed} :

            $is_slti ?
               {31'b0, $lt_imm_signed} :

            $is_sltu ?
               {31'b0, ($src1_value < $src2_value)} :

            $is_sltiu ?
               {31'b0, ($src1_value < $imm)} :

            $is_xor ?
               ($src1_value ^ $src2_value) :

            $is_xori ?
               ($src1_value ^ $imm) :

            $is_or ?
               ($src1_value | $src2_value) :

            $is_ori ?
               ($src1_value | $imm) :

            $is_and ?
               ($src1_value & $src2_value) :

            $is_andi ?
               ($src1_value & $imm) :

            $is_lui ?
               $imm :

            $is_auipc ?
               ($pc + $imm) :

            32'd0;

         // ==========================================
         // Branch Decision Logic
         // ==========================================

         $taken_br =

            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               $lt_signed :

            $is_bge ?
               !$lt_signed :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         $valid_taken_br = $valid && $taken_br;

         // ==========================================
         // Valid Load and Delayed Write Back
         // ==========================================

         $valid_load = $valid && $is_lw;

         $load_wb = >>2$valid_load;

         // ==========================================
         // ALU Instruction Validity
         // ==========================================

         $alu_instr =
            $is_add || $is_sub || $is_sll ||
            $is_slt || $is_sltu || $is_xor ||
            $is_srl || $is_sra || $is_or ||
            $is_and || $is_addi || $is_slli ||
            $is_slti || $is_sltiu || $is_xori ||
            $is_srli || $is_srai || $is_ori ||
            $is_andi || $is_lui || $is_auipc;

         // ==========================================
         // Register File Write
         // ==========================================

         $rf_wr_en =
            !$reset &&
            (($valid && $rd_valid && !$is_load &&
              $alu_instr && ($rd != 5'd0)) ||
             ($load_wb && (>>2$rd != 5'd0)));

         // Register Write Index MUX

         $rf_wr_index[4:0] =
            $load_wb ? >>2$rd : $rd;

         // Register Write Data MUX

         $rf_wr_data[31:0] =
            $load_wb ? >>2$ld_data : $result;

         // ==========================================
         // Testbench
         // ==========================================

         $test_pass =
            $load_wb &&
            $rf_wr_en &&
            ($rf_wr_index == 5'd17) &&
            ($rf_wr_data == 32'd45);

      @4
         // ==========================================
         // Data Memory Interface
         // ==========================================

         $dmem_wr_en = $valid && $is_sw;

         $dmem_addr[3:0] = $result[5:2];

         $dmem_wr_data[31:0] = $src2_value;

         $dmem_rd_en = $valid_load;

      @5
         // ==========================================
         // Load Data from Memory
         // ==========================================

         $ld_data[31:0] = $dmem_rd_data;

   // ==========================================
   // Simulation Testbench
   // ==========================================

   *passed = |cpu>>3$test_pass;

   *failed = (*cyc_cnt > 200) && !*passed;

   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      m4+dmem(@4)

   // CPU Visualization

   m4+cpu_viz(@5)

\SV
   endmodule
```

</details>

### Block diagram

![Load Data from Data Memory — original block diagram](07_Load_Data/Load_Data_diagram.png)

### CPU visualization

![Load Data from Data Memory — original cpu visualization](07_Load_Data/Load_Data_viz.png)

### Waveform

![Load Data from Data Memory — original waveform](07_Load_Data/Load_Data_waveform.png)

### Simulation output

![Load Data from Data Memory — original simulation output](07_Load_Data/Load_Data_simualtion.png)

### Verification and observations

SW and LW use byte address 16, word index 4; expected x17 = 45. Observe valid_load, dmem address, read/write enables, ld_data and rf_wr_data. The original simualtion filename is retained.

---

## 08. Redirect Loads

### Aim

Handle load latency by redirecting younger transactions and coordinating writeback.

### Theory and implementation

The source redirects PC to the load next PC and invalidates younger instructions after loads, branches and jumps. The writeback mux selects delayed data and destination. This snapshot also implements jump redirection, JAL/JALR target selection and link-address handling.

### Source code

- Original file: [redirect loads.v](08_Redirect_Loads/redirect%20loads.v)
- Makerchip: [Open and run saved project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0mRcW4)

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module

\TLV

   // ==========================================
   // Sum of Numbers from 1 to 9
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   // Store and Load Data
   m4_asm(SW, r0, r10, 100)
   m4_asm(LW, r15, r0, 100)

   // Jump to itself
   m4_asm(JAL, r7, 00000000000000000000)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // ==========================================
         // Program Counter With Jump Support
         // ==========================================

         $reset = *reset;

         $pc[31:0] =
            >>1$reset ? 32'd0 :
            >>3$valid_jump ?
               (>>3$is_jalr ?
                  >>3$jalr_tgt_pc :
                  >>3$br_tgt_pc) :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>3$valid_load ? >>3$inc_pc :
            >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // ==========================================
         // Instruction Fetch
         // ==========================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // ==========================================
         // Instruction Type Decode
         // ==========================================

         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         $is_s_instr = ($instr[6:2] ==? 5'b0100x);
         $is_b_instr = ($instr[6:2] ==? 5'b11000);
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // ==========================================
         // Immediate Decode
         // ==========================================

         $imm[31:0] =

            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12], 12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'd0;

         // ==========================================
         // Instruction Field Validity
         // ==========================================

         $rs1_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $rs2_valid =
            $is_r_instr || $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr || $is_i_instr ||
            $is_u_instr || $is_j_instr;

         $funct3_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $funct7_valid = $is_r_instr;

         // ==========================================
         // Instruction Fields
         // ==========================================

         $opcode[6:0] = $instr[6:0];

         $rs1[4:0] = $instr[19:15];
         $rs2[4:0] = $instr[24:20];
         $rd[4:0] = $instr[11:7];

         $funct3[2:0] = $instr[14:12];
         $funct7[6:0] = $instr[31:25];

         $dec_bits[10:0] =
            {$funct7[5], $funct3, $opcode};

         // ==========================================
         // Branch Instructions
         // ==========================================

         $is_beq  = ($dec_bits ==? 11'bx_000_1100011);
         $is_bne  = ($dec_bits ==? 11'bx_001_1100011);
         $is_blt  = ($dec_bits ==? 11'bx_100_1100011);
         $is_bge  = ($dec_bits ==? 11'bx_101_1100011);
         $is_bltu = ($dec_bits ==? 11'bx_110_1100011);
         $is_bgeu = ($dec_bits ==? 11'bx_111_1100011);

         // ==========================================
         // R-Type ALU Instructions
         // ==========================================

         $is_add  = ($dec_bits ==? 11'b0_000_0110011);
         $is_sub  = ($dec_bits ==? 11'b1_000_0110011);
         $is_sll  = ($dec_bits ==? 11'b0_001_0110011);
         $is_slt  = ($dec_bits ==? 11'b0_010_0110011);
         $is_sltu = ($dec_bits ==? 11'b0_011_0110011);
         $is_xor  = ($dec_bits ==? 11'b0_100_0110011);
         $is_srl  = ($dec_bits ==? 11'b0_101_0110011);
         $is_sra  = ($dec_bits ==? 11'b1_101_0110011);
         $is_or   = ($dec_bits ==? 11'b0_110_0110011);
         $is_and  = ($dec_bits ==? 11'b0_111_0110011);

         // ==========================================
         // I-Type ALU Instructions
         // ==========================================

         $is_addi  = ($dec_bits ==? 11'bx_000_0010011);
         $is_slli  = ($dec_bits ==? 11'b0_001_0010011);
         $is_slti  = ($dec_bits ==? 11'bx_010_0010011);
         $is_sltiu = ($dec_bits ==? 11'bx_011_0010011);
         $is_xori  = ($dec_bits ==? 11'bx_100_0010011);
         $is_srli  = ($dec_bits ==? 11'b0_101_0010011);
         $is_srai  = ($dec_bits ==? 11'b1_101_0010011);
         $is_ori   = ($dec_bits ==? 11'bx_110_0010011);
         $is_andi  = ($dec_bits ==? 11'bx_111_0010011);

         // Upper Immediate Instructions

         $is_lui   = ($opcode == 7'b0110111);
         $is_auipc = ($opcode == 7'b0010111);

         // ==========================================
         // Jump Instructions
         // ==========================================

         $is_jal  = ($opcode == 7'b1101111);
         $is_jalr = ($dec_bits ==? 11'bx_000_1100111);

         // ==========================================
         // Load and Store Instructions
         // ==========================================

         $is_load = ($opcode == 7'b0000011);

         $is_lw = ($dec_bits ==? 11'bx_010_0000011);

         $is_sb = ($dec_bits ==? 11'bx_000_0100011);
         $is_sh = ($dec_bits ==? 11'bx_001_0100011);
         $is_sw = ($dec_bits ==? 11'bx_010_0100011);

         $is_store = $is_sb || $is_sh || $is_sw;

         `BOGUS_USE($is_store $funct3_valid $funct7_valid)

      @2
         // ==========================================
         // Register File Read
         // ==========================================

         $rf_rd_en1 = $rs1_valid && !$reset;
         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_en2 = $rs2_valid && !$reset;
         $rf_rd_index2[4:0] = $rs2;

         // Branch and JAL Target Address

         $br_tgt_pc[31:0] = $pc + $imm;

      @3
         // ==========================================
         // Valid Instruction Logic
         // ==========================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br &&
            !>>1$valid_load &&
            !>>2$valid_load &&
            !>>1$valid_jump &&
            !>>2$valid_jump;

         // ==========================================
         // Register File Bypass
         // ==========================================

         $src1_value[31:0] =
            ($rs1 == 5'd0) ? 32'd0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs1)) ?
               >>1$rf_wr_data :
               $rf_rd_data1;

         $src2_value[31:0] =
            ($rs2 == 5'd0) ? 32'd0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs2)) ?
               >>1$rf_wr_data :
               $rf_rd_data2;

         // ==========================================
         // Jump Control Logic
         // ==========================================

         $is_jump = $is_jal || $is_jalr;

         $valid_jump = $valid && $is_jump;

         $jalr_tgt_pc[31:0] =
            ($src1_value + $imm) & 32'hfffffffe;

         // ==========================================
         // Signed Comparisons
         // ==========================================

         $lt_signed =
            ($src1_value < $src2_value) ^
            ($src1_value[31] != $src2_value[31]);

         $lt_imm_signed =
            ($src1_value < $imm) ^
            ($src1_value[31] != $imm[31]);

         // ==========================================
         // Arithmetic Right Shift
         // ==========================================

         $sra_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $src2_value[4:0];

         $srai_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $imm[4:0];

         // ==========================================
         // Complete ALU Operations
         // ==========================================

         $result[31:0] =

            ($is_addi || $is_load || $is_s_instr) ?
               ($src1_value + $imm) :

            $is_add ?
               ($src1_value + $src2_value) :

            $is_sub ?
               ($src1_value - $src2_value) :

            $is_sll ?
               ($src1_value << $src2_value[4:0]) :

            $is_slli ?
               ($src1_value << $imm[4:0]) :

            $is_srl ?
               ($src1_value >> $src2_value[4:0]) :

            $is_srli ?
               ($src1_value >> $imm[4:0]) :

            $is_sra ?
               $sra_ext[31:0] :

            $is_srai ?
               $srai_ext[31:0] :

            $is_slt ?
               {31'b0, $lt_signed} :

            $is_slti ?
               {31'b0, $lt_imm_signed} :

            $is_sltu ?
               {31'b0, ($src1_value < $src2_value)} :

            $is_sltiu ?
               {31'b0, ($src1_value < $imm)} :

            $is_xor ?
               ($src1_value ^ $src2_value) :

            $is_xori ?
               ($src1_value ^ $imm) :

            $is_or ?
               ($src1_value | $src2_value) :

            $is_ori ?
               ($src1_value | $imm) :

            $is_and ?
               ($src1_value & $src2_value) :

            $is_andi ?
               ($src1_value & $imm) :

            $is_lui ?
               $imm :

            $is_auipc ?
               ($pc + $imm) :

            $is_jump ?
               $inc_pc :

            32'd0;

         // ==========================================
         // Branch Decision
         // ==========================================

         $taken_br =

            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               $lt_signed :

            $is_bge ?
               !$lt_signed :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         $valid_taken_br = $valid && $taken_br;

         // ==========================================
         // Load Data Control
         // ==========================================

         $valid_load = $valid && $is_lw;

         $load_wb = >>2$valid_load;

         // ==========================================
         // ALU Instruction Validity
         // ==========================================

         $alu_instr =
            $is_add || $is_sub || $is_sll ||
            $is_slt || $is_sltu || $is_xor ||
            $is_srl || $is_sra || $is_or ||
            $is_and || $is_addi || $is_slli ||
            $is_slti || $is_sltiu || $is_xori ||
            $is_srli || $is_srai || $is_ori ||
            $is_andi || $is_lui || $is_auipc ||
            $is_jump;

         // ==========================================
         // Register File Write
         // ==========================================

         $rf_wr_en =
            !$reset &&
            (($valid && $rd_valid &&
              !$is_load && $alu_instr &&
              ($rd != 5'd0)) ||
             ($load_wb && (>>2$rd != 5'd0)));

         $rf_wr_index[4:0] =
            $load_wb ? >>2$rd : $rd;

         $rf_wr_data[31:0] =
            $load_wb ? >>2$ld_data : $result;

      @4
         // ==========================================
         // Data Memory Read and Write
         // ==========================================

         $dmem_wr_en = $valid && $is_sw;

         $dmem_addr[3:0] = $result[5:2];

         $dmem_wr_data[31:0] = $src2_value;

         $dmem_rd_en = $valid_load;

      @5
         // ==========================================
         // Load Data
         // ==========================================

         $ld_data[31:0] = $dmem_rd_data;

   // ==========================================
   // Testbench
   // ==========================================

   *passed = (|cpu/xreg[15]>>5$value == 32'd45) &&
             (|cpu/xreg[7]>>5$value == 32'd44);

   *failed = (*cyc_cnt > 200) && !*passed;

   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      m4+dmem(@4)

   // CPU Visualization

   m4+cpu_viz(@5)

\SV
   endmodule
```

</details>

### Block diagram

![Redirect Loads — original block diagram](08_Redirect_Loads/redirect%20loads_diagram.png)

### CPU visualization

![Redirect Loads — original cpu visualization](08_Redirect_Loads/redirect%20loads_viz.png)

### Waveform

![Redirect Loads — original waveform](08_Redirect_Loads/redirect%20loads_waveform.png)

### Simulation output

![Redirect Loads — original simulation output](08_Redirect_Loads/redirect%20loads_simulation.png)

### Verification and observations

The test stores 45 at byte address 4 and reloads into x15. JAL at byte address 40 jumps to itself; x7 is expected to contain 44. Pass checks x15 = 45 and x7 = 44. Observe valid_load, load_wb, valid_jump and PC.

---

## 09. Load Data — Compact Implementation

### Aim

Study a compact load-control and delayed-writeback implementation.

### Theory and implementation

A compact load path would coordinate validity, address generation, read timing and delayed destination selection. The saved source instead contains the complete decode/ALU snapshot, bypassing and branch invalidation, without an active data-memory macro.

### Source code

- Original file: [load_data_compact.v](09_Load_Data_Compact/load_data_compact.v)
- Makerchip: [Open and run saved project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0nQc3q)

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module



\TLV

   // ==========================================
   // RISC-V MYTH Workshop
   // Day 5 - Complete ALU
   // ==========================================

   // ==========================================
   // Sum of 1 to 9 Program
   // Expected Result = 45
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu

      @0

         // =====================================
         // Reset and Program Counter
         // =====================================

         $reset = *reset;

         $pc[31:0] =
            >>1$reset ? 32'b0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

      @1

         // =====================================
         // Instruction Fetch
         // =====================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // =====================================
         // Instruction Type Decode
         // =====================================

         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         $is_s_instr =
            ($instr[6:2] ==? 5'b0100x);

         $is_b_instr =
            ($instr[6:2] ==? 5'b11000);

         $is_u_instr =
            ($instr[6:2] ==? 5'b0x101);

         $is_j_instr =
            ($instr[6:2] ==? 5'b11011);

         // =====================================
         // Immediate Decode
         // =====================================

         $imm[31:0] =

            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12], 12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'b0;

         // =====================================
         // Instruction Field Validity
         // =====================================

         $rs1_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rs2_valid =
            $is_r_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_u_instr ||
            $is_j_instr;

         $funct3_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $funct7_valid = $is_r_instr;

         // =====================================
         // Instruction Fields
         // =====================================

         $opcode[6:0] = $instr[6:0];

         $rs1[4:0] = $instr[19:15];

         $rs2[4:0] = $instr[24:20];

         $rd[4:0] = $instr[11:7];

         $funct3[2:0] = $instr[14:12];

         $funct7[6:0] = $instr[31:25];

         // =====================================
         // Complete Instruction Decode
         // =====================================

         $dec_bits[10:0] =
            {$funct7[5], $funct3, $opcode};

         // Branch Instructions

         $is_beq =
            $dec_bits ==? 11'bx_000_1100011;

         $is_bne =
            $dec_bits ==? 11'bx_001_1100011;

         $is_blt =
            $dec_bits ==? 11'bx_100_1100011;

         $is_bge =
            $dec_bits ==? 11'bx_101_1100011;

         $is_bltu =
            $dec_bits ==? 11'bx_110_1100011;

         $is_bgeu =
            $dec_bits ==? 11'bx_111_1100011;

         // Immediate Arithmetic Instructions

         $is_addi =
            $dec_bits ==? 11'bx_000_0010011;

         $is_slti =
            $dec_bits ==? 11'bx_010_0010011;

         $is_sltiu =
            $dec_bits ==? 11'bx_011_0010011;

         $is_xori =
            $dec_bits ==? 11'bx_100_0010011;

         $is_ori =
            $dec_bits ==? 11'bx_110_0010011;

         $is_andi =
            $dec_bits ==? 11'bx_111_0010011;

         $is_slli =
            $dec_bits ==? 11'b0_001_0010011;

         $is_srli =
            $dec_bits ==? 11'b0_101_0010011;

         $is_srai =
            $dec_bits ==? 11'b1_101_0010011;

         // Register Arithmetic Instructions

         $is_add =
            $dec_bits ==? 11'b0_000_0110011;

         $is_sub =
            $dec_bits ==? 11'b1_000_0110011;

         $is_sll =
            $dec_bits ==? 11'b0_001_0110011;

         $is_slt =
            $dec_bits ==? 11'b0_010_0110011;

         $is_sltu =
            $dec_bits ==? 11'b0_011_0110011;

         $is_xor =
            $dec_bits ==? 11'b0_100_0110011;

         $is_srl =
            $dec_bits ==? 11'b0_101_0110011;

         $is_sra =
            $dec_bits ==? 11'b1_101_0110011;

         $is_or =
            $dec_bits ==? 11'b0_110_0110011;

         $is_and =
            $dec_bits ==? 11'b0_111_0110011;

         // Upper Immediate Instructions

         $is_lui =
            $opcode == 7'b0110111;

         $is_auipc =
            $opcode == 7'b0010111;

         // Jump Instructions

         $is_jal =
            $opcode == 7'b1101111;

         $is_jalr =
            $dec_bits ==? 11'bx_000_1100111;

         // Load Instruction

         $is_load =
            $opcode == 7'b0000011;

         // Store Instructions

         $is_sb =
            $dec_bits ==? 11'bx_000_0100011;

         $is_sh =
            $dec_bits ==? 11'bx_001_0100011;

         $is_sw =
            $dec_bits ==? 11'bx_010_0100011;

         $is_store =
            $is_sb || $is_sh || $is_sw;

         // Suppress warnings for signals
         // reserved for subsequent labs.

         `BOGUS_USE($is_store $funct3_valid $funct7_valid)

      @2

         // =====================================
         // Register File Read
         // =====================================

         $rf_rd_en1 = $rs1_valid;

         $rf_rd_en2 = $rs2_valid;

         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_index2[4:0] = $rs2;

         // Branch Target Address

         $br_tgt_pc[31:0] = $pc + $imm;

      @3

         // =====================================
         // Valid Signal Generation
         // =====================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br;

         // =====================================
         // Register File Bypass
         // =====================================

         $src1_value[31:0] =
            ($rs1 == 5'd0) ? 32'b0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs1)) ?
               >>1$result :
               $rf_rd_data1;

         $src2_value[31:0] =
            ($rs2 == 5'd0) ? 32'b0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs2)) ?
               >>1$result :
               $rf_rd_data2;

         // =====================================
         // Unsigned Comparison Results
         // =====================================

         $sltu_rslt[31:0] =
            {31'b0, ($src1_value < $src2_value)};

         $sltiu_rslt[31:0] =
            {31'b0, ($src1_value < $imm)};

         // =====================================
         // Arithmetic Right Shift Results
         // =====================================

         $sra_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $src2_value[4:0];

         $srai_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $imm[4:0];

         // =====================================
         // Complete ALU
         // =====================================

         $result[31:0] =

            // Arithmetic Operations

            $is_add ?
               ($src1_value + $src2_value) :

            $is_addi ?
               ($src1_value + $imm) :

            $is_sub ?
               ($src1_value - $src2_value) :

            // Logical AND

            $is_and ?
               ($src1_value & $src2_value) :

            $is_andi ?
               ($src1_value & $imm) :

            // Logical OR

            $is_or ?
               ($src1_value | $src2_value) :

            $is_ori ?
               ($src1_value | $imm) :

            // Logical XOR

            $is_xor ?
               ($src1_value ^ $src2_value) :

            $is_xori ?
               ($src1_value ^ $imm) :

            // Logical Left Shift

            $is_sll ?
               ($src1_value << $src2_value[4:0]) :

            $is_slli ?
               ($src1_value << $imm[4:0]) :

            // Logical Right Shift

            $is_srl ?
               ($src1_value >> $src2_value[4:0]) :

            $is_srli ?
               ($src1_value >> $imm[4:0]) :

            // Arithmetic Right Shift

            $is_sra ?
               $sra_ext[31:0] :

            $is_srai ?
               $srai_ext[31:0] :

            // Unsigned Comparisons

            $is_sltu ?
               $sltu_rslt :

            $is_sltiu ?
               $sltiu_rslt :

            // Signed Comparisons

            $is_slt ?
               (($src1_value[31] ==
                 $src2_value[31]) ?
                  $sltu_rslt :
                  {31'b0, $src1_value[31]}) :

            $is_slti ?
               (($src1_value[31] ==
                 $imm[31]) ?
                  $sltiu_rslt :
                  {31'b0, $src1_value[31]}) :

            // Upper Immediate Instructions

            $is_lui ?
               $imm :

            $is_auipc ?
               ($pc + $imm) :

            // Jump Return Address

            $is_jal ?
               ($pc + 32'd4) :

            $is_jalr ?
               ($pc + 32'd4) :

            32'b0;

         // =====================================
         // Branch Condition Evaluation
         // =====================================

         $signed = $is_blt || $is_bge;

         `BOGUS_USE($signed)

         $taken_br =

            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  $src1_value[31] :
                  ($src1_value < $src2_value)) :

            $is_bge ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  !$src1_value[31] :
                  ($src1_value >= $src2_value)) :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         $valid_taken_br = $valid && $taken_br;

         // =====================================
         // Register File Write Back
         // =====================================

         $alu_instr =
            $is_add  || $is_addi ||
            $is_sub  ||
            $is_and  || $is_andi ||
            $is_or   || $is_ori ||
            $is_xor  || $is_xori ||
            $is_sll  || $is_slli ||
            $is_srl  || $is_srli ||
            $is_sra  || $is_srai ||
            $is_slt  || $is_slti ||
            $is_sltu || $is_sltiu ||
            $is_lui  || $is_auipc ||
            $is_jal  || $is_jalr;

         $rf_wr_en =
            $valid &&
            $rd_valid &&
            !$is_load &&
            $alu_instr &&
            ($rd != 5'd0);

         $rf_wr_index[4:0] = $rd;

         $rf_wr_data[31:0] = $result;

         // =====================================
         // Testbench Result Verification
         // =====================================

         $test_pass =
            $rf_wr_en &&
            ($rf_wr_index == 5'd10) &&
            ($rf_wr_data == 32'd45);

   // ==========================================
   // Testbench
   // ==========================================

   *passed = |cpu>>3$test_pass;

   *failed = *cyc_cnt > 200;

   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      //m4+dmem(@4)

   m4+cpu_viz(@4)

\SV
   endmodule
```

</details>

### Block diagram

![Load Data — Compact Implementation — original block diagram](09_Load_Data_Compact/load_data_compact_diagram.png)

### CPU visualization

![Load Data — Compact Implementation — original cpu visualization](09_Load_Data_Compact/load_data_compact_viz.png)

### Waveform

![Load Data — Compact Implementation — original waveform](09_Load_Data_Compact/load_data_compact_waveform.png)

### Simulation output

![Load Data — Compact Implementation — original simulation output](09_Load_Data_Compact/load_data_compact_simulation.png)

### Verification and observations

Review the supplied screenshots and linked project. The preserved source checks x10 = 45 and is identical to complete_instruction_decode.v, with no active SW/LW program.

---

## 10. Load and Store in the Test Program

### Aim

Verify storage and retrieval of a computed value in a different architectural register.

### Theory and implementation

The intended procedure is to compute the sum, store with SW, reload with LW and compare to 45. Load_Data.v and redirect loads.v include examples. This particular saved file instead contains a sum-only program with broader decode and ALU logic.

### Source code

- Original file: [load_store_in_program.v](10_Load_Store_in_Program/load_store_in_program.v)
- Makerchip: Exact saved project URL not supplied; use the original source.

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module



\TLV

   // ==========================================
   // RISC-V MYTH Workshop
   // Day 5 - Complete ALU
   // ==========================================

   // ==========================================
   // Sum of 1 to 9 Program
   // Expected Result = 45
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu

      @0

         // =====================================
         // Reset and Program Counter
         // =====================================

         $reset = *reset;

         $pc[31:0] =
            >>1$reset ? 32'b0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

      @1

         // =====================================
         // Instruction Fetch
         // =====================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // =====================================
         // Instruction Type Decode
         // =====================================

         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         $is_s_instr =
            ($instr[6:2] ==? 5'b0100x);

         $is_b_instr =
            ($instr[6:2] ==? 5'b11000);

         $is_u_instr =
            ($instr[6:2] ==? 5'b0x101);

         $is_j_instr =
            ($instr[6:2] ==? 5'b11011);

         // =====================================
         // Immediate Decode
         // =====================================

         $imm[31:0] =

            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12], 12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'b0;

         // =====================================
         // Instruction Field Validity
         // =====================================

         $rs1_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rs2_valid =
            $is_r_instr ||
            $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_u_instr ||
            $is_j_instr;

         $funct3_valid =
            $is_r_instr ||
            $is_i_instr ||
            $is_s_instr ||
            $is_b_instr;

         $funct7_valid = $is_r_instr;

         // =====================================
         // Instruction Fields
         // =====================================

         $opcode[6:0] = $instr[6:0];

         $rs1[4:0] = $instr[19:15];

         $rs2[4:0] = $instr[24:20];

         $rd[4:0] = $instr[11:7];

         $funct3[2:0] = $instr[14:12];

         $funct7[6:0] = $instr[31:25];

         // =====================================
         // Complete Instruction Decode
         // =====================================

         $dec_bits[10:0] =
            {$funct7[5], $funct3, $opcode};

         // Branch Instructions

         $is_beq =
            $dec_bits ==? 11'bx_000_1100011;

         $is_bne =
            $dec_bits ==? 11'bx_001_1100011;

         $is_blt =
            $dec_bits ==? 11'bx_100_1100011;

         $is_bge =
            $dec_bits ==? 11'bx_101_1100011;

         $is_bltu =
            $dec_bits ==? 11'bx_110_1100011;

         $is_bgeu =
            $dec_bits ==? 11'bx_111_1100011;

         // Immediate Arithmetic Instructions

         $is_addi =
            $dec_bits ==? 11'bx_000_0010011;

         $is_slti =
            $dec_bits ==? 11'bx_010_0010011;

         $is_sltiu =
            $dec_bits ==? 11'bx_011_0010011;

         $is_xori =
            $dec_bits ==? 11'bx_100_0010011;

         $is_ori =
            $dec_bits ==? 11'bx_110_0010011;

         $is_andi =
            $dec_bits ==? 11'bx_111_0010011;

         $is_slli =
            $dec_bits ==? 11'b0_001_0010011;

         $is_srli =
            $dec_bits ==? 11'b0_101_0010011;

         $is_srai =
            $dec_bits ==? 11'b1_101_0010011;

         // Register Arithmetic Instructions

         $is_add =
            $dec_bits ==? 11'b0_000_0110011;

         $is_sub =
            $dec_bits ==? 11'b1_000_0110011;

         $is_sll =
            $dec_bits ==? 11'b0_001_0110011;

         $is_slt =
            $dec_bits ==? 11'b0_010_0110011;

         $is_sltu =
            $dec_bits ==? 11'b0_011_0110011;

         $is_xor =
            $dec_bits ==? 11'b0_100_0110011;

         $is_srl =
            $dec_bits ==? 11'b0_101_0110011;

         $is_sra =
            $dec_bits ==? 11'b1_101_0110011;

         $is_or =
            $dec_bits ==? 11'b0_110_0110011;

         $is_and =
            $dec_bits ==? 11'b0_111_0110011;

         // Upper Immediate Instructions

         $is_lui =
            $opcode == 7'b0110111;

         $is_auipc =
            $opcode == 7'b0010111;

         // Jump Instructions

         $is_jal =
            $opcode == 7'b1101111;

         $is_jalr =
            $dec_bits ==? 11'bx_000_1100111;

         // Load Instruction

         $is_load =
            $opcode == 7'b0000011;

         // Store Instructions

         $is_sb =
            $dec_bits ==? 11'bx_000_0100011;

         $is_sh =
            $dec_bits ==? 11'bx_001_0100011;

         $is_sw =
            $dec_bits ==? 11'bx_010_0100011;

         $is_store =
            $is_sb || $is_sh || $is_sw;

         // Suppress warnings for signals
         // reserved for subsequent labs.

         `BOGUS_USE($is_store $funct3_valid $funct7_valid)

      @2

         // =====================================
         // Register File Read
         // =====================================

         $rf_rd_en1 = $rs1_valid;

         $rf_rd_en2 = $rs2_valid;

         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_index2[4:0] = $rs2;

         // Branch Target Address

         $br_tgt_pc[31:0] = $pc + $imm;

      @3

         // =====================================
         // Valid Signal Generation
         // =====================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br;

         // =====================================
         // Register File Bypass
         // =====================================

         $src1_value[31:0] =
            ($rs1 == 5'd0) ? 32'b0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs1)) ?
               >>1$result :
               $rf_rd_data1;

         $src2_value[31:0] =
            ($rs2 == 5'd0) ? 32'b0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs2)) ?
               >>1$result :
               $rf_rd_data2;

         // =====================================
         // Unsigned Comparison Results
         // =====================================

         $sltu_rslt[31:0] =
            {31'b0, ($src1_value < $src2_value)};

         $sltiu_rslt[31:0] =
            {31'b0, ($src1_value < $imm)};

         // =====================================
         // Arithmetic Right Shift Results
         // =====================================

         $sra_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $src2_value[4:0];

         $srai_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $imm[4:0];

         // =====================================
         // Complete ALU
         // =====================================

         $result[31:0] =

            // Arithmetic Operations

            $is_add ?
               ($src1_value + $src2_value) :

            $is_addi ?
               ($src1_value + $imm) :

            $is_sub ?
               ($src1_value - $src2_value) :

            // Logical AND

            $is_and ?
               ($src1_value & $src2_value) :

            $is_andi ?
               ($src1_value & $imm) :

            // Logical OR

            $is_or ?
               ($src1_value | $src2_value) :

            $is_ori ?
               ($src1_value | $imm) :

            // Logical XOR

            $is_xor ?
               ($src1_value ^ $src2_value) :

            $is_xori ?
               ($src1_value ^ $imm) :

            // Logical Left Shift

            $is_sll ?
               ($src1_value << $src2_value[4:0]) :

            $is_slli ?
               ($src1_value << $imm[4:0]) :

            // Logical Right Shift

            $is_srl ?
               ($src1_value >> $src2_value[4:0]) :

            $is_srli ?
               ($src1_value >> $imm[4:0]) :

            // Arithmetic Right Shift

            $is_sra ?
               $sra_ext[31:0] :

            $is_srai ?
               $srai_ext[31:0] :

            // Unsigned Comparisons

            $is_sltu ?
               $sltu_rslt :

            $is_sltiu ?
               $sltiu_rslt :

            // Signed Comparisons

            $is_slt ?
               (($src1_value[31] ==
                 $src2_value[31]) ?
                  $sltu_rslt :
                  {31'b0, $src1_value[31]}) :

            $is_slti ?
               (($src1_value[31] ==
                 $imm[31]) ?
                  $sltiu_rslt :
                  {31'b0, $src1_value[31]}) :

            // Upper Immediate Instructions

            $is_lui ?
               $imm :

            $is_auipc ?
               ($pc + $imm) :

            // Jump Return Address

            $is_jal ?
               ($pc + 32'd4) :

            $is_jalr ?
               ($pc + 32'd4) :

            32'b0;

         // =====================================
         // Branch Condition Evaluation
         // =====================================

         $signed = $is_blt || $is_bge;

         `BOGUS_USE($signed)

         $taken_br =

            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  $src1_value[31] :
                  ($src1_value < $src2_value)) :

            $is_bge ?
               (($src1_value[31] !=
                 $src2_value[31]) ?
                  !$src1_value[31] :
                  ($src1_value >= $src2_value)) :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         $valid_taken_br = $valid && $taken_br;

         // =====================================
         // Register File Write Back
         // =====================================

         $alu_instr =
            $is_add  || $is_addi ||
            $is_sub  ||
            $is_and  || $is_andi ||
            $is_or   || $is_ori ||
            $is_xor  || $is_xori ||
            $is_sll  || $is_slli ||
            $is_srl  || $is_srli ||
            $is_sra  || $is_srai ||
            $is_slt  || $is_slti ||
            $is_sltu || $is_sltiu ||
            $is_lui  || $is_auipc ||
            $is_jal  || $is_jalr;

         $rf_wr_en =
            $valid &&
            $rd_valid &&
            !$is_load &&
            $alu_instr &&
            ($rd != 5'd0);

         $rf_wr_index[4:0] = $rd;

         $rf_wr_data[31:0] = $result;

         // =====================================
         // Testbench Result Verification
         // =====================================

         $test_pass =
            $rf_wr_en &&
            ($rf_wr_index == 5'd10) &&
            ($rf_wr_data == 32'd45);

   // ==========================================
   // Testbench
   // ==========================================

   *passed = |cpu>>3$test_pass;

   *failed = *cyc_cnt > 200;

   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      //m4+dmem(@4)

   m4+cpu_viz(@4)

\SV
   endmodule
```

</details>

### Block diagram

![Load and Store in the Test Program — original block diagram](10_Load_Store_in_Program/load_store_in_program_diagram.png)

### CPU visualization

![Load and Store in the Test Program — original cpu visualization](10_Load_Store_in_Program/load_store_in_program_viz.png)

### Waveform

![Load and Store in the Test Program — original waveform](10_Load_Store_in_Program/load_store_in_program_waveform.png)

### Simulation output

![Load and Store in the Test Program — original simulation output](10_Load_Store_in_Program/load_store_in_program_simulation.png)

### Verification and observations

Review the four original screenshots. This source is identical to complete_instruction_decode.v and load_data_compact.v, and tests a write of 45 to x10 rather than a memory transaction.

---

## 11. Jump Instructions (JAL / JALR)

### Aim

Study unconditional control transfer and link-address writeback.

### Theory and implementation

JAL targets PC + immediate; JALR targets rs1 + immediate with bit 0 cleared. Both normally write PC + 4 to rd. The saved Jumps.v contains jump decode signals, but the PC mux implements only branch and load redirects. It includes word-load/store and delayed load writeback.

### Source code

- Original file: [Jumps.v](11_Jumps/Jumps.v)
- Makerchip: [Open and run saved project](https://myth.makerchip.com/v244/ide/~0rkf0cM0/p-0kQc5x)

<details>
<summary>View complete original TL-Verilog code</summary>

```systemverilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_include_lib(['https://raw.githubusercontent.com/BalaDhinesh/RISC-V_MYTH_Workshop/master/tlv_lib/risc-v_shell_lib.tlv'])

\SV
   m4_makerchip_module

\TLV

   // ==========================================
   // Sum of Numbers from 1 to 9
   // ==========================================

   m4_asm(ADD, r10, r0, r0)
   m4_asm(ADD, r14, r10, r0)
   m4_asm(ADDI, r12, r10, 1010)
   m4_asm(ADD, r13, r10, r0)

   // Loop
   m4_asm(ADD, r14, r13, r14)
   m4_asm(ADDI, r13, r13, 1)
   m4_asm(BLT, r13, r12, 1111111111000)
   m4_asm(ADD, r10, r14, r0)

   // Store final result at byte address 4
   m4_asm(SW, r0, r10, 100)

   // Load final result into x15
   m4_asm(LW, r15, r0, 100)

   m4_define_hier(['M4_IMEM'], M4_NUM_INSTRS)

   |cpu
      @0
         // ==========================================
         // Program Counter and Load Redirect
         // ==========================================

         $reset = *reset;

         $pc[31:0] =
            >>1$reset ? 32'd0 :
            >>3$valid_taken_br ? >>3$br_tgt_pc :
            >>3$valid_load ? >>3$inc_pc :
            >>1$inc_pc;

         $inc_pc[31:0] = $pc + 32'd4;

      @1
         // ==========================================
         // Instruction Fetch
         // ==========================================

         $imem_rd_en = !$reset;

         $imem_rd_addr[M4_IMEM_INDEX_CNT-1:0] =
            $pc[M4_IMEM_INDEX_CNT+1:2];

         $instr[31:0] = $imem_rd_data;

         // ==========================================
         // Instruction Type Decode
         // ==========================================

         $is_i_instr =
            ($instr[6:2] ==? 5'b0000x) ||
            ($instr[6:2] ==? 5'b001x0) ||
            ($instr[6:2] ==? 5'b11001);

         $is_r_instr =
            ($instr[6:2] ==? 5'b01011) ||
            ($instr[6:2] ==? 5'b011x0) ||
            ($instr[6:2] ==? 5'b10100);

         $is_s_instr = ($instr[6:2] ==? 5'b0100x);
         $is_b_instr = ($instr[6:2] ==? 5'b11000);
         $is_u_instr = ($instr[6:2] ==? 5'b0x101);
         $is_j_instr = ($instr[6:2] ==? 5'b11011);

         // ==========================================
         // Immediate Decode
         // ==========================================

         $imm[31:0] =

            $is_i_instr ?
               {{21{$instr[31]}},
                 $instr[30:20]} :

            $is_s_instr ?
               {{21{$instr[31]}},
                 $instr[30:25],
                 $instr[11:7]} :

            $is_b_instr ?
               {{20{$instr[31]}},
                 $instr[7],
                 $instr[30:25],
                 $instr[11:8],
                 1'b0} :

            $is_u_instr ?
               {$instr[31:12], 12'b0} :

            $is_j_instr ?
               {{12{$instr[31]}},
                 $instr[19:12],
                 $instr[20],
                 $instr[30:21],
                 1'b0} :

            32'd0;

         // ==========================================
         // Instruction Field Validity
         // ==========================================

         $rs1_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $rs2_valid =
            $is_r_instr || $is_s_instr ||
            $is_b_instr;

         $rd_valid =
            $is_r_instr || $is_i_instr ||
            $is_u_instr || $is_j_instr;

         $funct3_valid =
            $is_r_instr || $is_i_instr ||
            $is_s_instr || $is_b_instr;

         $funct7_valid = $is_r_instr;

         // ==========================================
         // Instruction Fields
         // ==========================================

         $opcode[6:0] = $instr[6:0];
         $rs1[4:0] = $instr[19:15];
         $rs2[4:0] = $instr[24:20];
         $rd[4:0] = $instr[11:7];
         $funct3[2:0] = $instr[14:12];
         $funct7[6:0] = $instr[31:25];

         $dec_bits[10:0] =
            {$funct7[5], $funct3, $opcode};

         // ==========================================
         // Branch Instructions
         // ==========================================

         $is_beq  = ($dec_bits ==? 11'bx_000_1100011);
         $is_bne  = ($dec_bits ==? 11'bx_001_1100011);
         $is_blt  = ($dec_bits ==? 11'bx_100_1100011);
         $is_bge  = ($dec_bits ==? 11'bx_101_1100011);
         $is_bltu = ($dec_bits ==? 11'bx_110_1100011);
         $is_bgeu = ($dec_bits ==? 11'bx_111_1100011);

         // ==========================================
         // R-Type ALU Instructions
         // ==========================================

         $is_add  = ($dec_bits ==? 11'b0_000_0110011);
         $is_sub  = ($dec_bits ==? 11'b1_000_0110011);
         $is_sll  = ($dec_bits ==? 11'b0_001_0110011);
         $is_slt  = ($dec_bits ==? 11'b0_010_0110011);
         $is_sltu = ($dec_bits ==? 11'b0_011_0110011);
         $is_xor  = ($dec_bits ==? 11'b0_100_0110011);
         $is_srl  = ($dec_bits ==? 11'b0_101_0110011);
         $is_sra  = ($dec_bits ==? 11'b1_101_0110011);
         $is_or   = ($dec_bits ==? 11'b0_110_0110011);
         $is_and  = ($dec_bits ==? 11'b0_111_0110011);

         // ==========================================
         // I-Type ALU Instructions
         // ==========================================

         $is_addi  = ($dec_bits ==? 11'bx_000_0010011);
         $is_slli  = ($dec_bits ==? 11'b0_001_0010011);
         $is_slti  = ($dec_bits ==? 11'bx_010_0010011);
         $is_sltiu = ($dec_bits ==? 11'bx_011_0010011);
         $is_xori  = ($dec_bits ==? 11'bx_100_0010011);
         $is_srli  = ($dec_bits ==? 11'b0_101_0010011);
         $is_srai  = ($dec_bits ==? 11'b1_101_0010011);
         $is_ori   = ($dec_bits ==? 11'bx_110_0010011);
         $is_andi  = ($dec_bits ==? 11'bx_111_0010011);

         // ==========================================
         // Upper Immediate and Jump Decode
         // ==========================================

         $is_lui   = ($opcode == 7'b0110111);
         $is_auipc = ($opcode == 7'b0010111);
         $is_jal   = ($opcode == 7'b1101111);
         $is_jalr  = ($dec_bits ==? 11'bx_000_1100111);

         // ==========================================
         // Load and Store Instructions
         // ==========================================

         $is_load = ($opcode == 7'b0000011);

         $is_lw = ($dec_bits ==? 11'bx_010_0000011);

         $is_sb = ($dec_bits ==? 11'bx_000_0100011);
         $is_sh = ($dec_bits ==? 11'bx_001_0100011);
         $is_sw = ($dec_bits ==? 11'bx_010_0100011);

         $is_store = $is_sb || $is_sh || $is_sw;

         `BOGUS_USE($is_store $funct3_valid $funct7_valid $is_jal $is_jalr)

      @2
         // ==========================================
         // Register File Read
         // ==========================================

         $rf_rd_en1 = $rs1_valid && !$reset;
         $rf_rd_index1[4:0] = $rs1;

         $rf_rd_en2 = $rs2_valid && !$reset;
         $rf_rd_index2[4:0] = $rs2;

         // Branch Target PC

         $br_tgt_pc[31:0] = $pc + $imm;

      @3
         // ==========================================
         // Valid Instruction Logic
         // ==========================================

         $valid =
            !$reset &&
            !>>1$valid_taken_br &&
            !>>2$valid_taken_br &&
            !>>1$valid_load &&
            !>>2$valid_load;

         // ==========================================
         // Register File Bypassing
         // ==========================================

         $src1_value[31:0] =
            ($rs1 == 5'd0) ? 32'd0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs1)) ?
               >>1$rf_wr_data :
               $rf_rd_data1;

         $src2_value[31:0] =
            ($rs2 == 5'd0) ? 32'd0 :
            (>>1$rf_wr_en &&
             (>>1$rf_wr_index == $rs2)) ?
               >>1$rf_wr_data :
               $rf_rd_data2;

         // ==========================================
         // Signed Comparison
         // ==========================================

         $lt_signed =
            ($src1_value < $src2_value) ^
            ($src1_value[31] != $src2_value[31]);

         $lt_imm_signed =
            ($src1_value < $imm) ^
            ($src1_value[31] != $imm[31]);

         // ==========================================
         // Arithmetic Right Shift
         // ==========================================

         $sra_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $src2_value[4:0];

         $srai_ext[63:0] =
            {{32{$src1_value[31]}}, $src1_value}
            >> $imm[4:0];

         // ==========================================
         // Complete ALU Operations
         // ==========================================

         $result[31:0] =

            ($is_addi || $is_load || $is_s_instr) ?
               ($src1_value + $imm) :

            $is_add ?
               ($src1_value + $src2_value) :

            $is_sub ?
               ($src1_value - $src2_value) :

            $is_sll ?
               ($src1_value << $src2_value[4:0]) :

            $is_slli ?
               ($src1_value << $imm[4:0]) :

            $is_srl ?
               ($src1_value >> $src2_value[4:0]) :

            $is_srli ?
               ($src1_value >> $imm[4:0]) :

            $is_sra ?
               $sra_ext[31:0] :

            $is_srai ?
               $srai_ext[31:0] :

            $is_slt ?
               {31'b0, $lt_signed} :

            $is_slti ?
               {31'b0, $lt_imm_signed} :

            $is_sltu ?
               {31'b0, ($src1_value < $src2_value)} :

            $is_sltiu ?
               {31'b0, ($src1_value < $imm)} :

            $is_xor ?
               ($src1_value ^ $src2_value) :

            $is_xori ?
               ($src1_value ^ $imm) :

            $is_or ?
               ($src1_value | $src2_value) :

            $is_ori ?
               ($src1_value | $imm) :

            $is_and ?
               ($src1_value & $src2_value) :

            $is_andi ?
               ($src1_value & $imm) :

            $is_lui ?
               $imm :

            $is_auipc ?
               ($pc + $imm) :

            32'd0;

         // ==========================================
         // Branch Decision
         // ==========================================

         $taken_br =

            $is_beq ?
               ($src1_value == $src2_value) :

            $is_bne ?
               ($src1_value != $src2_value) :

            $is_blt ?
               $lt_signed :

            $is_bge ?
               !$lt_signed :

            $is_bltu ?
               ($src1_value < $src2_value) :

            $is_bgeu ?
               ($src1_value >= $src2_value) :

            1'b0;

         $valid_taken_br = $valid && $taken_br;

         // ==========================================
         // Load Instruction Control
         // ==========================================

         $valid_load = $valid && $is_lw;

         $load_wb = >>2$valid_load;

         // ==========================================
         // ALU Instruction Validity
         // ==========================================

         $alu_instr =
            $is_add || $is_sub || $is_sll ||
            $is_slt || $is_sltu || $is_xor ||
            $is_srl || $is_sra || $is_or ||
            $is_and || $is_addi || $is_slli ||
            $is_slti || $is_sltiu || $is_xori ||
            $is_srli || $is_srai || $is_ori ||
            $is_andi || $is_lui || $is_auipc;

         // ==========================================
         // Register File Write
         // ==========================================

         $rf_wr_en =
            !$reset &&
            (($valid && $rd_valid &&
              !$is_load && $alu_instr &&
              ($rd != 5'd0)) ||
             ($load_wb && (>>2$rd != 5'd0)));

         // Register Write Index MUX

         $rf_wr_index[4:0] =
            $load_wb ? >>2$rd : $rd;

         // Register Write Data MUX

         $rf_wr_data[31:0] =
            $load_wb ? >>2$ld_data : $result;

      @4
         // ==========================================
         // Data Memory Read and Write
         // ==========================================

         $dmem_wr_en = $valid && $is_sw;

         $dmem_addr[3:0] = $result[5:2];

         $dmem_wr_data[31:0] = $src2_value;

         $dmem_rd_en = $valid_load;

      @5
         // ==========================================
         // Load Data
         // ==========================================

         $ld_data[31:0] = $dmem_rd_data;

   // ==========================================
   // Testbench: Check Register x15
   // ==========================================

   *passed = (|cpu/xreg[15]>>5$value == 32'd45);

   *failed = (*cyc_cnt > 200) && !*passed;

   // ==========================================
   // Macro Instantiations
   // ==========================================

   |cpu
      m4+imem(@1)
      m4+rf(@2, @3)
      m4+dmem(@4)

   // CPU Visualization

   m4+cpu_viz(@5)

\SV
   endmodule
```

</details>

### Block diagram

![Jump Instructions (JAL / JALR) — original block diagram](11_Jumps/Jumps_diagram.png)

### CPU visualization

![Jump Instructions (JAL / JALR) — original cpu visualization](11_Jumps/Jumps_viz.png)

### Waveform

![Jump Instructions (JAL / JALR) — original waveform](11_Jumps/Jumps_waveform.png)

### Simulation output

![Jump Instructions (JAL / JALR) — original simulation output](11_Jumps/Jumps_simulation.png)

### Verification and observations

The saved program tests x15 = 45 after SW/LW at byte address 4. No active JAL test or jump redirect is present in Jumps.v; redirect loads.v includes both. Original source and screenshots are unchanged.

---

## Previous-day reference projects (DAY-4)

Earlier user-supplied links for continuity, not substitutes for missing Day 5 project URLs.

| Experiment | Makerchip project |
| --- | --- |
| ALU operations | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0VpcPm) |
| Next PC | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0Ypc6o) |
| Instruction fetch | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-05ncWo) |
| Decoder | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-088cwk) |
| Instruction immediate decode | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-096cYj) |
| Instruction decoder | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0gYcY1) |
| Register file read | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0jQcyz) |
| Register file write | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0lQczx) |
| Branch and testbench | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0nQc6N) |
| RISC-V instruction | [Open project](https://myth.makerchip.com/v244/ide/~0PNfrcn8/p-0qRc7x) |

## Conclusion

Day 5 demonstrates the progression from validity-controlled execution to a multi-stage RISC-V processor with forwarding, branch recovery, broader decode and ALU functions, and memory and jump control in the later snapshots. The original evidence and source limitations are documented for further verification.
