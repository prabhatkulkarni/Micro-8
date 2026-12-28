`timescale 1ns / 1ps
module tb_register_bank #(
    parameter DEPTH = 8,
    parameter ADDR_WIDTH = (DEPTH == 1) ? 1 : $clog2(DEPTH),
    parameter WIDTH = 8
);
wire [WIDTH -1:0] rd_a ,rd_b;
reg wr_en ,clk,rst;
reg [ADDR_WIDTH-1:0] rd_a_addr,rd_b_addr;
reg [WIDTH-1:0] wr;
reg [ADDR_WIDTH-1:0] wr_addr ;

register_file #(
.DEPTH(DEPTH),
.ADDR_WIDTH(ADDR_WIDTH),
.WIDTH(WIDTH))dut(
    .rd_a(rd_a),
    .rd_b(rd_b),
    .clk(clk),
    .rst(rst),
    .wr_en(wr_en),
    .rd_a_addr(rd_a_addr),
    .rd_b_addr(rd_b_addr),
    .wr(wr),
    .wr_addr(wr_addr)
    );
initial clk = 0;
always #5 clk = ~clk;
initial begin
//initalization
    rst =0;
    wrt_en = 0;
    rd_a_addr =0;
    rd_b_addr = 0;
    wrt =0;
    wrt_addr =0;
//rst enabble =0
rst =1;
@(posedge clk);
#1;
@(negedge clk);
rst =0;
wrt_en = 1;
wrt_addr = 3'd2;
wrt = 8'hA5;

@(negedge clk);
wrt_en = 0;
wrt_addr = 3'd2;
wrt = 8'hFF;

@(posedge clk);
#1;

rd_a_addr = 3'd2;
#1;

if (rd_a !== 8'hA5)
    $error("Write disable test failed");
else
    $display("Write disable test passed");
@(posedge clk);
#1;

rd_b_addr = 3'd2;
#1;

if (rd_b !== 8'hA5)
    $error("Write disable test failed");
else
    $display("Write disable test passed");


//testing independent reading
@(negedge clk);
wrt_en = 1;
wrt_addr = 3'd4;
wrt = 8'hFF;

@(posedge clk);
#1;
rd_b_addr = 3'd4;
#1;
if ((rd_b !== 8'hFF)||(rd_a !==8'hA5))
    $error("Different READ   test failed");
else
    $display("Different READ  test passed");
//over writing test 
@(negedge clk);
wrt_addr = 3'd4;
wrt = 8'h31;
@(posedge clk);
#1;
rd_b_addr = 3'd4;
#1;
if (rd_b !== 8'h31)
    $error("OVERWRITING   test failed");
else
    $display("OVERWRITNG test passed");
//reset and enable priority
@(negedge clk);
wrt_en =1;
rst =1;
wrt_addr = 3'd5;
wrt = 8'hCF;

@(posedge clk);
#1;
rd_a_addr = 3'd5;
#1;
if ((rd_b !== 8'h00)||(rd_a !==8'h00))
    $error("reset priority test failed");
else
    $display("reset priority test passed");

$display("Simulation completed");
$finish;
end
endmodule
