`timescale 1ns/1ps

module tb_branch_jump_target;

reg [31:0] pc;
reg [31:0] rs1_data;
reg [31:0] immediate;
reg [1:0] target_select;

wire [31:0] target_address;

integer passed = 0;
integer failed = 0;

branch_jump_target uut (
        .pc(pc),
        .rs1_data(rs1_data),
        .immediate(immediate),
        .target_select(target_select),
        .target_address(target_address)
    );

task check_result;
        input [31:0] expected;
        input [255:0] test_name;
        begin
            #1;
            if (target_address === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s | Expected=%h Actual=%h",
                         test_name, expected, target_address);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

// Test 1: Branch forward by 8
        pc = 32'h00001000;
        rs1_data = 32'h00000000;
        immediate = 32'd8;
        target_select = 2'b00;
        check_result(32'h00001008, "BRANCH FORWARD");

// Test 2: Branch backward by 8
        pc = 32'h00001000;
        immediate = -32'd8;
        target_select = 2'b00;
        check_result(32'h00000FF8, "BRANCH BACKWARD");

// Test 3: JAL forward
        pc = 32'h00002000;
        immediate = 32'd100;
        target_select = 2'b01;
        check_result(32'h00002064, "JAL FORWARD");

// Test 4: JALR with even target
        rs1_data = 32'h00003000;
        immediate = 32'd20;
        target_select = 2'b10;
        check_result(32'h00003014, "JALR EVEN TARGET");

// Test 5: JALR with odd target
        rs1_data = 32'h00003001;
        immediate = 32'd4;
        target_select = 2'b10;
        check_result(32'h00003004, "JALR BIT ZERO CLEARED");

// Test 6: Default sequential PC
        pc = 32'h00004000;
        target_select = 2'b11;
        check_result(32'h00004004, "DEFAULT PC PLUS FOUR");

$display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);
        $display("--------------------------------");

$finish;
    end

endmodule

