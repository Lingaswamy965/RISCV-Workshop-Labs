# Pipeline Architecture

![Actual architecture](../screenshots/02_TL_Verilog_Pipeline_Architecture.webp)

- **@0 — Input preparation:** initialize A, B, C, D, sample reset and generate toggle and valid_in.
- **@1 — Arithmetic stage 1:** compute sum = A+B; propagate valid_in to valid_s1. C is staged forward for multiplication.
- **@2 — Arithmetic stage 2:** compute Y = sum × C; propagate valid_s1 to valid_out and check the result when valid.
- The stage references make TL-Verilog generate the required staging registers automatically.

| Signal | Width | Reason |
|---|---:|---|
| a, b, c, d | 8 | Unsigned operands |
| sum | 9 | 255 + 255 = 510 fits in nine bits |
| y | 17 | 510 × 255 = 130050 fits in seventeen bits |
| reset, toggle, valid_in, valid_s1, valid_out, error | 1 | Binary control/status |

The assigned arithmetic depth is two, even though @0 is shown as an additional input preparation label. Addition and multiplication are separated by a pipeline boundary, helping reduce the combinational path per stage. C and the validity bit must remain aligned with the transaction. Latency is two cycles from @0 to @2; intended throughput is one valid result every two cycles. No frequency or physical timing measurement was performed.
