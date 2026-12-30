# Waveform Analysis

![Actual waveform](../screenshots/01_TL_Verilog_Source_and_Waveform.webp)

Makerchip displays the operand buses in hexadecimal. A=32, B=4, C=1 and D=A correspond to decimal 50, 4, 1 and 10.

- At the captured valid input, valid_in is high and valid_s1 and valid_out are initially low.
- After one stage, sum becomes 36 (54 decimal) and valid_s1 becomes high.
- After the next stage, y becomes 36 and valid_out becomes high.
- error is zero, as the valid result matches the expected value.

The first valid transaction is verified. The ending condition is the first correct output; repeated alternate-cycle operation is predicted by the source but not demonstrated by this short capture. Values during invalid slots are not meaningful, even when data buses retain the correct numerical value.
