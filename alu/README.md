# Parameterized ALU

A combinational arithmetic logic unit in Verilog with a configurable data width (`WIDTH`, default 8) and four status flags.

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

The testbench (`tb/tb_top.v`) runs directed tests on corner cases: zero, wraparound (255 + 1), signed overflow (127 + 1, 128 + 128, 128 - 1), borrow, shift by `WIDTH`, and signed compare. A reference model for broader checking is in progress.

```bash
make sim    # prints PASS or FAILED with a count of mismatches
```
