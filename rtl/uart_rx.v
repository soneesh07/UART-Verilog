// UART receiver: 1 start bit, 8 data bits (LSB first), 1 stop bit, no parity.
// Submodules (baud_counter, bit_counter, rx_shift_register) live in their own files.
//
// Change from the original receiver repo: mid-bit sampling.
//   In START the baud counter runs for half a bit period (half = 1), so every
//   later baud tick falls in the MIDDLE of a bit instead of on its edge.
//   DATA shifts on every one of the 8 data ticks; STOP waits one more full bit.
//   `done` pulses for one clock in the middle of the stop bit, and `data_out`
//   holds the received byte while `done` is high.
module uart_rx #(parameter BAUD_COUNT = 8)(
    input clk,
    input reset,
    input rx,

    output [7:0] data_out,
    output reg busy,
    output reg done
);

localparam IDLE  = 2'b00;
localparam START = 2'b01;
localparam DATA  = 2'b10;
localparam STOP  = 2'b11;

reg [1:0] current, next;

wire baud_done;
wire bit_done;
wire [7:0] rx_data;
reg shift;

baud_counter #(.BAUD_COUNT(BAUD_COUNT)) bc(
    .clk(clk),
    .reset(reset),
    .enable(current != IDLE),
    .half(current == START),
    .baud_done(baud_done)
);

bit_counter btc(
    .clk(clk),
    .reset(reset),
    .baud_done(baud_done),
    .enable(current == DATA),
    .bit_done(bit_done)
);

rx_shift_register sr(
    .clk(clk),
    .reset(reset),
    .rx(rx),
    .shift(shift),
    .data_out(rx_data)
);

always @(posedge clk or posedge reset) begin
    if(reset)
        current <= IDLE;
    else
        current <= next;
end

always @(*) begin
    next  = current;
    shift = 1'b0;
    case(current)
        IDLE: begin
            if(!rx)
                next = START;
        end

        START: begin
            if(baud_done)
                next = DATA;
        end

        DATA: begin
            if(baud_done) begin
                shift = 1'b1;
                if(bit_done)
                    next = STOP;
            end
        end

        STOP: begin
            if(baud_done)
                next = IDLE;
        end

        default: begin
            next = IDLE;
        end
    endcase
end

always @(*) begin
    busy = 1'b0;
    done = 1'b0;

    case(current)
        IDLE: begin
            busy = 1'b0;
            done = 1'b0;
        end

        START: begin
            busy = 1'b1;
            done = 1'b0;
        end

        DATA: begin
            busy = 1'b1;
            done = 1'b0;
        end

        STOP: begin
            busy = 1'b1;
            done = baud_done;
        end
    endcase
end

assign data_out = rx_data;

endmodule
