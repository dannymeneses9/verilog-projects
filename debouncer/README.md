# Button Debouncer with Edge Detector

A parameterized button debouncer in Verilog with a configurable stability count (`N`, default 4).
It synchronizes a raw button input to the clock, filters out contact bounce, and outputs a one-cycle pulse on each press.
`N` must be at least 2.

## How It Works

```
btn_in → [2-FF synchronizer] → [stability counter] → btn_out → [edge detector] → btn_rise
```

| Stage | What it does | Notes |
|---|---|---|
| Synchronizer | Passes `btn_in` through two flip-flops (`sync1`, `sync2`) | Keeps metastability from reaching the rest of the circuit |
| Stability counter | Counts cycles while `sync2` differs from `btn_out` | Restarts on any bounce or glitch; updates `btn_out` after `N` cycles in a row |
| Edge detector | Compares `btn_out` with its value from the previous cycle | `btn_rise` is high for one cycle on each 0 → 1 change |

Latency: `btn_out` changes `N + 2` cycles after the input changes and stays stable. `btn_rise` goes high one cycle later.

## Interface

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | System clock |
| `rst` | input | 1 | Synchronous reset, active high |
| `btn_in` | input | 1 | Raw button input (asynchronous, bouncy) |
| `btn_out` | output | 1 | Debounced button level |
| `btn_rise` | output | 1 | One-cycle pulse on each press |

| Parameter | Default | Description |
|---|---|---|
| `N` | 4 | Cycles the input must be stable before `btn_out` changes. About 1,000,000 gives 10 ms at 100 MHz |

## Verification

The testbench (`tb/tb_top.v`) is self-checking and runs at `N = 4` with a 100 MHz clock. Every check is cycle-exact:

- **Synchronizer:** `sync2` follows `btn_in` exactly two cycles later, for both a rising and a falling input.
- **Clean press and release:** `btn_out` stays low through cycle `N + 1` and goes high on cycle `N + 2`; `btn_rise` pulses for exactly one cycle after that. On release, `btn_out` falls with the same timing and `btn_rise` stays low.
- **Glitch rejection:** a pulse one cycle shorter than `N` never reaches `btn_out`.
- **Bounce:** the input toggles every cycle for 10 cycles, then settles high. `btn_out` and `btn_rise` stay low during the bouncing, then the press is registered with the same timing as a clean press, and `btn_rise` pulses once.

The tests were also confirmed to catch bugs by intentionally breaking the design and checking for FAIL output.

```bash
make sim    # prints PASS or FAILED with a count of errors
make wave   # opens the waveform in GTKWave (layout saved in debouncer.gtkw)
```

To test another count, change `.N(4)` in `tb/tb_top.v` (the expected timings in the checks are written for `N = 4`).

![Full waveform](docs/waveform_full.png)

Full test run: press, release, glitch (rejected), then bouncing.

![Bounce close-up](docs/waveform_bounce.png)

Close-up of the bouncing section. `count` restarts on every bounce, and `btn_out` changes only after the input has been stable for `N` cycles.

## Design Notes

- The synchronizer has no reset. Any unknown value in `sync1` and `sync2` is replaced by `btn_in` within two cycles, and the counter and `btn_out` are reset separately.
- The synchronizer uses non-blocking assignments (`<=`), so `sync2` gets the old value of `sync1`. With blocking assignments (`=`), both flip-flops would take `btn_in` on the same edge and the second stage would do nothing.
- Choosing `N` is a tradeoff: a larger `N` rejects longer bounces and noise but adds latency between `btn_in` and `btn_out`; a smaller `N` responds faster but lets more noise through.
- The counter is `$clog2(N)` bits wide, just enough to reach `N - 1`, and it resets to 0 whenever the input matches `btn_out` or the output updates.
- The testbench changes inputs on the falling edge of the clock and checks outputs 1 ns after the rising edge, so stimulus and checks never race the design's flip-flops.
