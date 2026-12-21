# Verilog Projects

Digital design projects in Verilog, built to learn RTL design and verification the way it's done in industry: every design has a self-checking testbench that prints PASS or FAIL, and runs with one `make` command.

I'm an electrical engineering student at the University of Florida. Each project builds on the one before it.

| Project | What it shows | Status |
|---|---|---|
| [Debouncer](debouncer/) | Clock domain crossing (2-FF synchronizer), counter-based filtering, edge detection, cycle-exact tests | Complete |
| [ALU](alu/) | Parameterized datapath, two's complement flags (carry, overflow, zero, negative), reference-model checking | Complete |
| [Vending machine FSM](vending-machine/) | Moore FSM (state register, next-state and output logic), latch-free defaults, rising-edge detector for one-pulse-per-coin inputs | Complete |
| [UART](uart/) | Serial transmitter and receiver (8N1, 115200 baud at 100 MHz): baud tick generator, TX/RX state machines, mid-bit sampling with glitch rejection, framing-error detection, loopback test over all 256 bytes. Reuses the debouncer's 2-FF synchronizer. Runs on a Basys 3 | Complete |

The UART also runs on a Basys 3 FPGA board as an echo test with a PC terminal ([demo](uart/#running-on-the-basys-3)).

## How the projects are tested

- Every module has a self-checking testbench. It compares outputs to expected values on exact clock cycles and prints PASS or FAILED with an error count, so nothing depends on reading waveforms by eye.
- Testbench inputs change on the falling clock edge, away from the rising edge where the design samples them, so there are no race conditions between the testbench and the design.
- Each test was checked by breaking the design on purpose (for example, sending UART bits in the wrong order) and confirming the testbench reports FAILED.
- Test data is chosen to expose bugs: the ALU runs every input combination against a reference model, and the UART loopback sends all 256 byte values.

## Running a project

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and [GTKWave](https://gtkwave.sourceforge.net/).

```bash
cd debouncer
make sim     # compile and run the testbench, prints PASS or FAILED
make wave    # open the waveforms in GTKWave
make clean
```

Projects with more than one testbench pick one with `TOP`, for example `make sim TOP=tb_uart_rx` in `uart/`. Each project's README lists its testbenches.

## Repo layout

```
<project>/
  rtl/        synthesizable design
  tb/         self-checking testbench(es)
  docs/       waveform screenshots
  *.gtkw      saved GTKWave view (debouncer and UART), loaded by make wave
  Makefile
template/     starting point for new projects
```
