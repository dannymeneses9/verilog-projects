# UART

A UART (universal asynchronous receiver-transmitter) in Verilog: the serial link an FPGA uses to talk to a PC.
It sends and receives 8-bit bytes in the standard 8N1 format (8 data bits, no parity, 1 stop bit) at 115200 baud from the Basys 3's 100 MHz clock.

Built and tested one piece at a time:

| Piece | File | Status |
|---|---|---|
| Baud tick generator | `rtl/baud_gen.v` | Complete |
| Transmitter | `rtl/uart_tx.v` | Complete |
| Receiver | `rtl/uart_rx.v` | Complete |
| Loopback testbench (TX → RX) | `tb/tb_uart_loopback.v` | Complete |
| Basys 3 echo test (on hardware) | `fpga/uart_top.v`, `fpga/basys3.xdc` | Complete |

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

The self-checking testbench (`tb/tb_baud_gen.v`) runs with `CLKS_PER_BIT = 4` so the periods are short:
- `tick` is low for 3 cycles and high on the 4th, for 4 periods in a row
- Reset in the middle of a count restarts it, and the next tick comes exactly 4 cycles after the reset edge

## Transmitter

`uart_tx` is a 4-state FSM that turns a byte into a serial frame on `tx`:

```
IDLE --tx_start--> START --tick--> DATA (x8, one bit per tick) --tick--> STOP --tick--> IDLE
```

- **IDLE:** `tx` is 1. On `tx_start`, the byte is copied into an internal register, so `tx_data` can change while the frame is sent.
- **START:** `tx` is 0 for one bit period.
- **DATA:** sends `data[index]`, LSB first, advancing `index` on every tick.
- **STOP:** `tx` is 1 for one bit period, then back to IDLE.

Bit timing comes from a `baud_gen` instance that is held in reset while the FSM is in IDLE.
The count starts from 0 the cycle the frame begins, so every bit, including the start bit, is exactly `CLKS_PER_BIT` cycles long.
`tx_start` is ignored while `tx_busy` is high.

### Interface

| Port | Direction | Description |
|---|---|---|
| `clk` | input | System clock |
| `rst` | input | Synchronous reset, active high |
| `tx_start` | input | One-cycle pulse to send `tx_data` (ignored while busy) |
| `tx_data[7:0]` | input | Byte to send |
| `tx` | output | Serial line, idles high |
| `tx_busy` | output | High from the start bit through the stop bit |

| Parameter | Default | Description |
|---|---|---|
| `CLKS_PER_BIT` | 868 | Clock cycles per bit, passed to `baud_gen` |

### Tests

The self-checking testbench (`tb/tb_uart_tx.v`) runs with `CLKS_PER_BIT = 4` and an `expect_bit` task that checks `tx` and `tx_busy` on every cycle of a bit:
- `tx` idles high before the first frame
- A full frame of `0x4B`: start bit, 8 data bits LSB first, stop bit, then back to idle with `tx_busy` low
- `tx_data` is changed to `0x3A` right after the first frame starts. The first frame must still send `0x4B` (the byte is latched), and the next frame sends `0x3A`

The test bytes are chosen on purpose: `0x4B` is not symmetric, so sending MSB first would fail.
The tests were confirmed to catch bugs by breaking the design (MSB-first order, reading `tx_data` without latching it) and checking for FAILED output.

## Receiver

`uart_rx` turns the serial line back into bytes. It has the same four states as the transmitter, but it has to find the bits on its own:

```
IDLE --rx falls--> START --half bit, rx still 0--> DATA (x8, one sample per bit) --full bit--> STOP --full bit--> IDLE
                     \--half bit, rx back to 1 (glitch)--> IDLE
```

- **Synchronizer:** `rx` comes from outside the chip and is not related to `clk`, so it goes through two flip-flops (`sync1`, `sync2`) before anything uses it. This is the same 2-FF synchronizer as in the debouncer.
- **IDLE:** waits for the line to go low (the falling edge of the start bit).
- **START:** waits half a bit and checks the line again. If it is still 0 it's a real start bit; if it's back to 1 it was a glitch and the receiver returns to IDLE.
- **DATA:** because it started half a bit in, waiting one full bit at a time puts every sample in the **middle** of a bit, as far as possible from the edges where the line is changing. Bits are stored LSB first.
- **STOP:** samples the stop bit. A 1 means the frame is good and `rx_valid` pulses for one cycle. A 0 means the frame is broken, so `framing_error` pulses instead.

The receiver uses its own counter instead of `baud_gen`, because it needs two different waits: half a bit (`CLKS_PER_BIT/2`) for the start bit and a full bit (`CLKS_PER_BIT`) for everything else.

### Interface

| Port | Direction | Description |
|---|---|---|
| `clk` | input | System clock |
| `rst` | input | Synchronous reset, active high |
| `rx` | input | Serial line (asynchronous, idles high) |
| `rx_data[7:0]` | output | Last byte received |
| `rx_valid` | output | One-cycle pulse when a good byte is in `rx_data` |
| `framing_error` | output | One-cycle pulse when the stop bit was 0 |

| Parameter | Default | Description |
|---|---|---|
| `CLKS_PER_BIT` | 868 | Clock cycles per bit |

### Tests

The self-checking testbench (`tb/tb_uart_rx.v`) drives `rx` directly with a `send_byte` task, so the receiver is tested on its own and not only against the transmitter:
- A good frame of `0x4B` is received with `rx_valid` and no `framing_error`
- A frame with a 0 stop bit raises `framing_error` and not `rx_valid`
- A one-cycle glitch on the idle line produces no output, and the next real byte (`0x3A`) is still received correctly

The tests were confirmed to catch bugs by breaking the design (storing bits MSB first, removing the half-bit glitch check) and checking for FAILED output.

## Loopback test

`tb/tb_uart_loopback.v` connects a `uart_tx` to a `uart_rx` with a single wire, the way two chips would be connected, and sends **all 256 byte values** through it.
For each byte it pulses `tx_start`, waits for `rx_valid`, checks that `rx_data` matches what was sent, and waits for `tx_busy` to drop before the next byte.
At the end it checks that `framing_error` never pulsed.

As an experiment, running the receiver at `CLKS_PER_BIT = 5` while the transmitter stays at 4 (a 25% baud rate mismatch) makes almost every byte come back wrong. This is why both ends of a UART have to agree on the baud rate.

## Running it

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and GTKWave.

```bash
make sim                   # loopback test over all 256 bytes (default), prints PASS or FAILED
make sim TOP=tb_baud_gen   # baud tick generator testbench
make sim TOP=tb_uart_tx    # transmitter testbench
make sim TOP=tb_uart_rx    # receiver testbench
make wave                  # open the waveforms (loads uart.gtkw)
```

## Waveform

![One UART frame](docs/waveform_frame.png)

One frame of the loopback test sending `0x4B`. On `line` you can read the start bit (0), the data bits LSB first (1, 1, 0, 1, 0, 0, 1, 0) and the stop bit (1).
States are numbered 0 = IDLE, 1 = START, 2 = DATA, 3 = STOP.
`rx_state` follows `tx_state` a few cycles late (the 2-flip-flop synchronizer), and it stays in START for only half a bit, so every sample after that lands in the middle of a bit.
`rx_valid` pulses during the stop bit, once the whole byte has been received.

`rx_data` changes from `4A` (the previous byte) to `4B` early in the frame because the receiver writes each bit as it arrives, and `4A` and `4B` differ only in bit 0.
This is why `rx_data` should only be read when `rx_valid` is high.

## Running on the Basys 3

After passing every testbench, the UART runs on a Digilent Basys 3 (Xilinx Artix-7) as an echo test with a PC terminal.

[![Echo test on the Basys 3](docs/basys3_echo.gif)](https://dannymeneses9.github.io/assets/uart-basys3-demo.mp4)

Text typed in PuTTY (COM port, 115200 baud, 8N1) goes over the board's USB-UART to the FPGA, and each byte comes straight back to the screen. The 8 LEDs show the last byte received in binary. [Full-quality video](https://dannymeneses9.github.io/assets/uart-basys3-demo.mp4).

`fpga/uart_top.v` connects the pieces:

- `uart_rx` receives on `RsRx`. Each time `rx_valid` pulses, the byte goes to the LEDs and into `uart_tx` (`tx_start` = `rx_valid`), which sends it back on `RsTx`.
- The center button (`btnC`) is the reset, cleaned up by my debouncer (`N` = 1,000,000, about 10 ms at 100 MHz). Reset also clears the LEDs.
- `tx` is driven from a register, so the line can't glitch while the FSM changes state.

`fpga/basys3.xdc` sets the pins: `clk` W5 (100 MHz), `RsRx` B18, `RsTx` A18, `btnC` U18, `led[7:0]` U16 to V14.

To build it, make a Vivado project for part `xc7a35tcpg236-1` with `rtl/*.v`, the debouncer RTL, `fpga/uart_top.v` and `fpga/basys3.xdc`, generate the bitstream and program the board from Hardware Manager. Then open a serial terminal on the board's COM port at 115200 baud.

## What I learned

- **Testbench code is not hardware.** My first receiver used a `for` loop with `repeat (4) @(posedge clk)` to wait between bits, because that's how I had written my testbench tasks. That can't be synthesized: in hardware a `for` loop is unrolled into copies that all run in the same clock cycle. In RTL, "wait, then do something, then repeat" is always a state register plus a counter.
- **Off-by-one errors hide in counters.** My first `baud_gen` counted up to `CLKS_PER_BIT` instead of `CLKS_PER_BIT - 1`, so every bit was one cycle too long. With `CLKS_PER_BIT = 4` it was worse: a 2-bit counter can never reach 4, so `tick` never fired at all. A testbench that checks exact cycles caught it right away.
- **My first test byte couldn't catch a bit-order bug.** I started with `0xA5` (`1010_0101`), which reads the same forwards and backwards, so a transmitter that sent MSB first still passed. Switching to `0x4B` fixed it. Since then I check my tests by breaking the design on purpose and making sure they fail.
- **A passing test isn't always testing anything.** My first TX test checked `tx_data`, the testbench's own input, instead of `tx`, the output, so it could never fail. A later version only passed because `tx_data` never changed during a frame; changing it right after `tx_start` proved the byte is really latched.
- **Why the receiver samples in the middle of each bit.** It waits half a bit after the start bit's falling edge, then one full bit at a time, so every sample lands as far as possible from the edges where the line is changing. The half-bit check also lets it ignore short glitches on the line.
- **Reusing my debouncer's synchronizer.** `rx` comes from outside the chip with no relation to my clock, so it goes through the same 2-flip-flop synchronizer I built for the button debouncer.
- **Timing in testbenches.** I learned to change inputs on the negative edge and check one time unit after, because changing `rx` on the same edge the receiver samples it is a race. I also hit a reset test that expected the tick one cycle late, because the clock edge where reset is applied already counts as the first cycle.
- **Workflow:** splitting a project into several testbenches with `make sim TOP=...`, using `git pull --rebase` when the remote has new commits, and setting up an iverilog linter in VS Code so syntax errors show up before I run anything.
