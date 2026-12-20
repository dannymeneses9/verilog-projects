# Verilog Projects

Digital design projects in Verilog, built to learn RTL design and verification the way it's done in industry: every design has a self-checking testbench that prints PASS or FAIL, and runs with one `make` command.

I'm an electrical engineering student at the University of Florida. Each project builds on the one before it.

| Project | What it shows | Status |
|---|---|---|
| [Debouncer](debouncer/) | Clock domain crossing (2-FF synchronizer), counter-based filtering, edge detection, cycle-exact tests | Complete |
| [ALU](alu/) | Parameterized datapath, two's complement flags (carry, overflow, zero, negative), reference-model checking | Complete |
| [Vending machine FSM](vending-machine/) | Moore FSM (state register, next-state and output logic), latch-free defaults, rising-edge detector for one-pulse-per-coin inputs | Complete |
| [UART](uart/) | Serial transmitter and receiver (8N1, 115200 baud at 100 MHz): baud tick generator, TX/RX state machines, mid-bit sampling, loopback test over all 256 bytes | Complete |

## Running a project

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and [GTKWave](https://gtkwave.sourceforge.net/).

```bash
cd debouncer
make sim     # compile and run the testbench, prints PASS or FAILED
make wave    # open the waveforms in GTKWave
make clean
```

## Repo layout

```
<project>/
  rtl/        synthesizable design
  tb/         self-checking testbench
  docs/       waveform screenshots
  Makefile
template/     starting point for new projects
```
