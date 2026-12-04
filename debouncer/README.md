# Debouncer with edge detector

A parameterized button debouncer in Verilog. It synchronizes a raw button input 
to the clock, filters out contact bounce, and outputs a one-cycle pulse on each press.

## How it works

```
btn_in → [2-FF synchronizer] → [stability counter] → btn_out → [edge detector] → btn_rise
```

- The synchronizer consists of two flip-flops that keep metastability from reaching the rest of the circuit.
- The stability counter changes one of the outputs of the debouncer: `btn_out`. It changes the output to match
the input only after the two values have differed for `N` cycles. This prevents shorter unintentional inputs
from producing an output.
- The edge detector outputs `btn_rise`, which is high for one cycle when `btn_out` goes from 0 to 1.

Latency: `btn_out` changes `N + 2` cycles after the input changes and stays stable. `btn_rise` changes one cycle later.

## Interface

| Port | Direction | Description |
|---|---|---|
| `clk` | input | System clock |
| `rst` | input | Synchronous reset, active high |
| `btn_in` | input | Raw button input (asynchronous, bouncy) |
| `btn_out` | output | Debounced button level |
| `btn_rise` | output | One-cycle pulse on each press |

| Parameter | Default | Description |
|---|---|---|
| `N` | 4 | How many cycles the input must be stable. Use about 1,000,000 for 10 ms at 100 MHz |

## Tests

The self-checking testbench (`tb/tb_top.v`) covers:
- Synchronizer two-cycle delay
- Clean press and release, with exact output timing
- Glitch one cycle shorter than `N` (rejected)
- Rapid bouncing followed by a settled press
- `btn_rise` pulses exactly once per press, and never on release

## Running it

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and GTKWave.

```bash
make sim    # run the tests, prints PASS or FAILED
make wave   # open the waveforms
```

## Waveform

![Full waveform](docs/waveform_full.png)

Full test run: press, release, glitch (rejected), then bouncing.

![Bounce close-up](docs/waveform_bounce.png)

Close-up of the bouncing section. `count` restarts on every bounce, and `btn_out` changes
only after the input has been stable for N cycles. `btn_rise` is high for one cycle.

## What I learned

I learned a lot, considering this was my first complete project in Verilog. Some of the most notable aspects were:
- The two flip-flops that keep metastability from reaching the rest of the circuit. This reminded me of an input buffer that
would be used in a guitar pedal since both are a stage at the input that protect the rest of the circuit from conditions it shouldn't see directly
- The importance of `N`: with a greater `N`, the debouncer rejects more noise. However, there is more latency between `btn_in` and `btn_out`.
A lower `N` has less latency but lets in more noise.
- Non-blocking assignment `<=` reads values before updating. If I were to use a blocking assignment `=` in my synchronizer, both `sync1`
and `sync2` would be assigned to `btn_in` at the same time.
- Debugging skills. I learned what a testbench is, how to write one, and how to properly test outputs. For example, it is important to
change inputs on the negative edge and test outputs one unit of time after the positive edge to avoid race conditions.