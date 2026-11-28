`timescale 1ns/1ps

module tb_instruction_memory;

reg [31:0] address;
wire [31:0] instruction;

integer passed = 0;
integer failed = 0;

instruction_memory uut (
    .address(address),
    .instruction(instruction)
);

task check_result;
    input [31:0] expected;
    input [255:0] test_name;

    begin
        #10;

        if (instruction === expected) begin
            $display("PASS: %0s", test_name);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: %0s | Expected=%h Actual=%h",
                     test_name, expected, instruction);
            failed = failed + 1;
        end
    end
endtask

initial begin

    // Test 1: ADD
    address = 32'h00000000;
    check_result(32'h002081B3, "FETCH ADD");

    // Test 2: SUB
    address = 32'h00000004;
    check_result(32'h40118233, "FETCH SUB");

    // Test 3: AND
    address = 32'h00000008;
    check_result(32'h0020F2B3, "FETCH AND");

    // Test 4: ADDI
    address = 32'h0000000C;
    check_result(32'h00A08313, "FETCH ADDI");

    // Test 5: Uninitialized but valid location
    address = 32'h00000010;
    check_result(32'h00000013, "FETCH DEFAULT NOP");

    // Test 6: Unaligned address
    address = 32'h00000002;
    check_result(32'h00000013, "UNALIGNED ADDRESS");

    // Test 7: Address outside memory range
    address = 32'h00000100;
    check_result(32'h00000013, "OUT OF RANGE ADDRESS");

    $display("--------------------------------");
    $display("TOTAL PASSED: %0d", passed);
    $display("TOTAL FAILED: %0d", failed);
    $display("--------------------------------");

    $finish;

end

endmodule
