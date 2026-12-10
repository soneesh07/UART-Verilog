// Baud tick generator, shared by the UART transmitter and receiver.
//
// While `enable` is high it counts clock cycles and raises `baud_done` for one
// clock every BAUD_COUNT cycles (one UART bit period).
//
// `half` selects a half-period terminal count (BAUD_COUNT/2). The receiver uses
// it in its START state so the following ticks land in the middle of each bit.
// The transmitter ties it to 0.
//
// BAUD_COUNT must be even and between 4 and 512.
module baud_counter(
    input clk,
    input reset,
    input enable,
    input half,
    output reg baud_done
);
parameter BAUD_COUNT = 8;

reg [8:0] baud;
wire [8:0] terminal = half ? (BAUD_COUNT/2 - 1) : (BAUD_COUNT - 1);

always @(posedge clk or posedge reset) begin
    if(reset) begin
        baud      <= 0;
        baud_done <= 0;
    end
    else begin
        if(enable) begin
            if(baud == terminal) begin
                baud      <= 0;
                baud_done <= 1;
            end
            else begin
                baud      <= baud + 1'b1;
                baud_done <= 0;
            end
        end
        else begin
            baud      <= 0;
            baud_done <= 1'b0;
        end
    end
end

endmodule
