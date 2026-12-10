# UART in Verilog (TX + RX)

8-N-1 UART (1 start bit, 8 data bits LSB first, no parity, 1 stop bit): transmitter, receiver
and a TX -> RX loopback top, merged from two earlier repositories
(`UART-Transmitter-Verilog` and `UART-Receiver-Verilog`). Both original git histories are kept.

## Layout

```
UART-Verilog/
├── rtl/
│   ├── baud_counter.v        shared (parameter BAUD_COUNT, `half` input for the RX)
│   ├── bit_counter.v         shared (was an identical copy in each repo)
│   ├── tx_shift_register.v   was `shift_register` in the TX repo
│   ├── rx_shift_register.v   was `shift_register` in the RX repo
│   ├── uart_tx.v             transmitter FSM
│   ├── uart_rx.v             receiver FSM (now samples mid-bit)
│   └── uart_loopback.v       TX wired to RX
├── tb/
│   ├── uart_tx_tb.v          original TX testbench (display only)
│   ├── uart_rx_tb.v          original RX testbench (self-checking, one byte)
│   └── uart_loopback_tb.v    new: 8 bytes TX -> RX, self-checking
├── docs/                     the two original READMEs
├── Makefile
└── README.md
```

Why files were split: both repos defined `baud_counter`, `bit_counter` and `shift_register`
inside their top file. Compiling TX and RX together would give duplicate-module errors
(and the two `shift_register`s are different designs), so the shared ones are now single files
and the two shift registers have distinct names.

## Run (Icarus Verilog)

With make:

```bash
make loopback     # TX -> RX, 8 bytes
make tx           # original TX test
make rx           # original RX test
```

Without make (PowerShell / cmd), from the repo root:

```bash
mkdir build
iverilog -o build/loopback_sim rtl/baud_counter.v rtl/bit_counter.v rtl/tx_shift_register.v rtl/rx_shift_register.v rtl/uart_tx.v rtl/uart_rx.v rtl/uart_loopback.v tb/uart_loopback_tb.v
vvp build/loopback_sim
```

Expected last lines of the loopback run:

```
Bytes checked = 8, errors = 0
TEST PASSED
```

Waveform: `gtkwave uart_loopback.vcd`

## Behaviour change in the receiver (important)

The original receiver sampled `rx` right on the bit boundaries, the same clock edge where the
transmitter changes the line. Fed by the original transmitter, that is a race, and a
hand-built cycle model of the original RTL returned wrong bytes for 4 of 7 test bytes
(e.g. sent `10100101`, got `10100100`). The receiver now waits half a bit period in its START state
(`half` input of `baud_counter`) so it samples in the middle of every bit, and shifts on all 8
data ticks. `done` pulses for one clock mid-stop-bit while `data_out` holds the byte.
The transmitter is unchanged. Details in `docs/MERGE_NOTES.md`.

## Parameters

`BAUD_COUNT` (clocks per bit, default 8, must be even, 4 to 512) on `uart_tx`, `uart_rx`
and `uart_loopback`.

## Next steps (from the original TODO lists)

Framing-error check on the stop bit, parity, configurable data width, 16x oversampling,
a real top with synchroniser flip-flop on `rx` and FIFO between the two.

## Author

Soneesh Dega, IIT Kharagpur.
