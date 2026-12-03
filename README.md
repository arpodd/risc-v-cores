# risc-v-cores
 
A series of RISC-V processor cores built from scratch in SystemVerilog, each one more advanced than the last. Every core is self-contained in its own folder.
 
## Background

I previously designed a dual-core, 5-stage pipelined RV32I processor with MSI snoopy cache coherence as coursework in Purdue's ECE 437 (Computer Design and Prototyping).
 
This repository is an independent, from-scratch rebuild: no course code, parameterized for a path to RV64, and progressing step-by-step from a single-cycle core back up to a pipelined, cache-coherent multicore (and beyond).

## Status
 
| Core | Description | Status |
|------|-------------|--------|
| `single_cycle` | Single-cycle RV32I core | In progress |
| Pipelined | 5-stage pipelined RV32I with hazard handling | Planned |
| Multicore | Caches with coherence | Planned |
| 64-bit | RV64I | Planned |
 
### `single_cycle` progress
 
- [x] Package (`sc_pkg`): widths and shared types
- [x] Register File + testbench
- [x] ALU + testbench
- [x] Immediate Generator + testbench 
- [ ] Memory Controller + testbench
- [ ] Control Unit + testbench
- [ ] Top level + program tests
## Repository layout
 
```
risc-v-cores/
├── cores/
│   └── single_cycle/
│       ├── rtl/        # synthesizable RTL (package first)
│       ├── tb/         # testbenches, one per module: <module>_tb.sv
│       ├── files.f     # RTL file list, in compile order
│       └── Makefile
├── .gitignore
└── .gitattributes
```
 
## Running tests
 
**Requirements**
 
- QuestaSim (developed with the Questa Altera Starter FPGA Edition)
- GNU `make` and a Unix-style shell. On Windows, run `make` from WSL; the Makefile calls Questa's Windows executables automatically.
**Commands** (run from a core's folder, e.g. `cores/single_cycle/`)
 
```sh
make sim                  # compile and run the default testbench in batch mode
make sim TB=regfile_tb    # run a specific testbench
make wave                 # run in the GUI with all signals in the wave window
make clean                # remove build outputs
```
 
`make sim` prints `TEST PASSED` or `TEST FAILED` and exits nonzero on failure, so it can be used in scripts.
 
## Conventions
 
- **Packages:** each core has one package (`sc_pkg` for the single-cycle core) that defines widths (`XLEN`, `XREG`) and shared types. Modules import it in their header; there are no `` `include ``s.
- **Types:** typedefs end in `_t` (`word_t`, `reg_addr_t`). Ports are declared with these types rather than raw bit ranges.
- **File list:** `files.f` lists RTL in compile order, with packages first.
- **Testbenches:** module `<module>_tb` in `tb/<module>_tb.sv`. Testbenches are self-checking: they drive and check on the negedge, and every task starts and ends on a negedge.
- **Timescale:** set for all files by the Makefile (`-timescale 1ns/1ps`).
- **Line endings:** LF everywhere (enforced by `.gitattributes`).
 