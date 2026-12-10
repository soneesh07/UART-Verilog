# Merge notes

## Git history

`git log --graph` shows the two original histories as branches merged into one repo:

* TX history (5 commits) merged under `tx/`, then moved to `rtl/` and `tb/`.
* RX history (3 commits) merged under `rx/`, then moved the same way.
* The move commit is a pure rename (`git mv`), so `git log --follow rtl/uart_tx.v` still reaches the original commits.

## File changes

| Original | Now |
|---|---|
| TX repo `uart_tx.v` | `rtl/uart_tx.v` (submodules removed, `BAUD_COUNT` parameter, `half(1'b0)`) |
| TX repo `uart__tx_tb.v` (double underscore) | `tb/uart_tx_tb.v` (name fixed, content unchanged) |
| RX repo `uart_rx.v` | `rtl/uart_rx.v` (mid-bit sampling, see below) |
| RX repo `uart_rx_tb.v` | `tb/uart_rx_tb.v` (unchanged) |
| `baud_counter`, `bit_counter` (identical in both) | one file each in `rtl/` |
| `shift_register` (two different designs) | `tx_shift_register`, `rx_shift_register` |
| two READMEs | `docs/TX_original_README.md`, `docs/RX_original_README.md` |
| two `.gitignore` | RX one kept, plus `build/` |

## Receiver timing problem and fix

Original RX: START waits one full bit time from the moment it sees `rx = 0`, then DATA ticks once per bit time, so sampling points sit at the bit boundaries. The original DATA state also shifted only 7 times (the 8th tick, `bit_done`, went straight to STOP).
The original RX testbench passes in my model of it (the testbench drives bits from its own clock), but with the real transmitter the line changes on the same edge the receiver samples.

Fix: `baud_counter` has a `half` input. The RX sets it in START, so the first tick comes after BAUD_COUNT/2 clocks, i.e. in the middle of the start bit, and every following tick is a full bit time later, in the middle of each data bit. DATA now shifts on all 8 ticks.

## What was and was not verified

Not run: no Verilog simulator (Icarus, Verilator, Yosys) was available in the session and installs were blocked, so none of the `.v` files, including the original ones, have been compiled or simulated here.

Done instead:

* Static check of the Verilog files: one module per name, begin/end and module/endmodule balanced, every instance's named ports match the module declaration.
* A Python cycle model of the original RTL and of the new RX (hand translation, not generated from the Verilog):
  * original TX -> original RX: 4 of 7 bytes wrong;
  * original TX -> new RX: all 256 byte values correct, one `done` per frame; 7 bytes back-to-back correct;
  * original RX testbench pattern -> new RX: 10110010 for three different drive-timing offsets.

The model could differ from the real RTL if I translated something wrongly, so run `make loopback`, `make tx` and `make rx` and treat that output as the real result.
