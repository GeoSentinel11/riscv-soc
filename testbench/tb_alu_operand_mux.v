`timescale 1ns/1ps

module tb_alu_operand_mux;

reg [31:0] rs1_data;
reg [31:0] rs2_data;
reg [31:0] pc;
reg [31:0] immediate;

reg [1:0] alu_a_select;
reg alu_b_select;

wire [31:0] alu_operand_a;
wire [31:0] alu_operand_b;

integer passed = 0;
integer failed = 0;

alu_operand_mux uut (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .pc(pc),
        .immediate(immediate),
        .alu_a_select(alu_a_select),
        .alu_b_select(alu_b_select),
        .alu_operand_a(alu_operand_a),
        .alu_operand_b(alu_operand_b)
    );

task check_result;
        input [31:0] expected_a;
        input [31:0] expected_b;
        input [255:0] test_name;
        begin
            #1;

if (alu_operand_a === expected_a &&
                alu_operand_b === expected_b) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected A=%h B=%h",
                         expected_a, expected_b);
                $display("Actual   A=%h B=%h",
                         alu_operand_a, alu_operand_b);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

rs1_data = 32'd15;
        rs2_data = 32'd25;
        pc = 32'h00001000;
        immediate = 32'd10;

// Test 1: Register + Register
        alu_a_select = 2'b00;
        alu_b_select = 1'b0;
        check_result(32'd15, 32'd25, "REGISTER + REGISTER");

// Test 2: Register + Immediate
        alu_a_select = 2'b00;
        alu_b_select = 1'b1;
        check_result(32'd15, 32'd10, "REGISTER + IMMEDIATE");

// Test 3: PC + Immediate
        alu_a_select = 2'b01;
        alu_b_select = 1'b1;
        check_result(32'h00001000, 32'd10, "PC + IMMEDIATE");

// Test 4: Zero + Immediate
        alu_a_select = 2'b10;
        alu_b_select = 1'b1;
        check_result(32'd0, 32'd10, "ZERO + IMMEDIATE");

// Test 5: Invalid A selection
        alu_a_select = 2'b11;
        alu_b_select = 1'b0;
        check_result(32'd15, 32'd25, "DEFAULT A SELECTION");

// Test 6: Change input values
        rs1_data = 32'hFFFFFFFF;
        rs2_data = 32'h00000001;
        immediate = 32'h00000008;
        alu_a_select = 2'b00;
        alu_b_select = 1'b1;
        check_result(32'hFFFFFFFF, 32'h00000008,
                     "UPDATED INPUT VALUES");

$display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);
        $display("--------------------------------");

$finish;
    end

endmodule
