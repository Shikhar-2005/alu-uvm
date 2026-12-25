# ALU with a UVM testbench

An 8-bit ALU in SystemVerilog, verified with a small UVM environment that checks
every result against an independent model.

## The design

`rtl/alu.sv` accepts one operation per cycle and returns the result on the next one.
Both sides use valid/ready handshakes, so the ALU holds a result until it is taken.

| Code | Operation | Result |
|---|---|---|
| 0 | ADD | `a + b` |
| 1 | SUB | `a - b` |
| 2 | AND | `a & b` |
| 3 | OR | `a \| b` |
| 4 | XOR | `a ^ b` |
| 5 | NOT | `~a` |
| 6 | SLL | `a` shifted left by `b[2:0]` |
| 7 | SRL | `a` shifted right by `b[2:0]` |
| 8 | ROL | `a` rotated left by `b[2:0]` |
| 9 | ROR | `a` rotated right by `b[2:0]` |
| A | EQ | 1 if `a == b`, else 0 |
| B | LT | 1 if `a < b` (unsigned), else 0 |
| C | GT | 1 if `a > b` (unsigned), else 0 |

Codes D to F raise `illegal` and return 0.

Flags: `zero`, `negative` (top bit), `carry` (carry out of ADD, borrow of SUB) and
`overflow` (signed overflow of ADD and SUB).

## The testbench

```
sequence -> sequencer -> driver -> ALU -> monitor -> scoreboard
                                                  -> coverage
```

- **Driver:** sends requests with random gaps, and separately decides when results are taken.
- **Scoreboard:** recomputes each result with plain integer arithmetic, so it does not copy the design's logic.
- **Coverage:** 66 bins: zero and non-zero results for each operation, every shift amount, and every carry/overflow combination.
- **Assertions** (`tb/alu_if.sv`): a waiting result must not change, and every accepted request must be answered on the next cycle.

| Test | What it checks |
|---|---|
| `alu_random_test` | 2,000 random operations |
| `alu_corner_test` | Every operation with every pair of 7 corner values, then 2,000 random ones. Fails unless all 66 bins are hit |
| `alu_backpressure_test` | Results are taken only 30% of the time |
| `alu_illegal_test` | Unused codes mixed with valid ones |

## Running it

**Verilator** (5.054 or newer, with the `z3` solver installed):

```bash
git clone https://github.com/chipsalliance/uvm-verilator ../uvm-verilator
make                                  # all tests; the first build takes a few minutes
make run TEST=alu_corner_test SEED=7  # one test
```

**Questa** (not tried yet):

```bash
make questa TEST=alu_corner_test
```

## Files

```
rtl/alu_pkg.sv      operation codes and flags
rtl/alu.sv          the ALU
tb/alu_if.sv        signals and assertions
tb/alu_*.svh        UVM classes
tb/tb_top.sv        clock, reset and connections
```
