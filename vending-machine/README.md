# Vending Machine FSM

A Moore finite state machine in Verilog for a vending machine that sells an item for 15 cents.
It accepts nickels (`N`, 5 cents) and dimes (`D`, 10 cents) and raises `dispense` for one cycle once 15 cents or more has been inserted.
A companion rising-edge detector (`edge_detect`) turns a held input into a one-cycle pulse, so one coin is counted once.

## States

The state is the amount inserted so far. Each state is a 2-bit `localparam`.

| State | Encoding | Amount | `N` (nickel) | `D` (dime) | No coin |
|---|---|---|---|---|---|
| `S0` | `00` | 0¢ | `S5` | `S10` | `S0` |
| `S5` | `01` | 5¢ | `S10` | `S15` | `S5` |
| `S10` | `10` | 10¢ | `S15` | `S15` | `S10` |
| `S15` | `11` | 15¢, dispense | `S5` | `S10` | `S0` |

`dispense` is high only in `S15`, so it depends on the state alone (Moore output) and lasts exactly one cycle.

## Interface

### `vending_fsm`

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | System clock |
| `rst` | input | 1 | Synchronous reset, active high (returns to `S0`) |
| `N` | input | 1 | Nickel inserted (one-cycle pulse) |
| `D` | input | 1 | Dime inserted (one-cycle pulse) |
| `dispense` | output | 1 | High for one cycle when the item is dispensed |

### `edge_detect`

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | System clock |
| `sig_in` | input | 1 | Input level (for example a held coin button) |
| `pulse` | output | 1 | High for one cycle on each 0 → 1 change of `sig_in` |

## Verification

Both modules have self-checking testbenches in `sim/` that run with a 100 MHz clock and print PASSED or FAILED with a count of errors.

`sim/tb_vending_fsm.v` checks `dispense` after every coin:

- **Exact payment:** N N N, D N, N D.
- **Overpayment:** D D (20¢) still dispenses.
- **Idle hold:** a nickel, five idle cycles, then two more nickels. The FSM keeps its amount while no coin is inserted.
- **Reset mid-sequence:** two nickels, then reset. The next nickel starts again from 0¢.
- **Coin during dispense:** a nickel inserted in the same cycle as `dispense` counts toward the next purchase, so two more nickels dispense again.
- `dispense` is checked low one cycle after every dispense, so it never stays high.

`sim/tb_edge_detect.v` checks `pulse` for a 1-cycle press, a 5-cycle press, a 20-cycle press, two presses in a row, and no press. Each press gives exactly one pulse, however long it is held.

The tests were also confirmed to catch bugs by intentionally breaking the design and checking for FAIL output.

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/) and [GTKWave](https://gtkwave.sourceforge.net/).

```bash
cd vending-machine
iverilog -g2012 -o fsm.vvp src/vending_fsm.v sim/tb_vending_fsm.v
vvp fsm.vvp                    # prints PASSED or FAILED
gtkwave tb_vending_fsm.vcd     # open the waveform

iverilog -g2012 -o edge.vvp src/edge_detect.v sim/tb_edge_detect.v
vvp edge.vvp
```

## Design Notes

- The design is split into the three standard FSM blocks: a clocked state register, combinational next-state logic in `always @(*)`, and a separate output assignment.
- `next = current;` at the top of the next-state block gives every path a default, which avoids latches and makes "no coin" hold the current state. A `default` case returns to `S0`.
- In `S15` the FSM checks for a coin instead of always returning to `S0`, so a coin inserted while the item is dispensing isn't lost.
- If `N` and `D` are both high in the same cycle, the nickel is counted (it's checked first).
- Overpayment is accepted but no change is returned: 10¢ + 10¢ goes to `S15` like 15¢ does.
- The FSM counts `N` and `D` every cycle they are high, so it expects one-cycle pulses. `edge_detect` provides that from a held input. Its output is combinational (`sig_in & ~sig_prev`), so the pulse appears in the same cycle the input rises.
