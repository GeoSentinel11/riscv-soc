`timescale 1ns/1ps

module tb_writeback_mux;

reg [31:0] alu_result;
reg [31:0] memory_data;
reg [31:0] pc_plus4;
reg [31:0] immediate;

reg [2:0] writeback_select;

wire [31:0] writeback_data;

integer passed = 0;
integer failed = 0;

writeback_mux uut (
        .alu_result(alu_result),
        .memory_data(memory_data),
        .pc_plus4(pc_plus4),
        .immediate(immediate),
        .writeback_select(writeback_select),
        .writeback_data(writeback_data)
    );

task check_result;
        input [31:0] expected;
        input [255:0] test_name;
        begin
            #1;

if (writeback_data === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s | Expected=%h Actual=%h",
                         test_name, expected, writeback_data);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

alu_result = 32'h12345678;
        memory_data = 32'hAABBCCDD;
        pc_plus4 = 32'h00001004;
        immediate = 32'h0000000A;

// Test 1: ALU result
        writeback_select = 3'b000;
        check_result(32'h12345678, "ALU RESULT");

// Test 2: Memory data
        writeback_select = 3'b001;
        check_result(32'hAABBCCDD, "MEMORY DATA");

// Test 3: PC + 4
        writeback_select = 3'b010;
        check_result(32'h00001004, "PC PLUS FOUR");

// Test 4: Immediate
        writeback_select = 3'b011;
        check_result(32'h0000000A, "IMMEDIATE");

// Test 5: Invalid selection
        writeback_select = 3'b100;
        check_result(32'b0, "INVALID SELECTION");

// Test 6: Check dynamic input change
        alu_result = 32'hFFFFFFFF;
        writeback_select = 3'b000;
        check_result(32'hFFFFFFFF, "UPDATED ALU RESULT");

$display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);
        $display("--------------------------------");

$finish;
    end

endmodule
