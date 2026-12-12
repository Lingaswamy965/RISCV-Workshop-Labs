# Day 2 — ABI and Basic Verification Flow

## Objective
Understand the RISC-V Application Binary Interface (ABI), C-to-assembly function calls and basic RTL simulation using PicoRV32 and Icarus Verilog.

## Practical 1: C and assembly integration
`Source_Code/ABI/1ton_custom.c` calls `load(0, count+1)` with count = 9. The assembly routine receives arguments in `a0` and `a1`, uses `a2`–`a4` for the loop and returns the sum in `a0`. Expected result: **45**.

```bash
cd Source_Code/ABI
riscv64-unknown-elf-gcc -o abi_sum 1ton_custom.c load.S
spike pk abi_sum
riscv64-unknown-elf-objdump -d abi_sum
```

![C program](Screenshots/01_ABI_C_Program.png)
![Assembly routine](Screenshots/02_RISCV_Assembly_Load_Function.png)
![Spike output](Screenshots/03_C_Assembly_Compilation_Spike_Output.png)
![Disassembly](Screenshots/04_ABI_Program_Disassembly.png)

## Practical 2: PicoRV32 RTL and testbench
The workshop core is the DUT. The supplied testbench generates a clock, releases active-low reset after 100 rising edges, models memory and connects the processor memory interface. The clock toggles every 5 ns. The verification C source sets count = 3, giving an expected sum of 6.

![Lab files](Screenshots/05_RISCV_Workshop_Lab_Files.png)
![RTL definitions](Screenshots/06_PicoRV32_Verilog_Definitions.png)
![Parameters in Vim](Screenshots/07_PicoRV32_Processor_Parameters_Vim.png)
![Parameters](Screenshots/08_PicoRV32_Processor_Parameters.png)
![Interfaces](Screenshots/09_PicoRV32_Input_Output_Interfaces.png)
![Clock, reset and DUT](Screenshots/10_Testbench_Clock_Reset_DUT.png)
![Memory model](Screenshots/11_Testbench_Memory_Implementation.png)

## Practical 3: Firmware and simulation
The supplied `rv32im.sh` compiles RV32IM/ILP32 firmware, links startup and application code, converts ELF to byte-oriented hex, converts bytes to 32-bit memory words, compiles the RTL and testbench with Icarus Verilog and runs `vvp`.

![Shell script](Screenshots/12_RV32IM_Simulation_Shell_Script.png)
![Byte hex](Screenshots/13_Firmware_Byte_Hex_Data.png)
![Word hex](Screenshots/14_Firmware_32bit_Hex_Data.png)
![Simulation output](Screenshots/15_Icarus_Verilog_Simulation_Output.png)

The screenshots document the workshop simulation. A `TRAP` message alone is not proof of failure or complete verification; the supplied exit routine uses `ebreak`.

### Reproduction requirements
RISC-V GCC with RV32IM/ILP32 libraries, Python 3, Icarus Verilog and `vvp`. The uploaded source archive lacks `hex8tohex32.py`, which the script explicitly requires, and the generated `firmware32.hex`. Retrieve the original converter from the workshop lab before running:

```bash
cd Source_Code/Verification
bash rv32im.sh
```

The supplied `firmware.hex` is preserved, but the default testbench reads `firmware32.hex`. No fresh simulation was performed for this package.

## Acknowledgements
- [VSD RISC-V environment](https://github.com/vsdip/vsd-riscv2)
- [Workshop collaterals](https://github.com/kunalg123/riscv_workshop_collaterals)
- [PicoRV32](https://github.com/YosysHQ/picorv32), Clifford Wolf.

The RTL, testbench and supporting workshop files are retained for educational documentation, not claimed as original student designs. Existing copyright and permission notices are preserved. See `SOURCE_NOTICES.md`; confirm any additional upstream licensing requirements before public distribution.
