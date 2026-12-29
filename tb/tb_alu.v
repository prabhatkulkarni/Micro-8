`timescale 1ns / 1ps

module tb_alu;

reg [3:0] alu_control;
reg [7:0] reg_a, reg_b;

wire [7:0] y;
wire Z, N, C, V;

alu dut(
    .alu_control(alu_control),
    .reg_a(reg_a),
    .reg_b(reg_b),
    .y(y),
    .Z(Z),
    .N(N),
    .C(C),
    .V(V)
);
task check_alu;
    input [3:0] op;
    input [7:0] a, b, expected_y;
    input expected_Z, expected_N, expected_C, expected_V;

    begin
        alu_control = op;
        reg_a = a;
        reg_b = b;

        #10;

        if (y == expected_y &&
            Z == expected_Z &&
            N == expected_N &&
            C == expected_C &&
            V == expected_V) begin

            $display("PASS: OP=%b A=%h B=%h Y=%h Z=%b N=%b C=%b V=%b",
                     op, a, b, y, Z, N, C, V);
        end
        else begin
            $error("FAIL: OP=%b A=%h B=%h | Expected Y=%h Z=%b N=%b C=%b V=%b | Actual Y=%h Z=%b N=%b C=%b V=%b",
                   op, a, b,
                   expected_y, expected_Z, expected_N, expected_C, expected_V,
                   y, Z, N, C, V);
        end
    end
endtask

initial begin

    alu_control = 0;
    reg_a = 0;
    reg_b = 0;

    // ADD
    check_alu(4'b0000, 8'h03, 8'h02, 8'h05, 0,0,0,0);
    // SUB
    check_alu(4'b0001, 8'h05, 8'h02, 8'h03, 0,0,1,0);
    // AND
    check_alu(4'b0010, 8'h01, 8'h02, 8'h00, 1,0,0,0);

    // OR
    check_alu(4'b0011, 8'h01, 8'h02, 8'h03, 0,0,0,0);

    // XOR
    check_alu(4'b0100, 8'h01, 8'h02, 8'h03, 0,0,0,0);

    // NOT
    check_alu(4'b0101, 8'h0F, 8'h00, 8'hF0, 0,1,0,0);

    // SIGNED GT
    check_alu(4'b0110, 8'h05, 8'h02, 8'h01, 0,0,0,0);

    // EQUAL
    check_alu(4'b0111, 8'h55, 8'h55, 8'h01, 0,0,0,0);

    // SIGNED LT
    check_alu(4'b1000, 8'hFF, 8'h01, 8'h01, 0,0,0,0);

    // SLL
    check_alu(4'b1001, 8'h81, 8'h00, 8'h02, 0,0,0,0);

    // SRA
    check_alu(4'b1010, 8'h80, 8'h00, 8'hC0, 0,1,0,0);

    // SRL
    check_alu(4'b1011, 8'h80, 8'h00, 8'h40, 0,0,0,0);

    // UNSIGNED LT
    check_alu(4'b1100, 8'hFF, 8'h01, 8'h00, 1,0,0,0);

    // UNSIGNED GT
    check_alu(4'b1101, 8'hFF, 8'h01, 8'h01, 0,0,0,0);
    //chcek  ADD OVERFLOW
    check_alu(4'b0000, 8'h7F, 8'h01, 8'h80, 0,1,0,1);
    //SUB OVERFLOW
    check_alu(4'b0001,8'h80,8'h01,8'h7F,0,0,1,1);
    //SUB BORROW
    check_alu(4'b0001, 8'h00, 8'h01, 8'hFF, 0,1,0,0);
    //Comparesion Signed less than
    check_alu(4'b1000,8'h80,8'h01,8'h01,0,0,0,0);
    $display("ALU VERIFICATION COMPLETED");

    $finish;
end
endmodule
