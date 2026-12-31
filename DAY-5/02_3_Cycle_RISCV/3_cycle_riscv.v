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