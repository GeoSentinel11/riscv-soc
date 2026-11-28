`timescale 1ns/1ps

module tb_program_counter;

reg clk;
reg reset;
reg [31:0] next_pc;

wire [31:0] pc;
wire [31:0] pc_plus4;

integer passed = 0;
integer failed = 0;

program_counter uut (
    .clk(clk),
    .reset(reset),
    .next_pc(next_pc),
    .pc(pc),
    .pc_plus4(pc_plus4)
);

always #5 clk = ~clk;

task check_result;
    input [31:0] expected_pc;
    input [31:0] expected_plus4;
    input [255:0] test_name;

    begin
        #1;

        if (pc === expected_pc && pc_plus4 === expected_plus4) begin
            $display("PASS: %0s", test_name);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: %0s | PC=%h Expected=%h | PC+4=%h Expected=%h",
                test_name, pc, expected_pc, pc_plus4, expected_plus4);
            failed = failed + 1;
        end
    end
endtask

initial begin

    clk = 0;
    reset = 1;
    next_pc = 0;

    // Test 1: Reset PC
    @(posedge clk);
    #1;
    check_result(32'h00000000, 32'h00000004, "PC RESET");

    // Test 2: First sequential instruction
    reset = 0;
    next_pc = pc_plus4;
    @(posedge clk);
    #1;
    check_result(32'h00000004, 32'h00000008, "PC INCREMENT TO 4");

    // Test 3: Second sequential instruction
    next_pc = pc_plus4;
    @(posedge clk);
    #1;
    check_result(32'h00000008, 32'h0000000C, "PC INCREMENT TO 8");

    // Test 4: Branch target
    next_pc = 32'h00000020;
    @(posedge clk);
    #1;
    check_result(32'h00000020, 32'h00000024, "BRANCH TARGET");

    // Test 5: Jump target
    next_pc = 32'h00000100;
    @(posedge clk);
    #1;
    check_result(32'h00000100, 32'h00000104, "JUMP TARGET");

    // Test 6: Reset again
    reset = 1;
    @(posedge clk);
    #1;
    check_result(32'h00000000, 32'h00000004, "RESET AGAIN");

    $display("--------------------------------");
    $display("TOTAL PASSED: %0d", passed);
    $display("TOTAL FAILED: %0d", failed);
    $display("--------------------------------");

    $finish;

end

endmodule
