// Top level: UART transmitter wired straight into the UART receiver.
// Used for the TX -> RX loopback test; also a template for a real top that
// brings `tx_line` and `rx` out to pins.
module uart_loopback #(parameter BAUD_COUNT = 8)(
    input        clk,
    input        reset,

    // transmit side
    input        start,
    input  [7:0] data_in,
    output       tx_busy,
    output       tx_done,

    // the serial line between TX and RX
    output       tx_line,

    // receive side
    output [7:0] rx_data,
    output       rx_busy,
    output       rx_done
);

uart_tx #(.BAUD_COUNT(BAUD_COUNT)) u_tx (
    .clk(clk),
    .reset(reset),
    .start(start),
    .data_in(data_in),
    .tx(tx_line),
    .busy(tx_busy),
    .done(tx_done)
);

uart_rx #(.BAUD_COUNT(BAUD_COUNT)) u_rx (
    .clk(clk),
    .reset(reset),
    .rx(tx_line),
    .data_out(rx_data),
    .busy(rx_busy),
    .done(rx_done)
);

endmodule
