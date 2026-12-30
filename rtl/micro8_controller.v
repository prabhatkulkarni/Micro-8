`timescale 1ns / 1ps
module micro8_controller(
    input clk,
    input rst,
    input [3:0] opcode,
    input alu_zero,
    output pc_write,
    output [1:0] pc_src,
    output ir_write,
    output rf_a_sel,
    output [1:0] rf_b_sel,
    output reg_write,
    output wb_select,
    output [3:0] alu_control,
    output aluout_write,
    output agu_src,
    output mar_write,
    output mdr_write,
    output mdr_src,
    output mem_read,
    output mem_write,
    output branch_taken_write,
    output halted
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
reg [14:0]state,next_state;
always @(*)begin
case(state)
    S_FETCH:next_state = S_DECODE;
    S_DECODE:
        begin
            case(opcode)
            NOP:next_state = S_FETCH;
            ADD,SUB,AND,OR:next_state =S_EXEC_R;
            LD,ST:next_state=S_MEM_ADDR; 
            BEQ:next_state=S_BEQ_COMPARE;
            JMP:next_state=S_JUMP;
            HALT:next_state=S_HALTED;
            default:next_state = S_INVALID;
            endcase
        end
    S_EXEC_R:next_state = S_WRITEBACK;
    S_MEM_ADDR:
        begin
            if(opcode == LD)
                next_state = S_MEM_READ;
            else if(opcode == ST)
                next_state = S_STORE_CAPTURE;
            else
                next_state =S_INVALID;
        end
    S_MEM_READ:next_state =S_MEM_CAPTURE;
    S_MEM_CAPTURE:next_state=S_LOAD_WB;
    S_LOAD_WB:next_state=S_FETCH;
    S_STORE_CAPTURE:next_state=S_MEM_WRITE;
    S_MEM_WRITE:next_state=S_FETCH;
    S_BEQ_COMPARE:next_state=S_BEQ_TARGET;
    S_BEQ_TARGET:next_state=S_FETCH;
    S_JUMP:next_state=S_FETCH;
    S_INVALID:next_state=S_FETCH;
    S_WRITEBACK:next_state = S_FETCH;
    S_HALTED:next_state =S_HALTED;
default :next_state = S_FETCH;
endcase
end


always @(posedge clk) begin
    if (rst)
        state <= S_FETCH;
    else
        state <= next_state;
end

endmodule
