`timescale 1ns/1ps
module tb_immediate_generator;
reg[31:0] instruction;
reg[2:0] imm_type;
wire[31:0] immediate;

integer passed=0;
integer failed = 0;

immediate_generator uut(
.instruction(instruction[31:7]),
.imm_type(imm_type),
.immediate(immediate)
);

task check_result;
input [31:0] expected;
input [8*25:1] test_name;

begin
if(immediate===expected) begin
$display("Pass: %0s",test_name);
passed=passed+1;
end
else begin
$display("Fail:%0s",test_name);
$display("Expected=%h,Actual=%h",expected,immediate);
failed=failed+1;
end
end
endtask

initial begin
$display("\nStarting Immediate Generator Tests\n");

    // Test 1: I-type positive immediate (+10)
    instruction = 32'h00A08193;
    imm_type = 3'b000;
    #10;
    check_result(32'd10, "I-type positive");

    // Test 2: I-type negative immediate (-5)
    instruction = 32'hFFB08193;
    imm_type = 3'b000;
    #10;
    check_result(32'hFFFFFFFB, "I-type negative");

    // Test 3: S-type positive immediate (+5)
    instruction = 32'h0050A223;
    imm_type = 3'b001;
    #10;
    check_result(32'd4, "S-type positive");

    // Test 4: B-type zero offset
    instruction = 32'h00208063;
    imm_type = 3'b010;
    #10;
    check_result(32'd0, "B-type zero offset");

    // Test 5: U-type immediate
    instruction = 32'h123450B7;
    imm_type = 3'b011;
    #10;
    check_result(32'h12345000, "U-type immediate");

    // Test 6: J-type zero offset
    instruction = 32'h000000EF;
    imm_type = 3'b100;
    #10;
    check_result(32'd0, "J-type zero offset");

    // Test 7: Invalid format
    instruction = 32'hFFFFFFFF;
    imm_type = 3'b111;
    #10;
    check_result(32'd0, "Invalid format");

    
    // Test 8: B-type positive offset (+8)
    instruction = 32'h00208463;
    imm_type = 3'b010;
    #10;
    check_result(32'h00000008, "B-type positive");

    // Test 9: B-type negative offset (-8)
    instruction = 32'hFE208CE3;
    imm_type = 3'b010;
    #10;
    check_result(32'hFFFFFFF8, "B-type negative");

    // Test 10: J-type positive offset (+8)
    instruction = 32'h008000EF;
    imm_type = 3'b100;
    #10;
    check_result(32'h00000008, "J-type positive");

    // Test 11: J-type negative offset (-8)
    instruction = 32'hFF9FF0EF;
    imm_type = 3'b100;
    #10;
    check_result(32'hFFFFFFF8, "J-type negative");


    $display("\n-----------------------------");
    $display("TOTAL PASSED: %0d", passed);
    $display("TOTAL FAILED: %0d", failed);
    $display("-----------------------------\n");

    $finish;

end

endmodule
