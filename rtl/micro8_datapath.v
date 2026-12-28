`timescale 1ns / 1ps
module micro8_datapath(
    input clk,
    input rst,
    input wr_en,
    input [2:0] rd_a_addr,
    input [2:0] rd_b_addr,
    input [2:0] wr_addr,
    input [3:0] alu_control,
    input wb_select,
    input [7:0] external_wb_data,
    output [7:0] alu_result,
    output Z,
    output N,
    output C,
    output V
    );
wire  [7:0]rd_a,rd_b;
wire [7:0] wb_data;
assign wb_data = wb_select ? external_wb_data : alu_result;
alu alu1(
    .alu_control(alu_control),
    .reg_a(rd_a),
    .reg_b(rd_b),
    .y(alu_result),
    .Z(Z),
    .N(N),
    .C(C),
    .V(V)   
);

register_file r_file(
.rd_a(rd_a),
.rd_b(rd_b),
.wr_en(wr_en),
.rd_a_addr(rd_a_addr),
.rd_b_addr(rd_b_addr),
.wr(wb_data),
.clk(clk),
.rst(rst),
.wr_addr(wr_addr)
);

endmodule
