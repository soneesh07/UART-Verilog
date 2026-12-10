// Counts data bits (0..BIT_SIZE-1) on each baud tick while `enable` is high.
// `bit_done` is high on the baud tick that belongs to the last data bit.
// Identical copy was used in both the original TX and RX repositories.
module bit_counter(
    input clk,
    input reset,
    input baud_done,
    input enable,
    output bit_done
);
reg [2:0] bit_count;
parameter BIT_SIZE = 4'd8;
assign bit_done = (bit_count == BIT_SIZE-1) && baud_done && enable;
always @(posedge clk or posedge reset) begin
    if(reset) begin
        bit_count<= 1'b0;
    end
    else begin
        if(baud_done && enable) begin
            if(bit_count == BIT_SIZE-1'b1) begin
                bit_count <=1'b0;
            end
            else
                bit_count<= bit_count + 1'b1;
        end
        else begin
            if(!enable) begin
                bit_count<=0;
            end
        end
    end
end
endmodule
