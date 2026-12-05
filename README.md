# Verilog Projects

I'm an electrical engineering student at the University of Florida learning digital design through hands-on projects. 
This repo documents my progress, with each project building on the one before it.
Each one includes a self-checking testbench and is simulated with Icarus Verilog and GTKWave.

| Project | Description | Status |
|---|---|---|
| [Debouncer](debouncer/) | Button debouncer with synchronizer and edge detector | Complete |
| [ALU](alu/) | Parameterized arithmetic logic unit | In progress |

## Structure

Each project folder has `rtl/` (design), `tb/` (testbench) and a `Makefile`.
Run `make sim` inside a project folder to run its tests.
`template/` is the starting point for new projects.