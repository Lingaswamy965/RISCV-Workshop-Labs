# Cycle-by-Cycle Analysis

The toggle is forced to zero during reset, and otherwise inverts its previous-cycle value. The valid signal is generated from toggle and not-reset. Each pipeline transition delays the valid bit one clock cycle.

Idealized schedule, with reset released at cycle 1 and initial validity cleared:

| Cycle | reset | toggle | valid_in | valid_s1 | valid_out | Valid sum | Valid Y |
|---:|---:|---:|---:|---:|---:|---|---|
| 0 | 1 | 0 | 0 | 0 | 0 | — | — |
| 1 | 0 | 1 | 1 | 0 | 0 | — | — |
| 2 | 0 | 0 | 0 | 1 | 0 | 54 | — |
| 3 | 0 | 1 | 1 | 0 | 1 | — | 54 |
| 4 | 0 | 0 | 0 | 1 | 0 | 54 | — |
| 5 | 0 | 1 | 1 | 0 | 1 | — | 54 |
| 6 | 0 | 0 | 0 | 1 | 0 | 54 | — |
| 7 | 0 | 1 | 1 | 0 | 1 | — | 54 |

Cycle 1 accepts the first transaction. Cycle 2 performs addition. Cycle 3 produces its multiplication result and asserts valid_out. Later accepted slots behave the same way in theory. The actual screenshot demonstrates the first output; cycles beyond the first passing result are illustrative, not measured.

Because the simulation uses constant operands, arithmetic buses may show 54 even during invalid cycles. Validity, not the numerical bus value alone, determines whether an output is meaningful.
