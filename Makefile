# Needs Icarus Verilog (iverilog / vvp). On Windows without make, run the
# commands from the README by hand.

IVERILOG ?= iverilog
VVP      ?= vvp

COMMON = rtl/baud_counter.v rtl/bit_counter.v
TX_SRC = $(COMMON) rtl/tx_shift_register.v rtl/uart_tx.v
RX_SRC = $(COMMON) rtl/rx_shift_register.v rtl/uart_rx.v
ALL_SRC = $(COMMON) rtl/tx_shift_register.v rtl/rx_shift_register.v \
          rtl/uart_tx.v rtl/uart_rx.v rtl/uart_loopback.v

.PHONY: all tx rx loopback clean

all: tx rx loopback

build:
	mkdir -p build

tx: build
	$(IVERILOG) -o build/tx_sim $(TX_SRC) tb/uart_tx_tb.v
	$(VVP) build/tx_sim

rx: build
	$(IVERILOG) -o build/rx_sim $(RX_SRC) tb/uart_rx_tb.v
	$(VVP) build/rx_sim

loopback: build
	$(IVERILOG) -o build/loopback_sim $(ALL_SRC) tb/uart_loopback_tb.v
	$(VVP) build/loopback_sim

clean:
	rm -rf build *.vcd
