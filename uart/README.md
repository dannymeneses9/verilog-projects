# UART

A UART (universal asynchronous receiver-transmitter) in Verilog: the serial link an FPGA uses to talk to a PC.
It sends and receives 8-bit bytes in the standard 8N1 format (8 data bits, no parity, 1 stop bit) at 115200 baud from the Basys 3's 100 MHz clock.

**Status: in progress.** Built and tested one piece at a time:

| Piece | File | Status |
|---|---|---|
| Baud tick generator | `rtl/baud_gen.v` | Complete |
| Transmitter | `rtl/uart_tx.v` | Next |
| Receiver | `rtl/uart_rx.v` | Planned |
| Loopback testbench (TX → RX) | `tb/` | Planned |

## Frame format

The line idles high. Each byte is sent as a start bit (0), the 8 data bits LSB first, then a stop bit (1). Every bit lasts one bit period.

```
idle  start  d0  d1  d2  d3  d4  d5  d6  d7  stop  idle
 1      0    LSB  .   .   .   .   .   .  MSB   1     1
```

## Baud tick generator

`baud_gen` is a counter that pulses `tick` high for one clock every `CLKS_PER_BIT` clocks.

`CLKS_PER_BIT` = clock frequency / baud rate = 100,000,000 / 115,200 = 868.06, rounded to **868**.
That gives an actual rate of 115,207 baud, 0.006% fast, well inside the few percent of mismatch a UART tolerates.
For other clocks or baud rates, only the parameter changes (for example 10,417 for 9600 baud at 100 MHz).

The counter runs from 0 to `CLKS_PER_BIT - 1` and wraps, so its width is `$clog2(CLKS_PER_BIT)` bits (10 bits for 868).
`tick` is high while the counter is at `CLKS_PER_BIT - 1`.

### Interface

| Port | Direction | Description |
|---|---|---|
| `clk` | input | System clock (100 MHz on the Basys 3) |
| `rst` | input | Synchronous reset, active high. Restarts the count |
| `tick` | output | High for one cycle every `CLKS_PER_BIT` cycles |

| Parameter | Default | Description |
|---|---|---|
| `CLKS_PER_BIT` | 868 | Clock cycles per bit. 868 = 115200 baud at 100 MHz |

### Tests

The self-checking testbench (`tb/tb_top.v`) runs with `CLKS_PER_BIT = 4` so the periods are short:
- `tick` is low for 3 cycles and high on the 4th, for 4 periods in a row
- Reset in the middle of a count restarts it, and the next tick comes exactly 4 cycles after the reset edge

## Running it

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and GTKWave.

```bash
make sim    # run the tests, prints PASS or FAILED
make wave   # open the waveforms
```
