// Serial-in / parallel-out shift register for the receiver (LSB arrives first).
// Was `shift_register` in the original receiver repo; renamed so it does not
// clash with the transmitter's shift register.
module rx_shift_register(
    input clk,
    input reset,
    input rx,
    input shift,
    output [7:0] data_out
);
reg [7:0] shift_reg;
assign data_out = shift_reg;

always @(posedge clk or posedge reset) begin
    if(reset)
        shift_reg <= 8'b0;
    else if(shift)
        shift_reg <= {rx, shift_reg[7:1]};
end
endmodule
