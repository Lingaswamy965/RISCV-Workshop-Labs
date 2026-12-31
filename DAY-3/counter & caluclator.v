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
