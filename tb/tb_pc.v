`timescale 1ns / 1ps
module tb_pc;
reg clk,rst,pc_en;
reg [11:0] pc_next;
wire [11:0] pc;

program_counter dut(
    .clk(clk),
    .rst(rst),
    .pc_en(pc_en),
    .pc_next(pc_next),
    .pc(pc)
);
task check_pc;
    input [11:0] expected_pc;

    begin
        #1;

        if (pc !== expected_pc)
            $error("FAIL: Expected PC=%h, Actual PC=%h",
                   expected_pc, pc);
        else
            $display("PASS: PC=%h", pc);
    end
endtask
always #5 clk =~clk;
initial begin
    clk = 0;
    rst = 0;
    pc_en = 0;
    pc_next = 0;

    // Reset
    @(negedge clk);
    rst = 1;
    @(posedge clk);
    check_pc(12'h000);

    // Load address
    @(negedge clk);
    rst = 0;
    pc_en = 1;
    pc_next = 12'h12A;
    @(posedge clk);
    check_pc(12'h12A);

    // Hold address
    @(negedge clk);
    pc_en = 0;
    pc_next = 12'h030;
    @(posedge clk);
    check_pc(12'h12A);

    // Reset priority
    @(negedge clk);
    rst = 1;
    pc_en = 1;
    pc_next = 12'h050;
    @(posedge clk);
    check_pc(12'h000);
    // Consecutive update
    @(negedge clk);
    rst = 0;
    pc_en = 1;
    pc_next = 12'h025;
    @(posedge clk);
    check_pc(12'h025);
    $display("PC VERIFICATION COMPLETED");
    $finish;
end
endmodule 
