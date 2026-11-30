
`timescale 1ns/1ps

module tb_control_path;

    reg [31:0] instruction;
    reg branch_taken;

    wire [6:0] opcode;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] funct3;
    wire [6:0] funct7;

    wire reg_write_in, mem_read_in, mem_write_in;
    wire alu_src, branch, jump;
    wire [1:0] alu_op;

    wire reg_write, mem_read, mem_write;
    wire [1:0] alu_a_select;
    wire alu_b_select;
    wire [2:0] writeback_select, imm_type;
    wire [1:0] pc_select, target_select;

    integer passed = 0;
    integer failed = 0;

    instruction_decoder decoder (
        .instruction(instruction),
        .opcode(opcode),
        .rd(rd),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .funct7(funct7),
        .reg_write(reg_write_in),
        .mem_read(mem_read_in),
        .mem_write(mem_write_in),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .alu_op(alu_op)
    );

    main_control control (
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
        .target_select(target_select)
    );

    task check_control;
        input [15:0] expected;
        input [8*32-1:0] test_name;
        reg [15:0] actual;
        begin
            #2;

            actual = {
                reg_write, mem_read, mem_write,
                alu_a_select, alu_b_select,
                writeback_select, imm_type,
                pc_select, target_select
            };

            if (actual === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected: %b", expected);
                $display("Actual:   %b", actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        // ADD x3, x1, x2
        instruction = 32'h002081B3;
        branch_taken = 0;
        check_control(
            {1'b1,1'b0,1'b0,2'b00,1'b0,
             3'b000,3'b000,2'b00,2'b00},
            "R TYPE ADD"
        );

        // ADDI x3, x1, 5
        instruction = 32'h00508193;
        check_control(
            {1'b1,1'b0,1'b0,2'b00,1'b1,
             3'b000,3'b000,2'b00,2'b00},
            "I TYPE ADDI"
        );

        // LW x3, 0(x1)
        instruction = 32'h0000A183;
        check_control(
            {1'b1,1'b1,1'b0,2'b00,1'b1,
             3'b001,3'b000,2'b00,2'b00},
            "LOAD"
        );

        // SW x3, 4(x1)
        instruction = 32'h0030A223;
        check_control(
            {1'b0,1'b0,1'b1,2'b00,1'b1,
             3'b000,3'b001,2'b00,2'b00},
            "STORE"
        );

        // BEQ x1, x2, +8 (not taken)
        instruction = 32'h00208463;
        branch_taken = 0;
        check_control(
            {1'b0,1'b0,1'b0,2'b00,1'b0,
             3'b000,3'b010,2'b00,2'b00},
            "BRANCH NOT TAKEN"
        );

        // Same branch, taken
        branch_taken = 1;
        check_control(
            {1'b0,1'b0,1'b0,2'b00,1'b0,
             3'b000,3'b010,2'b01,2'b00},
            "BRANCH TAKEN"
        );

        // JAL x1, +16
        instruction = 32'h010000EF;
        branch_taken = 0;
        check_control(
            {1'b1,1'b0,1'b0,2'b01,1'b1,
             3'b010,3'b100,2'b10,2'b01},
            "JAL"
        );

        // JALR x1, 0(x2)
        instruction = 32'h000100E7;
        check_control(
            {1'b1,1'b0,1'b0,2'b00,1'b1,
             3'b010,3'b000,2'b10,2'b10},
            "JALR"
        );

        // LUI x1, 1
        instruction = 32'h000010B7;
        check_control(
            {1'b1,1'b0,1'b0,2'b10,1'b1,
             3'b011,3'b011,2'b00,2'b00},
            "LUI"
        );

        // AUIPC x1, 1
        instruction = 32'h00001097;
        check_control(
            {1'b1,1'b0,1'b0,2'b01,1'b1,
             3'b000,3'b011,2'b00,2'b00},
            "AUIPC"
        );

        $display("--------------------------------");
        $display("TOTAL PASSED: %0d", passed);
        $display("TOTAL FAILED: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

endmodule
