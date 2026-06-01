# bigchip

This project implements a functional single-cycle RISC-V (RV32I) processor core in SystemVerilog using a Harvard architecture (separate instruction and data memories). It includes a decoder, register file, memory, and datapath module that together can execute basic RV32I instructions. The core is simulated using Verilator and is meant for learning and experimenting with small assembly programs.

## Requirements

- **Verilator** (tested with version 5.x) — converts SystemVerilog into a C++ simulation
- **RISC-V GCC toolchain** — `riscv64-unknown-elf-gcc` and `riscv64-unknown-elf-objcopy` for compiling assembly programs into memory hex files
- **make** — for building the simulation
- **Python 3** — for the `program_builder.py` helper script

## Limitations

The `tb_control` test bench is designed for inspecting small programs. It loads program hex files into instruction memory, runs the simulation cycle-by-cycle, and prints register writes and memory writes to the console. The simulation stops when it encounters an `ebreak` or `ecall` instruction. This is not a full-featured RISC-V simulation environment — it lacks pipelining, exceptions, a privileged specification, and support for large programs.

## Usage

### 1. Write an assembly program

Write a RV32I assembly program (see `examples/add.s` for reference).

### 2. Build the memory hex files

```bash
python3 program_builder.py <source.s> <out_folder>
```

This compiles the assembly, extracts the raw binary, splits it across four memory bank hex files (`bank0.hex`–`bank3.hex`), and writes a human-readable `instructions.txt` for the test bench output.

### 3. Compile the Verilator simulation

```bash
make compile
```

### 4. Run the simulation

```bash
./obj_dir/Vtb_control +DIR=<out_folder>
```

The simulation will print each register write and memory write along with the corresponding source instruction, and stop when `ebreak` is reached. If no `+DIR` argument is given, it defaults to `tb/add`.

### Individual test benches

Decoder and datapath test benches can also be built and run directly via Verilator or through a separate Makefile target if added.
