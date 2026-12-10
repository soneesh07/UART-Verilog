// UART transmitter: 1 start bit, 8 data bits (LSB first), 1 stop bit, no parity.
// Submodules (baud_counter, bit_counter, tx_shift_register) live in their own files.
// FSM and behaviour are unchanged from the original transmitter repo.
module uart_tx #(parameter BAUD_COUNT = 8)(
    input clk,
    input reset,
    input start,
    input [7:0] data_in,
    output reg tx,
    output reg busy,
    output reg done
);

localparam IDLE  = 2'b00;
localparam START = 2'b01;
localparam DATA  = 2'b10;
localparam STOP  = 2'b11;

reg [1:0] current;
reg [1:0] next;

wire baud_done;
wire bit_done;
wire tx_bit;
reg load;
reg shift;

baud_counter #(.BAUD_COUNT(BAUD_COUNT)) bc(
    .clk(clk),
    .reset(reset),
    .enable(current != IDLE),
    .half(1'b0),
    .baud_done(baud_done)
);

bit_counter btc(
    .clk(clk),
    .reset(reset),
    .baud_done(baud_done),
    .enable(current == DATA),
    .bit_done(bit_done)
);

tx_shift_register sr(
    .clk(clk),
    .reset(reset),
    .data_in(data_in),
    .load(load),
    .shift(shift),
    .tx_bit(tx_bit)
);

always @(posedge clk or posedge reset) begin
    if(reset)
        current <= IDLE;
    else
        current <= next;
end

always @(*) begin
    load  = 1'b0;
    shift = 1'b0;
    next  = current;
    case(current)
    IDLE:
        if(start) begin
            next = START;
            load = 1'b1;
        end
    START:
        if(baud_done)
            next = DATA;
    DATA:
        if(baud_done) begin
            shift = 1'b1;
            if(bit_done)
                next = STOP;
        end
    STOP:
        if(baud_done)
            next = IDLE;
    endcase
end

always @(*) begin
    tx   = 1'b1;
    busy = 1'b0;
    done = 1'b0;
    case(current)
    IDLE: begin
        tx   = 1'b1;
        busy = 1'b0;
        done = 1'b0;
    end

    START: begin
        tx   = 1'b0;
        busy = 1'b1;
        done = 1'b0;
    end

    DATA: begin
        tx   = tx_bit;
        busy = 1'b1;
        done = 1'b0;
    end

    STOP: begin
        tx   = 1'b1;
        busy = 1'b0;
        done = baud_done;
    end
    endcase
end

endmodule
