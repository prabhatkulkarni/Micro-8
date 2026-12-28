`timescale 1ns / 1ps
module alu(
    input [3:0] alu_control,
    input [7:0] reg_a,
    input [7:0] reg_b,
    output reg [7:0] y,
    output reg Z,
    output reg N,
    output reg C,
    output reg V    
    );    
reg [8:0] temp;

always @(*) begin
    y = 8'd0;
    C = 1'b0;
    V = 1'b0;
    temp = 9'd0;

    case(alu_control)
        4'b0000:y = reg_a + reg_b;//ADD
        4'b0001:y = reg_a - reg_b;//SUB
        4'b0010:y = reg_a & reg_b;//AND
        4'b0011:y = reg_a | reg_b;//OR
        4'b0100:y = reg_a ^ reg_b;//XOR
        4'b0101:y = ~reg_a;//NOT
        4'b0110:y = ($signed(reg_a) > $signed(reg_b));//Signed greater-than
        4'b0111:y = (reg_a == reg_b);//Equal
        4'b1000:y = ($signed(reg_a) < $signed(reg_b));//Signed less-than
        4'b1001:y = reg_a<<1;//SLL
        4'b1010:y = $signed(reg_a)>>>1;//SRA
        4'b1011:y = reg_a>>1;//SRL
        4'b1100:y = reg_a < reg_b;//Unsigned less-than
        4'b1101:y = reg_a>reg_b;//Unsigned greater-than
        default:y = 8'd0;
    endcase
    //FLAGS
    Z = (y==8'd0); //Zero flag
    N = y[7];//Negaitve flag

    //Carry_flag Overflow_flag
    if (alu_control == 4'b0000) begin
        temp = {1'b0,reg_a}+{1'b0,reg_b}; 
        C =temp[8];
        y = temp[7:0];
        V = (~(reg_a[7]^reg_b[7]))&((reg_a[7]^y[7]));
    end
    if (alu_control == 4'b0001) begin
        temp = {1'b0,reg_a}-{1'b0,reg_b}; 
        C =~temp[8];
        y = temp[7:0];
        V = ((reg_a[7]^reg_b[7]))&((reg_a[7]^y[7]));
    end
end
endmodule
