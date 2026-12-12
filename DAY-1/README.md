
# Day 1 — Introduction to RISC-V, Compilation and Debugging

## Anurag Institute Chip Design Program — RISC-V

**Training Platform:** VLSI System Design (VSD)  
**Architecture:** RISC-V  
**Focus Area:** Instruction Set Architecture, Cross-Compilation, Simulation and Debugging

---

## 1. Overview

Day 1 of the RISC-V workshop focuses on understanding the fundamentals of RISC-V architecture, native GCC compilation, RISC-V cross-compilation, instruction execution and processor simulation using Spike.

The practical sessions introduce the relationship between high-level C programming, assembly instructions, machine code and processor architecture.

The experiments also cover register inspection, stack pointer analysis, signed and unsigned integer representation, instruction disassembly and compiler optimization.

---

## 2. Learning Objectives

- Understand the fundamentals of RISC-V architecture.
- Understand Instruction Set Architecture (ISA).
- Differentiate between native compilation and cross-compilation.
- Compile and execute C programs using GCC.
- Generate RISC-V executables using the RISC-V GCC toolchain.
- Execute RISC-V programs using the Spike simulator.
- Understand processor registers and stack pointer operations.
- Explore signed and unsigned integer representation.
- Analyze RISC-V instructions using Objdump.
- Understand the impact of compiler optimization.

---

## 3. Tools and Technologies

| Tool | Purpose |
|---|---|
| GitHub Codespaces | Cloud-based development environment |
| Linux | Command-line development environment |
| GCC | Native C program compilation |
| RISC-V GCC | RISC-V cross-compilation |
| Spike | RISC-V instruction set simulation |
| Proxy Kernel (PK) | Runtime support for RISC-V applications |
| RISC-V Objdump | Instruction disassembly |
| Vim | Source code editing |
| Makefile | Build automation reference |
| noVNC | Browser-based graphical Linux access |

---

## 4. Introduction to RISC-V Architecture

RISC-V is an open-standard Instruction Set Architecture based on Reduced Instruction Set Computer (RISC) principles.

It provides a modular and extensible instruction set that supports processor development for embedded systems, general-purpose computing, research and educational applications.

### Key Features of RISC-V

- Open-standard instruction set architecture.
- Modular and extensible instruction set.
- Load-store architecture.
- Support for different register widths.
- Suitable for custom processor implementations.
- Support for hardware and software development.

### ISA and Microarchitecture

| ISA | Microarchitecture |
|---|---|
| Defines software-visible instructions | Defines the internal hardware implementation |
| Specifies registers and instruction behavior | Implements datapaths and control logic |
| Defines the hardware-software interface | Determines how instructions are executed |
| Example: RV64I | Example: A pipelined RISC-V processor |

### Hardware and Software Interaction

```mermaid
flowchart TD
    A[High-Level C Program] --> B[Compiler]
    B --> C[Assembly Instructions]
    C --> D[Machine Instructions]
    D --> E[RISC-V ISA]
    E --> F[Processor Microarchitecture]
    F --> G[Hardware Execution]
```

---

## 5. Practical 1 — Sum of Natural Numbers

### Objective

To compile and execute a C program using native GCC and the RISC-V GCC cross-compiler and compare their execution results.

### Source File

`Source_Code/sum1ton.c`

The program calculates the sum of natural numbers from 1 to 100 using a loop.

### Mathematical Representation

The sum of the first n natural numbers is:

$$
S = \frac{n(n+1)}{2}
$$

For n = 100:

$$
S = \frac{100 \times 101}{2} = 5050
$$

### Native GCC Compilation

Navigate to the source code directory:

```bash
cd Source_Code
```

Compile the C program:

```bash
gcc sum1ton.c -o sum1ton_gcc
```

Execute the generated executable:

```bash
./sum1ton_gcc
```

### Expected Output

```text
Sum from 1 to 100 is 5050
```

### Native GCC Execution Screenshot

![Native GCC Compilation and Execution](Screenshots/01_GCC_Sum1to100_Output.png)

### RISC-V Cross-Compilation

Compile the same C program for the RISC-V architecture:

```bash
riscv64-unknown-elf-gcc -o sum1ton_riscv sum1ton.c
```

Execute the RISC-V executable using Spike and the Proxy Kernel:

```bash
spike pk sum1ton_riscv
```

### RISC-V Simulation Screenshot

![RISC-V Compilation and Spike Execution](Screenshots/02_RISCV_Sum1to100_Output.png)

### Native Compilation vs Cross-Compilation

| Parameter | Native GCC | RISC-V GCC |
|---|---|---|
| Compiler | gcc | riscv64-unknown-elf-gcc |
| Target Architecture | Host architecture | RISC-V |
| Input | C source code | C source code |
| Output | Native executable | RISC-V ELF executable |
| Execution | Direct execution | Spike simulation |
| Expected Result | 5050 | 5050 |

### Compilation and Execution Flow

```mermaid
flowchart TD
    A[C Source Code] --> B[Native GCC]
    A --> C[RISC-V GCC]
    B --> D[Native Executable]
    C --> E[RISC-V ELF Executable]
    D --> F[Host Processor]
    E --> G[Spike and Proxy Kernel]
    F --> H[Output: 5050]
    G --> H
```

---

## 6. Practical 2 — Spike Simulation and Register Debugging

### Objective

To understand instruction execution and inspect RISC-V processor register values using Spike interactive debugging.

### Introduction to Spike

Spike is a functional RISC-V Instruction Set Simulator that executes RISC-V machine instructions without requiring physical RISC-V processor hardware.

It enables developers to study instruction execution, register values and architectural state.

### Interactive Debugging Command

```bash
spike -d pk sum1ton_riscv
```

The `-d` option starts Spike in interactive debugging mode.

### Important Debugging Commands

| Command | Purpose |
|---|---|
| `reg 0 a0` | Display the a0 register of hart 0 |
| `reg 0 sp` | Display the stack pointer |
| `reg 0 ra` | Display the return address |
| `reg 0` | Display general-purpose register values |
| `pc 0` | Display the program counter |
| `until pc 0 <address>` | Execute until a specified instruction address |
| `run` | Continue program execution |
| `quit` | Exit the simulator |

### Register Inspection

Register inspection helps understand how data is stored and manipulated during instruction execution.

![Spike Register Debugging](Screenshots/03_Spike_Debug_Register_Values.png)

### Stack Pointer Analysis

The stack pointer, represented by register `x2` or ABI name `sp`, maintains the current stack position.

It plays an important role in:

- Function calls.
- Local variable storage.
- Register preservation.
- Stack frame management.
- Temporary data storage.

![Stack Pointer Debugging](Screenshots/04_Spike_Stack_Pointer_Debugging.png)

### Debugging Workflow

```mermaid
flowchart TD
    A[RISC-V ELF Executable] --> B[Spike Debug Mode]
    B --> C[Inspect Program Counter]
    C --> D[Execute Instructions]
    D --> E[Inspect Register Values]
    E --> F[Analyze Stack Pointer]
    F --> G[Understand Processor Execution]
```

---

## 7. Practical 3 — Signed and Unsigned Integer Representation

### Objective

To understand the numerical representation and range of signed and unsigned 64-bit integers.

### Unsigned Integer Representation

Unsigned integers represent only non-negative values.

For an unsigned integer of N bits:

$$
Minimum = 0
$$

$$
Maximum = 2^N - 1
$$

For a 64-bit unsigned integer:

$$
Maximum = 2^{64} - 1
$$

### Signed Integer Representation

RISC-V uses two's complement representation for signed integers.

For a signed integer of N bits:

$$
Minimum = -2^{N-1}
$$

$$
Maximum = 2^{N-1} - 1
$$

For a 64-bit signed integer:

$$
Minimum = -2^{63}
$$

$$
Maximum = 2^{63} - 1
$$

### 64-bit Integer Range Comparison

| Data Type | Minimum Value | Maximum Value |
|---|---:|---:|
| Signed 64-bit integer | -9223372036854775808 | 9223372036854775807 |
| Unsigned 64-bit integer | 0 | 18446744073709551615 |

### Unsigned Integer Experiment

**Source File:** `Source_Code/unsignedHighest.c`

![Unsigned Integer Range Experiment](Screenshots/05_Unsigned_Integer_Range_Experiment.png)

### Signed Integer Experiment

**Source File:** `Source_Code/signedHighest.c`

![Signed Integer Range Experiment](Screenshots/06_Signed_Integer_Range_Experiment.png)

### Experimental Observations

The original source files and screenshots are preserved as records of the workshop experiments.

The original `signedHighest.c` uses floating-point `pow()` operations and an out-of-range conversion to `int`. Consequently, its results cannot be considered reliable representations of the signed 64-bit integer limits.

Despite its filename, the original `unsignedHighest.c` uses a signed `long long` data type and calculates -1024 rather than the maximum unsigned integer value.

These observations demonstrate the importance of selecting appropriate data types and understanding type conversion, numerical precision and integer representation.

### Correct Reference Implementation

The standard C header `<limits.h>` provides portable integer limit definitions.

```c
#include <stdio.h>
#include <limits.h>

int main() {

    printf("Signed Maximum: %lld\n", LLONG_MAX);

    printf("Signed Minimum: %lld\n", LLONG_MIN);

    printf("Unsigned Maximum: %llu\n", ULLONG_MAX);

    return 0;
}
```

### Expected Output for 64-bit long long

```text
Signed Maximum: 9223372036854775807
Signed Minimum: -9223372036854775808
Unsigned Maximum: 18446744073709551615
```

This reference implementation is provided for conceptual clarification. The original workshop source files remain unchanged.

---

## 8. Practical 4 — RISC-V Instruction Disassembly

### Objective

To analyze the assembly instructions generated from a C program and understand how high-level programming constructs are translated into processor instructions.

### Introduction to Objdump

Objdump is a binary inspection utility that displays information about compiled executable and object files.

The `-d` option disassembles executable sections into assembly instructions.

### Compilation Without Optimization

```bash
riscv64-unknown-elf-gcc -O0 -o sum_O0 sum1ton.c
```

### Disassembly Command

```bash
riscv64-unknown-elf-objdump -d sum_O0
```

### Common RISC-V Instructions

| Instruction | Description |
|---|---|
| ADD | Add register values |
| ADDI | Add an immediate value |
| LW | Load a 32-bit word from memory |
| SW | Store a 32-bit word into memory |
| LD | Load a 64-bit doubleword in RV64 |
| SD | Store a 64-bit doubleword in RV64 |
| BEQ | Branch if equal |
| BNE | Branch if not equal |
| BLT | Branch if less than |
| JAL | Jump and link |
| JALR | Jump and link register |
| RET | Return from a function (pseudo-instruction) |

### Instruction Disassembly With Loop

![RISC-V Disassembly With Loop](Screenshots/07_RISCV_Disassembly_With_Loop.png)

### Instruction Address Calculation

For standard 32-bit RISC-V instructions, each instruction occupies four bytes.

Therefore, consecutive 32-bit instructions have addresses that increase by four bytes.

When the compressed instruction extension is enabled, 16-bit instructions may also occur, resulting in two-byte address increments.

---

## 9. Practical 5 — Compiler Optimization

### Objective

To understand how compiler optimization affects generated assembly instructions and program execution.

### Compiler Optimization Levels

| Optimization Level | Description |
|---|---|
| `-O0` | Disables most optimization |
| `-O1` | Enables basic optimization |
| `-O2` | Enables additional optimization |
| `-O3` | Enables more aggressive optimization |
| `-Os` | Optimizes for smaller code size |
| `-Ofast` | Enables aggressive optimization, including options that may relax strict language standards |

### Optimized RISC-V Compilation

```bash
riscv64-unknown-elf-gcc -Ofast -o sum_optimized sum1ton.c
```

### Optimized Instruction Disassembly

```bash
riscv64-unknown-elf-objdump -d sum_optimized
```

### Optimized Disassembly Screenshot

![Optimized RISC-V Disassembly](Screenshots/08_RISCV_Disassembly_Optimized.png)

### Optimization Comparison

| Parameter | Without Optimization | With Optimization |
|---|---|---|
| Compiler Option | `-O0` | `-Ofast` |
| Loop Structure | Generally retained | May be simplified or eliminated |
| Instruction Count | Often higher | May be reduced |
| Memory Operations | Often more frequent | May be reduced |
| Execution Efficiency | Baseline | Potentially improved |
| Expected Program Result | 5050 | 5050 |

For a fixed summation range, the compiler may calculate the result during compilation instead of generating instructions to execute the entire loop at runtime.

The actual optimization behavior depends on the compiler version, target architecture and source code.

### Optimization Workflow

```mermaid
flowchart TD
    A[C Source Program] --> B[Compiler]
    B --> C[Without Optimization - O0]
    B --> D[With Optimization - Ofast]
    C --> E[Unoptimized Machine Code]
    D --> F[Optimized Machine Code]
    E --> G[Objdump Analysis]
    F --> G
    G --> H[Compare Generated Instructions]
```

---

## 10. Repository Structure

```text
DAY-1/
│
├── README.md
│
├── Screenshots/
│   ├── 01_GCC_Sum1to100_Output.png
│   ├── 02_RISCV_Sum1to100_Output.png
│   ├── 03_Spike_Debug_Register_Values.png
│   ├── 04_Spike_Stack_Pointer_Debugging.png
│   ├── 05_Unsigned_Integer_Range_Experiment.png
│   ├── 06_Signed_Integer_Range_Experiment.png
│   ├── 07_RISCV_Disassembly_With_Loop.png
│   └── 08_RISCV_Disassembly_Optimized.png
│
└── Source_Code/
    ├── Makefile
    ├── sum1ton.c
    ├── signedHighest.c
    └── unsignedHighest.c
```

---

## 11. Reproduction Requirements and Limitations

The following tools are required to reproduce the practical experiments:

- Linux development environment.
- Native GCC compiler.
- RISC-V GCC cross-compiler.
- RISC-V Objdump.
- Spike Instruction Set Simulator.
- Compatible RISC-V Proxy Kernel.

The supplied Makefile is retained as a workshop reference. It targets a larger processor project and requires additional files that are not included in this directory.

The direct compilation commands provided in this documentation can be used for the summation experiment.

The original signed and unsigned integer experiment files are preserved without modification. Their numerical limitations are explained in the corresponding practical section.

The commands and expected outputs are reproduction guidance. No fresh compilation or simulation was performed while preparing this documentation package.

---

## 12. Key Learning Outcomes

Through the Day 1 practical sessions, I gained an understanding of:

- Fundamentals of RISC-V architecture.
- Instruction Set Architecture and microarchitecture.
- Native compilation and cross-compilation.
- C program execution using GCC.
- RISC-V ELF executable generation.
- Processor simulation using Spike.
- Interactive instruction debugging.
- Processor register organization.
- Stack pointer and program counter operations.
- Signed and unsigned integer representation.
- Machine instruction disassembly.
- Compiler optimization techniques.
- The relationship between software instructions and processor hardware.

---

## 13. Conclusion

Day 1 provided a practical introduction to RISC-V architecture and its software development environment.

The compilation experiments helped me understand how a high-level C program is translated into machine instructions for different processor architectures.

Spike debugging introduced me to processor registers, instruction execution and stack management. The integer representation experiments demonstrated the importance of correct data types and numerical limits, while disassembly and compiler optimization provided insight into how compilers generate efficient machine instructions.

These practical sessions establish a foundation for understanding RISC-V assembly programming, Application Binary Interface, processor design and RTL verification in the subsequent workshop sessions.

---

## 14. References and Acknowledgements

- [VLSI System Design](https://www.vlsisystemdesign.com/)
- [VSD RISC-V Development Environment](https://github.com/vsdip/vsd-riscv2)
- [RISC-V International](https://riscv.org/)
- [RISC-V GNU Toolchain](https://github.com/riscv-collab/riscv-gnu-toolchain)
- [Spike RISC-V ISA Simulator](https://github.com/riscv-software-src/riscv-isa-sim)
- [RISC-V Proxy Kernel](https://github.com/riscv-software-src/riscv-pk)

The workshop-provided source files and supporting materials are retained for educational documentation and are not claimed as original student designs.

---

**Day:** 01

**Domain:** RISC-V Architecture | Computer Architecture | Embedded Systems | VLSI
