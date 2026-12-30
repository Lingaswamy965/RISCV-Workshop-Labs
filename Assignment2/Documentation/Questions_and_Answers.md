# Viva Questions and Answers

1. **What is the assigned expression?** Y = (A+B) × C because the chosen ID ends in 1.
2. **Why two arithmetic stages?** The second-last digit is 0, which maps to two stages in the assignment.
3. **Why is validity alternating?** The selected ID begins with 5; digits 3–5 require alternate-cycle acceptance.
4. **What are the operands?** A=50, B=4, C=1 and D=10, derived from 50401.
5. **Why is D unused?** The selected expression does not include D, though derivation is required.
6. **What is the expected output?** (50+4)×1=54=0x36.
7. **What does @0 mean?** Input preparation and validity generation, before the two arithmetic stages.
8. **What is the latency?** Two clock cycles from @0 to @2.
9. **What is the intended throughput?** One valid output every two clock cycles after pipeline fill.
10. **What happens on reset?** Toggle and valid_in are zero. Earlier valid values take pipeline transitions to clear.
11. **What does the previous-cycle reference do?** The expression >>1$toggle references the earlier transaction's toggle value, enabling alternation when inverted.
12. **Why use 9 bits for addition?** Two maximum 8-bit operands sum to 510, which needs nine bits.
13. **Why 17 bits for multiplication?** A 9-bit sum multiplied by an 8-bit operand can require 17 bits.
14. **What happens if valid_out is zero?** The output is not accepted, regardless of the numerical bus value.
15. **What did the simulation prove?** The observed first valid result is 0x36 and error is zero; Makerchip reported PASSED. Repeated alternating operation was not tested by this early-terminating simulation.
16. **Why partition the expression?** A register boundary between dependent arithmetic operators can reduce per-stage combinational delay.
17. **Is the run warning-free?** No. The log shows TLV Exit Code 1 and the unused-D warning context even though simulation PASSED.
