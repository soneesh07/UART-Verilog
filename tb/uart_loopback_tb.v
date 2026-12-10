`timescale 1ns/1ns

// Self-checking TX -> RX loopback test.
// Sends several bytes through uart_tx into uart_rx and compares what arrives.
module uart_loopback_tb;

reg        clk;
reg        reset;
reg        start;
reg  [7:0] data_in;

wire       tx_busy;
wire       tx_done;
wire       tx_line;
wire [7:0] rx_data;
wire       rx_busy;
wire       rx_done;

uart_loopback #(.BAUD_COUNT(8)) dut (
    .clk(clk),
    .reset(reset),
    .start(start),
    .data_in(data_in),
    .tx_busy(tx_busy),
    .tx_done(tx_done),
    .tx_line(tx_line),
    .rx_data(rx_data),
    .rx_busy(rx_busy),
    .rx_done(rx_done)
);

// 10 ns clock
initial clk = 1'b0;
always #5 clk = ~clk;

integer errors;
integer checked;
reg [7:0] expected;

// Send one byte and check what the receiver reports.
task send_and_check;
    input [7:0] byte_in;
    begin
        expected = byte_in;

        // one-clock start pulse, driven away from the active clock edge
        @(negedge clk);
        data_in = byte_in;
        start   = 1'b1;
        @(negedge clk);
        start   = 1'b0;

        // receiver pulses done in the middle of the stop bit
        @(posedge rx_done);
        checked = checked + 1;
        if(rx_data !== expected) begin
            errors = errors + 1;
            $display("FAIL: sent %b (%h) received %b (%h)", expected, expected, rx_data, rx_data);
        end
        else
            $display("PASS: sent %b (%h) received %b (%h)", expected, expected, rx_data, rx_data);

        // transmitter finishes the stop bit later; wait until it is idle again
        @(posedge tx_done);
        @(negedge clk);
        @(negedge clk);
    end
endtask

initial begin
    errors  = 0;
    checked = 0;
    reset   = 1'b1;
    start   = 1'b0;
    data_in = 8'h00;

    #20;
    reset = 1'b0;
    repeat(5) @(posedge clk);

    send_and_check(8'hA5);
    send_and_check(8'hB2);
    send_and_check(8'h01);
    send_and_check(8'h80);
    send_and_check(8'hFF);
    send_and_check(8'h00);
    send_and_check(8'h55);
    send_and_check(8'h3C);

    repeat(10) @(posedge clk);

    $display("----------------------------");
    $display("Bytes checked = %0d, errors = %0d", checked, errors);
    if(errors == 0 && checked == 8)
        $display("TEST PASSED");
    else
        $display("TEST FAILED");
    $finish;
end

// Watchdog: 8 bytes take roughly 8 x 800 ns; stop well after that.
initial begin
    #200000;
    $display("TEST FAILED: timeout (receiver never raised done)");
    $finish;
end

initial begin
    $dumpfile("uart_loopback.vcd");
    $dumpvars(0, uart_loopback_tb);
end

endmodule
