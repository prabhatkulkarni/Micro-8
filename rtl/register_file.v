`timescale 1ns / 1ps
module register_file#(
    parameter DEPTH = 8,
    parameter ADDR_WIDTH = (DEPTH==1)?1:$clog2(DEPTH),
    parameter WIDTH =8)(
    output reg [WIDTH -1:0] rd_a,
    output reg[WIDTH-1:0] rd_b,
    input wr_en,
    input [ADDR_WIDTH-1:0] rd_a_addr,
    input [ADDR_WIDTH-1:0] rd_b_addr,
    input  [WIDTH-1:0] wr,
    input clk,
    input rst,
    input  [ADDR_WIDTH-1:0] wr_addr
    );
integer i;
reg [WIDTH-1:0] memory [0:DEPTH-1];
// combinational
always @(*) begin 
    if (rd_a_addr <DEPTH)
        rd_a = memory[rd_a_addr]; 
    else 
        rd_a = 0; 
    if(rd_b_addr <DEPTH)
        rd_b = memory[rd_b_addr];
     else 
        rd_b = 0;
end
  
//sequenctial
always @(posedge clk )begin
 if(rst)begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] <= {WIDTH{1'b0}};
      end
 else begin 
    if(wr_en)
        if (wr_addr <DEPTH)
            memory[wr_addr] <=  wr;
 end
end
endmodule
