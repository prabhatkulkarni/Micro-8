`timescale 1ns / 1ps
module tb_micro8_datapath;
reg clk,rst,wr_en,wb_select;
wire Z,N,C,V;
reg [2:0] rd_a_addr,rd_b_addr,wr_addr;
reg [3:0] alu_control;
reg [7:0] external_wb_data;
wire  [7:0] alu_result;
reg [7:0]wr;
micro8_datapath dut(
    .clk(clk),
    .rst(rst),
    .wr_en(wr_en),
    .rd_a_addr(rd_a_addr),
    .rd_b_addr(rd_b_addr),
    .wr_addr(wr_addr),
    .alu_control(alu_control),
    .wb_select(wb_select),
    .external_wb_data(external_wb_data),
    .alu_result(alu_result),
    .Z(Z),
    .N(N),
    .C(C),
    .V(V)
    );
always #5 clk = ~clk;

//write task
task write_register;
    input [2:0] addr;
    input [7:0] value_in;

    begin
        @(negedge clk);
        wr_en = 1'b1;
        wb_select = 1'b1;
        wr_addr = addr;
        external_wb_data = value_in;

        @(posedge clk);
        #1;
    end
endtask
// check operation task
task operation_check;
    input [2:0] read_addr_a;
    input [2:0] read_addr_b;
    input [2:0] write_addr;
    input [3:0] op;
    input [7:0] expected_value;

    begin
        @(negedge clk);

        wb_select = 1'b0;
        alu_control = op;
        rd_a_addr = read_addr_a;
        rd_b_addr = read_addr_b;
        wr_addr = write_addr;
        wr_en = 1'b1;

        #1;

        if (alu_result !== expected_value)
            $error("FAIL: OP=%b Expected=%h Actual=%h",
                   op, expected_value, alu_result);
        else
            $display("PASS: OP=%b Result=%h",
                     op, alu_result);

        @(posedge clk);
        #1;
    end
endtask
// check read value
task check_register;
    input [2:0] addr;
    input [7:0] expected_value;

    begin
        rd_a_addr = addr;
        #1;

        if (dut.rd_a !== expected_value)
            $error("FAIL: R%0d Expected=%h Actual=%h",
                   addr, expected_value, dut.rd_a);
        else
            $display("PASS: R%0d = %h", addr, dut.rd_a);
    end
endtask
initial begin
    clk = 0;
    rst = 1;
    wr_en = 0;
    wb_select = 0;

    alu_control = 0;
    rd_a_addr = 0;
    rd_b_addr = 0;
    wr_addr = 0;
    external_wb_data = 0;

    // reset
    repeat(2) @(posedge clk);
    @(negedge clk);
    rst = 0;
    check_register(3'd4,8'h00); 
    // initialize registers
    write_register(3'd1, 8'h08);
    write_register(3'd2, 8'h03);

    // ADD R1 + R2, write result into R3
    operation_check(3'd1, 3'd2, 3'd3, 4'b0000, 8'h0B);
    check_register(3'd3,8'h0B); 
    //SUB R1 -R2 , writeback to R3
    operation_check(3'd1, 3'd2, 3'd3, 4'b0001, 8'h05);
    check_register(3'd3,8'h05); 
    // LOAD xA9 to R4
    write_register(3'd4, 8'hA9);
    check_register(3'd4,8'hA9);
    //write disable check
    #1;
    @(negedge clk);
    wr_en = 0;
    wb_select = 1'b1;
    wr_addr = 3'd4;
    external_wb_data = 8'h63;
    check_register(3'd4,8'hA9);
    $display("DATAPATH TEST COMPLETED");
    $finish;
end
endmodule   
