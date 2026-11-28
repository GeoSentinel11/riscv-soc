`timescale 1ns/1ps

module tb_alu_control;

reg [1:0] alu_op;
reg [6:0] opcode;
reg [2:0] funct3;
reg [6:0] funct7;

wire [3:0] alu_control_out;

integer passed = 0;
integer failed = 0;

alu_control uut (
    .alu_op(alu_op),
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7),
    .alu_control_out(alu_control_out)
);

task check_result;
    input [3:0] expected;
    input [255:0] test_name;

    begin
        #10;

        if (alu_control_out === expected) begin
            $display("PASS: %0s", test_name);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: %0s | Expected=%b Actual=%b",
                     test_name, expected, alu_control_out);
            failed = failed + 1;
        end
    end
endtask

initial begin

    // Test 1: Load address calculation
    alu_op = 2'b00;
    opcode = 7'b0000011;
    funct3 = 3'b010;
    funct7 = 7'b0000000;
    check_result(4'b0000, "LOAD ADD");

    // Test 2: Store address calculation
    alu_op = 2'b00;
    opcode = 7'b0100011;
    funct3 = 3'b010;
    funct7 = 7'b0000000;
    check_result(4'b0000, "STORE ADD");

    // Test 3: Branch comparison
    alu_op = 2'b01;
    opcode = 7'b1100011;
    funct3 = 3'b000;
    funct7 = 7'b0000000;
    check_result(4'b0001, "BRANCH SUB");

    // Test 4: R-type ADD
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b000;
    funct7 = 7'b0000000;
    check_result(4'b0000, "R-TYPE ADD");

    // Test 5: R-type SUB
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b000;
    funct7 = 7'b0100000;
    check_result(4'b0001, "R-TYPE SUB");

    // Test 6: I-type ADDI
    // funct7 resembles SUB, but opcode identifies ADDI
    alu_op = 2'b10;
    opcode = 7'b0010011;
    funct3 = 3'b000;
    funct7 = 7'b0100000;
    check_result(4'b0000, "ADDI WITH SUB-LIKE IMMEDIATE");

    // Test 7: AND
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b111;
    funct7 = 7'b0000000;
    check_result(4'b0010, "AND");

    // Test 8: OR
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b110;
    funct7 = 7'b0000000;
    check_result(4'b0011, "OR");

    // Test 9: XOR
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b100;
    funct7 = 7'b0000000;
    check_result(4'b0100, "XOR");

    // Test 10: Shift left
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b001;
    funct7 = 7'b0000000;
    check_result(4'b0101, "SLL");

    // Test 11: Shift right logical
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b101;
    funct7 = 7'b0000000;
    check_result(4'b0110, "SRL");

    // Test 12: Shift right arithmetic
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b101;
    funct7 = 7'b0100000;
    check_result(4'b0111, "SRA");

    // Test 13: Signed comparison
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b010;
    funct7 = 7'b0000000;
    check_result(4'b1000, "SLT");

    // Test 14: Unsigned comparison
    alu_op = 2'b10;
    opcode = 7'b0110011;
    funct3 = 3'b011;
    funct7 = 7'b0000000;
    check_result(4'b1001, "SLTU");

    // Test 15: Invalid ALU operation
    alu_op = 2'b11;
    opcode = 7'b0110011;
    funct3 = 3'b000;
    funct7 = 7'b0000000;
    check_result(4'b0000, "INVALID ALU OP");

    $display("--------------------------------");
    $display("TOTAL PASSED: %0d", passed);
    $display("TOTAL FAILED: %0d", failed);
    $display("--------------------------------");

    $finish;

end

endmodule
