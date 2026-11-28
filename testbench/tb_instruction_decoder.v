`timescale 1ns/1ps
module tb_instruction_decoder;
reg[31:0] instruction;
wire[6:0] opcode;
wire [4:0] rd;
wire [2:0] funct3;
wire [4:0] rs1;
wire [4:0] rs2;
wire [6:0] funct7;

wire reg_write, mem_read, mem_write;
wire mem_to_reg, alu_src, branch, jump;
wire [1:0] alu_op;

integer passed=0;
integer failed=0;

instruction_decoder uut (
    .instruction(instruction),
    .opcode(opcode),
    .rd(rd),
    .funct3(funct3),
    .rs1(rs1),
    .rs2(rs2),
    .funct7(funct7),
    .reg_write(reg_write),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .mem_to_reg(mem_to_reg),
    .alu_src(alu_src),
    .branch(branch),
    .jump(jump),
    .alu_op(alu_op)
);

task check_result;
input expected_reg_write;
input expected_mem_read;
input expected_mem_write;
input expected_mem_to_reg;
input expected_alu_src;
input expected_branch;
input expected_jump;
input [1:0] expected_alu_op;
input [8*20:1] test_name;

begin
     if (
            reg_write == expected_reg_write &&
            mem_read == expected_mem_read &&
            mem_write == expected_mem_write &&
            mem_to_reg == expected_mem_to_reg &&
            alu_src == expected_alu_src &&
            branch == expected_branch &&
            jump == expected_jump &&
            alu_op == expected_alu_op
        ) begin
            $display("PASS: %0s", test_name);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: %0s", test_name);
            failed = failed + 1;
            $display("Actual: reg_write=%b mem_read=%b mem_write=%b mem_to_reg=%b alu_src=%b branch=%b jump=%b alu_op=%b",
                reg_write, mem_read, mem_write, mem_to_reg,
                alu_src, branch, jump, alu_op);
        end
end
endtask

initial begin

    $display("\nStarting Instruction Decoder Tests\n");

    // Test 1: R-type ADD
    instruction = 32'h002081B3;
    #10;
    check_result(1,0,0,0,0,0,0,2'b10,"R-type ADD");

    // Test 1B: Verify R-type ADD field extraction
    if (
        opcode === 7'b0110011 &&
        rd === 5'd3 &&
        funct3 === 3'b000 &&
        rs1 === 5'd1 &&
        rs2 === 5'd2 &&
        funct7 === 7'b0000000
    ) begin
        $display("PASS: ADD field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: ADD field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end


    // Test 2: I-type ADDI
    instruction = 32'h00A08193;
    #10;
    check_result(1,0,0,0,1,0,0,2'b10,"I-type ADDI");

    // Test 2B: Verify I-type ADDI field extraction
    if (
        opcode === 7'b0010011 &&
        rd === 5'd3 &&
        funct3 === 3'b000 &&
        rs1 === 5'd1 &&
        rs2 === 5'd10 &&
        funct7 === 7'b0000000
    ) begin
        $display("PASS: ADDI field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: ADDI field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end


    // Test 3: Load LW
    instruction = 32'h0000A283;
    #10;
    check_result(1,1,0,1,1,0,0,2'b00,"Load LW");


    // Test 3B: Verify LW field extraction
    if (
        opcode === 7'b0000011 &&
        rd === 5'd5 &&
        funct3 === 3'b010 &&
        rs1 === 5'd1 &&
        rs2 === 5'd0 &&
        funct7 === 7'b0000000
    ) begin
        $display("PASS: LW field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: LW field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end

    // Test 4: Store SW
    instruction = 32'h0050A023;
    #10;
    check_result(0,0,1,0,1,0,0,2'b00,"Store SW");
    
    // Test 4B: Verify S-type SW field extraction
    if (
        opcode === 7'b0100011 &&
        rd === 5'd0 &&
        funct3 === 3'b010 &&
        rs1 === 5'd1 &&
        rs2 === 5'd5 &&
        funct7 === 7'b0000000
    ) begin
        $display("PASS: SW field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: SW field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end


    // Test 5: Branch BEQ
    instruction = 32'h00208063;
    #10;
    check_result(0,0,0,0,0,1,0,2'b01,"Branch BEQ");
    
    // Test 5B: Verify B-type BEQ field extraction
    if (
        opcode === 7'b1100011 &&
        rd === 5'd0 &&
        funct3 === 3'b000 &&
        rs1 === 5'd1 &&
        rs2 === 5'd2 &&
        funct7 === 7'b0000000
    ) begin
        $display("PASS: BEQ field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: BEQ field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end


    // Test 6: JAL
    instruction = 32'h000000EF;
    #10;
    check_result(1,0,0,0,0,0,1,2'b00,"Jump JAL");
    

    // Test 6B: Verify J-type JAL field extraction
    if (
        opcode === 7'b1101111 &&
        rd === 5'd1 &&
        funct3 === 3'b000 &&
        rs1 === 5'd0 &&
        rs2 === 5'd0 &&
        funct7 === 7'd0
    ) begin
        $display("PASS: JAL field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: JAL field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%d",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end


    // Test 7: JALR
    instruction = 32'h000100E7;
    #10;
    check_result(1,0,0,0,1,0,1,2'b00,"Jump JALR");
    
    // Test 7B: Verify JALR field extraction
    if (
        opcode === 7'b1100111 &&
        rd === 5'd1 &&
        funct3 === 3'b000 &&
        rs1 === 5'd2 &&
        rs2 === 5'd0 &&
        funct7 === 7'd0
    ) begin
        $display("PASS: JALR field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: JALR field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%d",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end


    // Test 8: LUI
    instruction = 32'h123450B7;
    #10;
    check_result(1,0,0,0,0,0,0,2'b00,"LUI");
    
    // Test 8B: Verify U-type LUI field extraction
    if (
        opcode === 7'b0110111 &&
        rd === 5'd1 &&
        funct3 === 3'b101 &&
        rs1 === 5'd8 &&
        rs2 === 5'd3 &&
        funct7 === 7'd9
    ) begin
        $display("PASS: LUI field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: LUI field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%d",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end


    // Test 9: AUIPC
    instruction = 32'h12345097;
    #10;
    check_result(1,0,0,0,0,0,0,2'b00,"AUIPC");
    
    
    // Test 9B: Verify U-type AUIPC field extraction
    if (
        opcode === 7'b0010111 &&
        rd === 5'd1 &&
        funct3 === 3'b101 &&
        rs1 === 5'd8 &&
        rs2 === 5'd3 &&
        funct7 === 7'd9
    ) begin
        $display("PASS: AUIPC field extraction");
        passed = passed + 1;
    end
    else begin
        $display("FAIL: AUIPC field extraction");
        $display("opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%d",
            opcode, rd, funct3, rs1, rs2, funct7);
        failed = failed + 1;
    end


    // Test 10: Invalid opcode
    instruction = 32'hFFFFFFFF;
    #10;
    check_result(0,0,0,0,0,0,0,2'b00,"Invalid opcode");

    $display("\n-----------------------------");
    $display("TOTAL PASSED: %0d", passed);
    $display("TOTAL FAILED: %0d", failed);
    $display("-----------------------------\n");

    $finish;

end

endmodule
