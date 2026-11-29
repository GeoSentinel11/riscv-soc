
`timescale 1ns/1ps

module tb_main_control;

    reg [6:0] opcode;
    reg reg_write_in;
    reg mem_read_in;
    reg mem_write_in;
    reg alu_src;
    reg branch;
    reg jump;
    reg branch_taken;

    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire [1:0] alu_a_select;
    wire alu_b_select;
    wire [2:0] writeback_select;
    wire [2:0] imm_type;
    wire [1:0] pc_select;
    wire [1:0] target_select;
    wire branch_enable;
    wire jump_enable;

    integer passed = 0;
    integer failed = 0;

    main_control uut (
        .opcode(opcode),
        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .branch_taken(branch_taken),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_a_select(alu_a_select),
        .alu_b_select(alu_b_select),
        .writeback_select(writeback_select),
        .imm_type(imm_type),
        .pc_select(pc_select),
        .target_select(target_select),
        .branch_enable(branch_enable),
        .jump_enable(jump_enable)
    );

    task check_result;
        input expected_reg_write;
        input expected_mem_read;
        input expected_mem_write;
        input [1:0] expected_a;
        input expected_b;
        input [2:0] expected_wb;
        input [2:0] expected_imm;
        input [1:0] expected_pc;
        input [1:0] expected_target;
        input expected_branch;
        input expected_jump;
        input [255:0] test_name;

        begin
            #1;

            if (
                reg_write === expected_reg_write &&
                mem_read === expected_mem_read &&
                mem_write === expected_mem_write &&
                alu_a_select === expected_a &&
                alu_b_select === expected_b &&
                writeback_select === expected_wb &&
                imm_type === expected_imm &&
                pc_select === expected_pc &&
                target_select === expected_target &&
                branch_enable === expected_branch &&
                jump_enable === expected_jump
            ) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Actual: RW=%b MR=%b MW=%b A=%b B=%b WB=%b IMM=%b PC=%b TARGET=%b BR=%b J=%b",
                    reg_write, mem_read, mem_write,
                    alu_a_select, alu_b_select,
                    writeback_select, imm_type,
                    pc_select, target_select,
                    branch_enable, jump_enable);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        branch_taken = 0;

        // Test 1: R-type
        opcode = 7'b0110011;
        reg_write_in = 1;
        mem_read_in = 0;
        mem_write_in = 0;
        alu_src = 0;
        branch = 0;
        jump = 0;
        check_result(1,0,0,2'b00,0,3'b000,3'b000,
                     2'b00,2'b00,0,0,"R TYPE");

        // Test 2: I-type arithmetic
        opcode = 7'b0010011;
        reg_write_in = 1;
        alu_src = 1;
        check_result(1,0,0,2'b00,1,3'b000,3'b000,
                     2'b00,2'b00,0,0,"I TYPE");

        // Test 3: Load
        opcode = 7'b0000011;
        reg_write_in = 1;
        mem_read_in = 1;
        mem_write_in = 0;
        alu_src = 1;
        check_result(1,1,0,2'b00,1,3'b001,3'b000,
                     2'b00,2'b00,0,0,"LOAD");

        // Test 4: Store
        opcode = 7'b0100011;
        reg_write_in = 0;
        mem_read_in = 0;
        mem_write_in = 1;
        alu_src = 1;
        check_result(0,0,1,2'b00,1,3'b000,3'b001,
                     2'b00,2'b00,0,0,"STORE");

        // Test 5: Branch not taken
        opcode = 7'b1100011;
        mem_write_in = 0;
        alu_src = 0;
        branch = 1;
        jump = 0;
        branch_taken = 0;
        check_result(0,0,0,2'b00,0,3'b000,3'b010,
                     2'b00,2'b00,1,0,"BRANCH NOT TAKEN");

        // Test 6: Branch taken
        branch_taken = 1;
        check_result(0,0,0,2'b00,0,3'b000,3'b010,
                     2'b01,2'b00,1,0,"BRANCH TAKEN");

        // Test 7: JAL
        opcode = 7'b1101111;
        reg_write_in = 1;
        branch = 0;
        jump = 1;
        check_result(1,0,0,2'b01,1,3'b010,3'b100,
                     2'b10,2'b01,0,1,"JAL");

        // Test 8: JALR
        opcode = 7'b1100111;
        check_result(1,0,0,2'b00,1,3'b010,3'b000,
                     2'b10,2'b10,0,1,"JALR");

        // Test 9: LUI
        opcode = 7'b0110111;
        jump = 0;
        alu_src = 1;
        check_result(1,0,0,2'b10,1,3'b011,3'b011,
                     2'b00,2'b00,0,0,"LUI");

        // Test 10: AUIPC
        opcode = 7'b0010111;
        check_result(1,0,0,2'b01,1,3'b000,3'b011,
                     2'b00,2'b00,0,0,"AUIPC");

        // Test 11: Invalid opcode, all decoder controls disabled
        opcode = 7'b1111111;
        reg_write_in = 0;
        mem_read_in = 0;
        mem_write_in = 0;
        alu_src = 0;
        branch = 0;
        jump = 0;
        check_result(0,0,0,2'b00,0,3'b000,3'b000,
                     2'b00,2'b00,0,0,"INVALID OPCODE");

        $display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

endmodule
