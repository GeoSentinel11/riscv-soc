
`timescale 1ns/1ps

module tb_alu_control;

reg [1:0] alu_op;
reg [6:0] opcode;
reg [2:0] funct3;
reg [6:0] funct7;

wire [3:0] alu_control_out;
wire alu_control_valid;

integer passed = 0;
integer failed = 0;

alu_control DUT (
    .alu_op(alu_op),
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7),
    .alu_control_out(alu_control_out),
    .alu_control_valid(alu_control_valid)
);

task check;
    input [1:0] op;
    input [6:0] opc;
    input [2:0] f3;
    input [6:0] f7;
    input [3:0] expected_control;
    input expected_valid;
    input [8*40-1:0] test_name;

    begin
        alu_op = op;
        opcode = opc;
        funct3 = f3;
        funct7 = f7;

        #5;

        if (alu_control_out === expected_control &&
            alu_control_valid === expected_valid) begin
            $display("PASS: %0s", test_name);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: %0s", test_name);
            $display("Expected control=%b valid=%b",
                     expected_control, expected_valid);
            $display("Actual   control=%b valid=%b",
                     alu_control_out, alu_control_valid);
            failed = failed + 1;
        end
    end
endtask

initial begin

    // R-type operations
    check(2'b10, 7'b0110011, 3'b000, 7'b0000000, 4'b0000, 1'b1, "R ADD");
    check(2'b10, 7'b0110011, 3'b000, 7'b0100000, 4'b0001, 1'b1, "R SUB");
    check(2'b10, 7'b0110011, 3'b111, 7'b0000000, 4'b0010, 1'b1, "R AND");
    check(2'b10, 7'b0110011, 3'b110, 7'b0000000, 4'b0011, 1'b1, "R OR");
    check(2'b10, 7'b0110011, 3'b100, 7'b0000000, 4'b0100, 1'b1, "R XOR");
    check(2'b10, 7'b0110011, 3'b001, 7'b0000000, 4'b0101, 1'b1, "R SLL");
    check(2'b10, 7'b0110011, 3'b101, 7'b0000000, 4'b0110, 1'b1, "R SRL");
    check(2'b10, 7'b0110011, 3'b101, 7'b0100000, 4'b0111, 1'b1, "R SRA");
    check(2'b10, 7'b0110011, 3'b010, 7'b0000000, 4'b1000, 1'b1, "R SLT");
    check(2'b10, 7'b0110011, 3'b011, 7'b0000000, 4'b1001, 1'b1, "R SLTU");

    // I-type operations
    check(2'b10, 7'b0010011, 3'b000, 7'b1111111, 4'b0000, 1'b1, "I ADDI");
    check(2'b10, 7'b0010011, 3'b111, 7'b0000000, 4'b0010, 1'b1, "I ANDI");
    check(2'b10, 7'b0010011, 3'b110, 7'b0000000, 4'b0011, 1'b1, "I ORI");
    check(2'b10, 7'b0010011, 3'b100, 7'b0000000, 4'b0100, 1'b1, "I XORI");
    check(2'b10, 7'b0010011, 3'b001, 7'b0000000, 4'b0101, 1'b1, "I SLLI");
    check(2'b10, 7'b0010011, 3'b101, 7'b0000000, 4'b0110, 1'b1, "I SRLI");
    check(2'b10, 7'b0010011, 3'b101, 7'b0100000, 4'b0111, 1'b1, "I SRAI");
    check(2'b10, 7'b0010011, 3'b010, 7'b0000000, 4'b1000, 1'b1, "I SLTI");
    check(2'b10, 7'b0010011, 3'b011, 7'b0000000, 4'b1001, 1'b1, "I SLTIU");

    // Load and store address calculation
    check(2'b00, 7'b0000011, 3'b010, 7'b0000000, 4'b0000, 1'b1, "LOAD ADD");
    check(2'b00, 7'b0100011, 3'b010, 7'b0000000, 4'b0000, 1'b1, "STORE ADD");

    // Branch operations
    check(2'b01, 7'b1100011, 3'b000, 7'b0000000, 4'b0001, 1'b1, "BEQ");
    check(2'b01, 7'b1100011, 3'b001, 7'b0000000, 4'b0001, 1'b1, "BNE");
    check(2'b01, 7'b1100011, 3'b100, 7'b0000000, 4'b0001, 1'b1, "BLT");
    check(2'b01, 7'b1100011, 3'b101, 7'b0000000, 4'b0001, 1'b1, "BGE");
    check(2'b01, 7'b1100011, 3'b110, 7'b0000000, 4'b0001, 1'b1, "BLTU");
    check(2'b01, 7'b1100011, 3'b111, 7'b0000000, 4'b0001, 1'b1, "BGEU");

    // Illegal encodings
    check(2'b10, 7'b0110011, 3'b000, 7'b0000001, 4'b0000, 1'b0, "INVALID R ADD");
    check(2'b10, 7'b0010011, 3'b001, 7'b0100000, 4'b0000, 1'b0, "INVALID SLLI");
    check(2'b10, 7'b0010011, 3'b101, 7'b0000001, 4'b0000, 1'b0, "INVALID SRLI");
    check(2'b10, 7'b0110011, 3'b111, 7'b0100000, 4'b0000, 1'b0, "INVALID R AND");
    check(2'b10, 7'b0000011, 3'b000, 7'b0000000, 4'b0000, 1'b0, "INVALID OPCODE");
    check(2'b01, 7'b1100011, 3'b010, 7'b0000000, 4'b0000, 1'b0, "INVALID BRANCH");
    check(2'b11, 7'b0110011, 3'b000, 7'b0000000, 4'b0000, 1'b0, "INVALID ALU OP");

    $display("--------------------------------");
    $display("ALU CONTROL TEST SUMMARY");
    $display("Passed: %0d", passed);
    $display("Failed: %0d", failed);
    $display("--------------------------------");

    if (failed == 0)
        $display("ALL TESTS PASSED");
    else
        $display("TESTS FAILED");

    $finish;
end

endmodule
