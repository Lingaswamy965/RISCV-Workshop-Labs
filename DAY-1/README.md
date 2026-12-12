# Day 1 — RISC-V Compilation and Debugging

## Objective
Explore native GCC compilation, RISC-V cross-compilation, Spike simulation, register inspection, integer representation and compiler optimization.

## Practical 1: Sum of natural numbers
The supplied `sum1ton.c` uses a loop to sum integers from 1 to 100. Expected result: **5050**.

```bash
cd Source_Code
gcc sum1ton.c -o sum1ton_gcc
./sum1ton_gcc
riscv64-unknown-elf-gcc -o sum1ton_riscv sum1ton.c
spike pk sum1ton_riscv
```

![Native GCC output](Screenshots/01_GCC_Sum1to100_Output.png)
![RISC-V output](Screenshots/02_RISCV_Sum1to100_Output.png)

## Practical 2: Spike debugging
Spike interactive debugging enables inspection of instructions and registers, including the stack pointer (`sp`). Example invocation:

```bash
spike -d pk sum1ton_riscv
```

![Register inspection](Screenshots/03_Spike_Debug_Register_Values.png)
![Stack pointer](Screenshots/04_Spike_Stack_Pointer_Debugging.png)

## Practical 3: Integer representation
For 64-bit integers, the signed range is −9223372036854775808 to 9223372036854775807; the unsigned range is 0 to 18446744073709551615.

The original experiment files are preserved. `signedHighest.c` uses floating-point `pow()` and an out-of-range `int` cast, so its results are not reliable. Despite its name, `unsignedHighest.c` uses a signed `long long` and calculates −1024. These are experimental records, not correct implementations of the limits. In portable C, use `LLONG_MIN`, `LLONG_MAX` and `ULLONG_MAX` from `<limits.h>`.

![Unsigned experiment](Screenshots/05_Unsigned_Integer_Range_Experiment.png)
![Signed experiment](Screenshots/06_Signed_Integer_Range_Experiment.png)

## Practical 4: Disassembly and optimization
Example commands for comparing generated instructions:

```bash
riscv64-unknown-elf-gcc -O0 -o sum_O0 sum1ton.c
riscv64-unknown-elf-objdump -d sum_O0
riscv64-unknown-elf-gcc -Ofast -o sum_optimized sum1ton.c
riscv64-unknown-elf-objdump -d sum_optimized
```

![Loop disassembly](Screenshots/07_RISCV_Disassembly_With_Loop.png)
![Optimized disassembly](Screenshots/08_RISCV_Disassembly_Optimized.png)

## Source files and notes
The supplied Makefile is retained as a reference; it targets a larger processor project and requires files not included here. Use the direct commands above for the sum experiment. The commands are reproduction guidance, not a new execution report.

Workshop environment: [vsdip/vsd-riscv2](https://github.com/vsdip/vsd-riscv2). Workshop-provided files are not claimed as original student designs.
