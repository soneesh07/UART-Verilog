// Parallel-in / serial-out shift register for the transmitter (LSB first).
// Was `shift_register` in the original transmitter repo; renamed so it does not
// clash with the receiver's shift register.
module tx_shift_register(
    input clk,
    input reset,
    input [7:0] data_in,
    input load,
    input shift,
    output tx_bit
);
reg [7:0] shift_reg;
assign tx_bit = shift_reg[0];
always @(posedge clk or posedge reset) begin
    if(reset) begin
        shift_reg <= 8'b0;
    end
    else begin
        if(load) begin
            shift_reg<=data_in;
        end
        else begin
            if(shift) begin
                shift_reg<=shift_reg>>1;
            end
        end
    end
end
endmodule
