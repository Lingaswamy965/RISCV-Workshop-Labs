\m4_TLV_version 1d: tl-x.org
\SV
   m4_makerchip_module
\TLV
   |calc
      @0
         // Student ID: 2550401
         // Selected ID: 50401

         $reset = *reset;

         $a[7:0] = 8'd50;
         $b[7:0] = 8'd4;
         $c[7:0] = 8'd1;
         $d[7:0] = 8'd10;

         // Alternate-cycle valid control
         $toggle = $reset ? 1'b0 : !>>1$toggle;
         $valid_in = !$reset && $toggle;

      @1
         // Stage 1: Addition
         $sum[8:0] = $a + $b;
         $valid_s1 = $valid_in;

      @2
         // Stage 2: Multiplication
         $y[16:0] = $sum * $c;
         $valid_out = $valid_s1;

         // Verify output
         $error = $valid_out && ($y != 17'd54);

         *passed = $valid_out && ($y == 17'd54);
         *failed = $error;

\SV
   endmodule