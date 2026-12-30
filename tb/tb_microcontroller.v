`timescale 1ns / 1ps

module tb_microcontroller;
    reg clk,rst,alu_zero;
    reg [3:0] opcode;
    wire  [1:0] pc_src,rf_b_sel;
    wire ir_write,rf_a_sel,reg_write,wb_select,pc_write;
    wire  [3:0] alu_control;
    wire  aluout_write,agu_src,mar_write,mdr_write,mdr_src,mem_read,mem_write,branch_taken_write,halted;
 micro8_controller dut(
    .clk(clk),
    .rst(rst),
    .opcode(opcode),
    .alu_zero(alu_zero),
    .pc_write(pc_write),
    .pc_src(pc_src),
    .ir_write(ir_write),
    .rf_a_sel(rf_a_sel),
    .rf_b_sel(rf_b_sel),
    .reg_write(reg_write),
    .wb_select(wb_select),
    .alu_control(alu_control),
    .aluout_write(aluout_write),
    .agu_src(agu_src),
    .mar_write(mar_write),
    .mdr_write(mdr_write),
    .mdr_src(mdr_src),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .branch_taken_write(branch_taken_write),
    .halted(halted)
    );
localparam [14:0]
           S_FETCH        = 15'b000000000000001,
           S_DECODE       = 15'b000000000000010,
           S_EXEC_R       = 15'b000000000000100,
           S_WRITEBACK    = 15'b000000000001000,
           S_MEM_ADDR     = 15'b000000000010000,
           S_MEM_READ     = 15'b000000000100000,
           S_MEM_CAPTURE  = 15'b000000001000000,
           S_LOAD_WB      = 15'b000000010000000,
           S_STORE_CAPTURE= 15'b000000100000000,
           S_MEM_WRITE    = 15'b000001000000000,
           S_BEQ_COMPARE  = 15'b000010000000000,
           S_BEQ_TARGET   = 15'b000100000000000,
           S_JUMP         = 15'b001000000000000,
           S_HALTED       = 15'b010000000000000,
           S_INVALID      = 15'b100000000000000;
localparam [3:0]
        NOP = 4'b0000,
        ADD = 4'b0001,
        SUB = 4'b0010,
        AND = 4'b0011,
        OR  = 4'b0100,
        LD  = 4'b0101,
        ST  = 4'b0110,
        BEQ = 4'b0111,
        JMP = 4'b1000,
        HALT = 4'b1001;
integer errors,passed;
always #5 clk = ~clk;
task step_and_check;
    input [14:0] expected_state;
    begin
        @(posedge clk);
        #1; 

        if (dut.state !== expected_state) begin
            $display("FAIL: Expected=%b Actual=%b",
                      expected_state, dut.state);
            errors = errors + 1;
        end
        else begin
            $display("PASS: State=%h", dut.state);
            passed = passed + 1;
        end
    end
endtask

initial begin
    clk = 0;
    rst = 0;
    #1;
    //RST
    @(posedge clk);
    rst =1;
    step_and_check(S_FETCH);
    @(posedge clk);
    #1;
    rst = 0;
    //ADD
    opcode = ADD;
    step_and_check(S_DECODE);
    step_and_check(S_EXEC_R);
    step_and_check(S_WRITEBACK);
    step_and_check(S_FETCH);
end
endmodule
