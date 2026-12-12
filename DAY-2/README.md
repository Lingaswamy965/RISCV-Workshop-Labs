
# Day 2 — RISC-V ABI and Basic Verification Flow

## Anurag Institute Chip Design Program — RISC-V

**Training Platform:** VLSI System Design (VSD)  
**Architecture:** RISC-V  
**Focus Area:** Application Binary Interface, Assembly Programming and RTL Verification

---

## 1. Overview

Day 2 of the RISC-V workshop focuses on understanding the Application Binary Interface (ABI), integrating C programs with RISC-V assembly language, and exploring the basic functional verification flow of the PicoRV32 processor using Icarus Verilog.

The practical sessions establish a connection between software execution, processor architecture and hardware-level simulation.

## 2. Learning Objectives

- Understand the RISC-V Application Binary Interface (ABI).
- Explore RISC-V register conventions.
- Understand communication between C and assembly programs.
- Perform cross-compilation using the RISC-V GCC toolchain.
- Execute RISC-V programs using the Spike simulator.
- Analyze instructions through disassembly.
- Understand the PicoRV32 processor RTL architecture.
- Explore testbench, clock, reset and memory interfaces.
- Understand firmware generation and RTL simulation.

## 3. Tools and Technologies

| Tool | Purpose |
|---|---|
| GitHub Codespaces | Cloud-based development environment |
| Linux | Command-line development environment |
| RISC-V GCC | Cross-compilation |
| Spike | RISC-V instruction set simulation |
| RISC-V Objdump | Machine instruction disassembly |
| PicoRV32 | RISC-V processor RTL core |
| Icarus Verilog | RTL compilation and simulation |
| VVP | Execution of compiled Verilog simulation |
| Python 3 | Firmware hex data conversion |
| Vim | Source code editing |

---

## 4. RISC-V Application Binary Interface (ABI)

The Application Binary Interface defines the conventions through which compiled software interacts with other binary software components.

It specifies register usage, function argument passing, return values, stack management and calling conventions.

### RISC-V Register Conventions

| Register | ABI Name | Function |
|---|---|---|
| x0 | zero | Constant zero |
| x1 | ra | Return address |
| x2 | sp | Stack pointer |
| x3 | gp | Global pointer |
| x4 | tp | Thread pointer |
| x5–x7 | t0–t2 | Temporary registers |
| x8–x9 | s0–s1 | Saved registers |
| x10–x17 | a0–a7 | Function arguments |
| x18–x27 | s2–s11 | Saved registers |
| x28–x31 | t3–t6 | Temporary registers |

Registers `a0` and `a1` are also used to return function results.

---

## 5. Practical 1 — C and Assembly Language Integration

### Objective

To understand how a C program communicates with a RISC-V assembly function using ABI register conventions.

### Source Files

- `Source_Code/ABI/1ton_custom.c`
- `Source_Code/ABI/load.S`

### Working Principle

The C program calls the assembly function `load(0, count+1)` with `count = 9`.

The assembly routine receives the arguments through registers `a0` and `a1`, performs the summation using registers `a2`–`a4`, and returns the calculated result through register `a0`.

### Execution Flow

```mermaid
flowchart TD
    A[C Source Program] --> B[Assembly Function Call]
    B --> C[Arguments Passed Through a0 and a1]
    C --> D[Assembly Loop Execution]
    D --> E[Result Returned Through a0]
    E --> F[Display Result in C Program]
```

### C Source Program

![C Source Program](Screenshots/01_ABI_C_Program.png)

### RISC-V Assembly Function

![Assembly Function](Screenshots/02_RISCV_Assembly_Load_Function.png)

### Compilation and Execution

```bash
cd Source_Code/ABI
```

Compile the C and assembly source files:

```bash
riscv64-unknown-elf-gcc -o abi_sum 1ton_custom.c load.S
```

Execute the compiled program using Spike:

```bash
spike pk abi_sum
```

### Expected Result

The sum of integers from 1 to 9 is:

```text
45
```

### Spike Simulation Output

![Spike Simulation Output](Screenshots/03_C_Assembly_Compilation_Spike_Output.png)

### Instruction Disassembly

```bash
riscv64-unknown-elf-objdump -d abi_sum
```

The disassembly helps identify the generated machine instructions, register usage and function calling mechanism.

![ABI Program Disassembly](Screenshots/04_ABI_Program_Disassembly.png)

---

## 6. Practical 2 — PicoRV32 Processor RTL Analysis

### Objective

To explore the RTL implementation, configuration parameters and input/output interfaces of the PicoRV32 processor.

### Introduction to PicoRV32

PicoRV32 is a compact RISC-V processor core implemented in Verilog. Its configurable architecture makes it suitable for embedded applications, FPGA implementations and educational processor verification.

In this practical, the supplied PicoRV32 processor acts as the Device Under Test (DUT).

### Workshop Lab Files

![Workshop Lab Files](Screenshots/05_RISCV_Workshop_Lab_Files.png)

### RTL Module Definitions

![PicoRV32 RTL Definitions](Screenshots/06_PicoRV32_Verilog_Definitions.png)

### Processor Configuration Parameters

The processor contains configurable parameters that control its architectural features and implementation behavior.

![Processor Parameters in Vim](Screenshots/07_PicoRV32_Processor_Parameters_Vim.png)

![Processor Configuration Parameters](Screenshots/08_PicoRV32_Processor_Parameters.png)

### Processor Input and Output Interfaces

The processor interfaces enable communication between the CPU, memory and external components.

![Processor Interfaces](Screenshots/09_PicoRV32_Input_Output_Interfaces.png)

---

## 7. Practical 3 — Testbench and Memory Implementation

### Objective

To understand the basic components required to simulate and verify a RISC-V processor at the RTL level.

### Testbench Components

| Component | Function |
|---|---|
| DUT | PicoRV32 processor core |
| Clock Generator | Generates periodic clock signals |
| Reset Generator | Initializes the processor |
| Memory Model | Stores instructions and data |
| Firmware | Provides the program executed by the processor |
| Simulation Environment | Observes processor execution |

### Verification Architecture

```mermaid
flowchart TD
    A[Testbench] --> B[Clock Generator]
    A --> C[Reset Generator]
    B --> D[PicoRV32 DUT]
    C --> D
    E[Firmware Hex File] --> F[Memory Model]
    D <--> F
    D --> G[Simulation Output]
```

### Clock and Reset Generation

The supplied testbench toggles the clock every 5 ns, producing a clock period of 10 ns.

The active-low reset is released after 100 rising clock edges.

![Testbench Clock Reset and DUT](Screenshots/10_Testbench_Clock_Reset_DUT.png)

### Memory Implementation

The memory model stores the firmware instructions and data required during processor execution.

![Testbench Memory Implementation](Screenshots/11_Testbench_Memory_Implementation.png)

---

## 8. Practical 4 — Firmware Generation and RTL Simulation

### Objective

To understand how a C program is converted into firmware and executed by a RISC-V processor during RTL simulation.

### Complete Verification Flow

```mermaid
flowchart TD
    A[C Application Program] --> B[RISC-V GCC Compiler]
    C[Startup Assembly] --> D[Linker]
    B --> D
    D --> E[Firmware ELF File]
    E --> F[Objcopy]
    F --> G[Byte-Oriented Hex File]
    G --> H[Python Hex Converter]
    H --> I[32-bit Firmware Hex File]
    I --> J[Testbench Memory]
    K[PicoRV32 RTL] --> L[Icarus Verilog]
    J --> L
    M[Verilog Testbench] --> L
    L --> N[VVP Simulation]
    N --> O[Simulation Output]
```

### RV32IM Simulation Script

The supplied `rv32im.sh` script automates the firmware compilation and RTL simulation process.

The script performs the following operations:

1. Compiles the C application for RV32IM.
2. Uses the ILP32 Application Binary Interface.
3. Links the application with startup and supporting code.
4. Generates the firmware ELF executable.
5. Converts the ELF executable into byte-oriented hexadecimal data.
6. Converts byte-oriented data into 32-bit memory words.
7. Compiles the processor RTL and testbench using Icarus Verilog.
8. Executes the simulation using VVP.

![RV32IM Simulation Script](Screenshots/12_RV32IM_Simulation_Shell_Script.png)

### Firmware Byte-Oriented Hexadecimal Data

![Firmware Byte Hex Data](Screenshots/13_Firmware_Byte_Hex_Data.png)

### Firmware 32-bit Hexadecimal Data

![Firmware 32-bit Hex Data](Screenshots/14_Firmware_32bit_Hex_Data.png)

### Simulation Commands

After installing the required tools and restoring the missing workshop converter:

```bash
cd Source_Code/Verification
```

Provide execution permission:

```bash
chmod +x rv32im.sh
```

Run the simulation script:

```bash
./rv32im.sh
```

### Expected Application Result

The verification C program uses `count = 3`.

Therefore:

```text
1 + 2 + 3 = 6
```

### Icarus Verilog Simulation Output

![Icarus Verilog Simulation Output](Screenshots/15_Icarus_Verilog_Simulation_Output.png)

### Simulation Observation

The screenshots document the processor simulation performed during the workshop.

The supplied exit routine uses the `ebreak` instruction. Therefore, a `TRAP` message alone does not establish either simulation failure or complete functional verification.

---

## 9. Repository Structure

```text
DAY-2/
│
├── README.md
├── SOURCE_NOTICES.md
│
├── Screenshots/
│   └── Practical execution screenshots
│
└── Source_Code/
    │
    ├── ABI/
    │   ├── 1ton_custom.c
    │   └── load.S
    │
    └── Verification/
        ├── 1to9_custom.c
        ├── hello.c
        ├── firmware.hex
        ├── load.S
        ├── picorv32.v
        ├── riscv.ld
        ├── rv32im.sh
        ├── start.ld
        ├── start.S
        ├── syscalls.c
        └── testbench.v
```

---

## 10. Reproduction Requirements and Limitations

The following tools and dependencies are required to reproduce the verification flow:

- RISC-V GCC with RV32IM and ILP32 support.
- Compatible RISC-V libraries.
- Python 3.
- Icarus Verilog.
- VVP simulation runtime.
- Original workshop firmware conversion script.

The current source archive does not contain `hex8tohex32.py` or the generated `firmware32.hex` file.

The supplied `firmware.hex` is preserved, but the default testbench reads `firmware32.hex`.

The missing converter must be retrieved from the original workshop collaterals before reproducing the complete simulation.

No fresh simulation was performed while preparing this documentation package.

---

## 11. Key Learning Outcomes

Through the Day 2 practical sessions, I gained an understanding of:

- RISC-V ABI and register conventions.
- Communication between C and assembly programs.
- Function argument passing and return values.
- RISC-V cross-compilation and instruction disassembly.
- Processor RTL modules and configuration parameters.
- Clock generation, reset generation and memory modeling.
- Firmware generation and hexadecimal data conversion.
- Basic processor verification using Icarus Verilog.
- The relationship between software execution and hardware implementation.

---

## 12. Conclusion

Day 2 provided practical exposure to the interaction between high-level programming, assembly language and processor hardware.

The ABI experiments helped me understand how function calls and register conventions operate in RISC-V. Exploring the PicoRV32 processor and its testbench introduced me to the fundamental concepts of RTL simulation, firmware execution and functional verification.

These practical sessions establish a foundation for further learning in RISC-V processor design, digital design verification and VLSI engineering.

---

## 13. References and Acknowledgements

- [VLSI System Design](https://www.vlsisystemdesign.com/)
- [VSD RISC-V Development Environment](https://github.com/vsdip/vsd-riscv2)
- [RISC-V Workshop Collaterals](https://github.com/kunalg123/riscv_workshop_collaterals)
- [PicoRV32 Processor — Clifford Wolf](https://github.com/YosysHQ/picorv32)

The processor RTL, testbench and supporting workshop files are retained for educational documentation and are not claimed as original student designs.

Existing copyright and permission notices are preserved. Refer to `SOURCE_NOTICES.md` and the respective upstream licensing requirements before redistribution.

---

**Day:** 02

**Domain:** RISC-V Architecture | Digital Design | RTL Verification | VLSI
