# Verilog Projects

Digital design projects in Verilog, each with a self-checking testbench.
Built and simulated with Icarus Verilog and GTKWave.

| Project | Description | Status |
|---|---|---|
| [Debouncer](debouncer/) | Button debouncer with synchronizer and edge detector | Complete |
| ALU | Parameterized arithmetic logic unit | In progress |

## Structure

Each project folder has `rtl/` (design), `tb/` (testbench) and a `Makefile`.
Run `make sim` inside a project folder to run its tests.
`template/` is the starting point for new projects.