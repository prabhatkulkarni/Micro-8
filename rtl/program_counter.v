`timescale 1ns / 1ps
module program_counter(
    input clk,
    input rst,
    input pc_en,
    input [11:0] pc_next,
    output reg [11:0] pc
    );
always @(posedge clk) begin
if(rst)
    pc <= 12'd0;
else if(pc_en)
    pc <= pc_next;
end
endmodule
