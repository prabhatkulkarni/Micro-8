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
    Z = 1'b0;
    N = 1'b0;
    temp = 9'd0;

    case(alu_control)

        4'b0000: begin // ADD
            temp = {1'b0, reg_a} + {1'b0, reg_b};
            y = temp[7:0];
            C = temp[8];
            V = (~(reg_a[7] ^ reg_b[7])) &
                (reg_a[7] ^ y[7]);
        end

        4'b0001: begin // SUB
            temp = {1'b0, reg_a} - {1'b0, reg_b};
            y = temp[7:0];
            C = ~temp[8]; // 1 = no borrow
            V = (reg_a[7] ^ reg_b[7]) &
                (reg_a[7] ^ y[7]);
        end

        4'b0010: y = reg_a & reg_b;
        4'b0011: y = reg_a | reg_b;
        4'b0100: y = reg_a ^ reg_b;
        4'b0101: y = ~reg_a;
        4'b0110: y = ($signed(reg_a) > $signed(reg_b));
        4'b0111: y = (reg_a == reg_b);
        4'b1000: y = ($signed(reg_a) < $signed(reg_b));
        4'b1001: y = reg_a << 1;
        4'b1010: y = $signed(reg_a) >>> 1;
        4'b1011: y = reg_a >> 1;
        4'b1100: y = reg_a < reg_b;
        4'b1101: y = reg_a > reg_b;

        default: y = 8'd0;

    endcase

    // Result flags: apply to every operation
    Z = (y == 8'd0);
    N = y[7];

end
endmodule
