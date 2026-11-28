`timescale 1ns/1ps

module tb_next_pc_mux;

reg [31:0] pc_plus4;
reg [31:0] branch_target;
reg [31:0] jump_target;
reg [1:0] pc_select;

wire [31:0] next_pc;

integer passed = 0;
integer failed = 0;

next_pc_mux uut (
    .pc_plus4(pc_plus4),
    .branch_target(branch_target),
    .jump_target(jump_target),
    .pc_select(pc_select),
    .next_pc(next_pc)
);

task check_result;
    input [31:0] expected;
    input [255:0] test_name;

    begin
        #10;

        if (next_pc === expected) begin
            $display("PASS: %0s", test_name);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: %0s | Expected=%h Actual=%h",
                     test_name, expected, next_pc);
            failed = failed + 1;
        end
    end
endtask

initial begin

    pc_plus4 = 32'h00000104;
    branch_target = 32'h00000120;
    jump_target = 32'h00000200;

    // Test 1: Normal execution
    pc_select = 2'b00;
    check_result(32'h00000104, "SEQUENTIAL PC");

    // Test 2: Branch taken
    pc_select = 2'b01;
    check_result(32'h00000120, "BRANCH TARGET");

    // Test 3: Jump
    pc_select = 2'b10;
    check_result(32'h00000200, "JUMP TARGET");

    // Test 4: Invalid selection
    pc_select = 2'b11;
    check_result(32'h00000104, "DEFAULT PC");

    $display("--------------------------------");
    $display("TOTAL PASSED: %0d", passed);
    $display("TOTAL FAILED: %0d", failed);
    $display("--------------------------------");

    $finish;

end

endmodule
