# Parameterized ALU

A combinational arithmetic logic unit in Verilog with a configurable data width (`WIDTH`, default 8) and four status flags.
`WIDTH` must be a power of 2.

## Operations

| `op` | Operation | Notes |
|---|---|---|
| `000` | `a + b` | Sets `carry` and signed `overflow` |
| `001` | `a - b` | Computed as `a + ~b + 1`; `carry` = no borrow |
| `010` | `a & b` | |
| `011` | `a \| b` | |
| `100` | `a ^ b` | |
| `101` | `a << b` | Shift amount uses the low `log2(WIDTH)` bits of `b` |
| `110` | `a >> b` | Logical shift |
| `111` | `a < b` (signed) | Result is 1 or 0 |

## Interface

| Port | Direction | Width | Description |
|---|---|---|---|
| `a`, `b` | input | `WIDTH` | Operands |
| `op` | input | 3 | Operation select |
| `result` | output | `WIDTH` | Result |
| `zero` | output | 1 | `result` is 0 |
| `negative` | output | 1 | MSB of `result` |
| `carry` | output | 1 | Carry out (add) or no-borrow (subtract) |
| `overflow` | output | 1 | Signed overflow (add and subtract) |

## Verification

The testbench (`tb/tb_top.v`) is self-checking and has two parts:

- **Directed tests** (at `WIDTH = 8`): hand-calculated corner cases including zero, wraparound (255 + 1), signed overflow (127 + 1, 128 + 128, 128 − 1), borrow (0 − 1), shift by `WIDTH`, and signed compare.
- **Exhaustive test:** every combination of `a`, `b` and `op` is checked against a behavioral reference model that computes each output from its definition (integer arithmetic, `$signed` range checks for overflow). That's 2,048 cases at `WIDTH = 4` and 524,288 at `WIDTH = 8`, all passing.

The tests were also confirmed to catch bugs by intentionally breaking the design and checking for FAIL output.

```bash
make sim    # prints PASS or FAILED with a count of mismatches
make wave   # opens the waveform in GTKWave
```

To test another width, change `localparam WIDTH` in `tb/tb_top.v`.

## Design Notes

- Signed overflow is detected solely from the MSBs of the operands and the result. For addition, there is overflow only when both MSBs match and differ from the MSB of the result. For subtraction, overflow occurs when the MSBs of the operands differ and the result's MSB differs from `a`'s MSB.
- Latches are avoided by assigning default values at the top of `always @(*)` blocks.
- The independent reference model is used to check the ALU. It uses integer arithmetic and range checks instead of bit conventions used in the ALU, so a bug in the ALU's approach can't be repeated and missed.
- Inverting `b` within a `WIDTH+1` bit expression flips the zero bit added when widening, which breaks the carry. Because of this, `b` was inverted in a separate `WIDTH`-bit wire before extending to `WIDTH+1`.