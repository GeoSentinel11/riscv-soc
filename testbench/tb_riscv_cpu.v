
`timescale 1ns/1ps

module tb_riscv_cpu;

    reg clk;
    reg reset;

    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;
    wire debug_reg_write;
    wire [4:0] debug_rd;
    wire [31:0] debug_writeback_data;

    wire debug_mem_write;
    wire [31:0] debug_mem_address;
    wire [31:0] debug_mem_write_data;

    integer passed = 0;
    integer failed = 0;

    riscv_cpu dut (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction),
        .debug_reg_write(debug_reg_write),
        .debug_rd(debug_rd),
        .debug_writeback_data(debug_writeback_data),
        .debug_mem_write(debug_mem_write),
        .debug_mem_address(debug_mem_address),
        .debug_mem_write_data(debug_mem_write_data)
    );

    always #5 clk = ~clk;

    task check_step;
        input [31:0] expected_pc;
        input [31:0] expected_instruction;
        input expected_reg_write;
        input [4:0] expected_rd;
        input [31:0] expected_writeback;
        input expected_mem_write;
        input [31:0] expected_mem_address;
        input [31:0] expected_mem_data;

        reg test_pass;

        begin
            #1;
            test_pass = 1'b1;

            if (debug_pc !== expected_pc)
                test_pass = 1'b0;

            if (debug_instruction !== expected_instruction)
                test_pass = 1'b0;

            if (debug_reg_write !== expected_reg_write)
                test_pass = 1'b0;

            if (debug_reg_write &&
                (debug_rd !== expected_rd ||
                 debug_writeback_data !== expected_writeback))
                test_pass = 1'b0;

            if (debug_mem_write !== expected_mem_write)
                test_pass = 1'b0;

            if (debug_mem_write &&
                (debug_mem_address !== expected_mem_address ||
                 debug_mem_write_data !== expected_mem_data))
                test_pass = 1'b0;

            if (test_pass) begin
                $display("PASS: PC=%h INSTRUCTION=%h",
                         debug_pc, debug_instruction);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: PC=%h INSTRUCTION=%h",
                         debug_pc, debug_instruction);
                $display("Expected PC=%h INSTRUCTION=%h",
                         expected_pc, expected_instruction);
                $display("RW=%b RD=%d WB=%h MW=%b MEM_ADDR=%h MEM_DATA=%h",
                         debug_reg_write, debug_rd,
                         debug_writeback_data, debug_mem_write,
                         debug_mem_address, debug_mem_write_data);
                failed = failed + 1;
            end

            @(posedge clk);
            #1;
        end
    endtask
task check_state;
    input [31:0] actual;
    input [31:0] expected;
    input [8*40-1:0] test_name;

    begin
        if (actual === expected) begin
            $display("PASS: %0s", test_name);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: %0s", test_name);
            $display("Expected: %h | Actual: %h",
                     expected, actual);
            failed = failed + 1;
        end
    end
endtask
    initial begin
	$dumpfile("waveforms/riscv_cpu.vcd");
	$dumpvars(0, tb_riscv_cpu);
        clk = 0;
        reset = 1;

        repeat (2) @(posedge clk);
        #1;
        reset = 0;
        // ADDI x1, x0, 5
        check_step(32'h00000000, 32'h00500093,
                   1, 1, 5, 0, 0, 0);

        // ADDI x2, x0, 7
        check_step(32'h00000004, 32'h00700113,
                   1, 2, 7, 0, 0, 0);

        // ADD x3, x1, x2
        check_step(32'h00000008, 32'h002081B3,
                   1, 3, 12, 0, 0, 0);

        // SW x3, 0(x0)
        check_step(32'h0000000C, 32'h00302023,
                   0, 0, 0, 1, 0, 12);

        // LW x4, 0(x0)
        check_step(32'h00000010, 32'h00002203,
                   1, 4, 12, 0, 0, 0);

        // BEQ x3, x4, +8
        check_step(32'h00000014, 32'h00418463,
                   0, 0, 0, 0, 0, 0);

        // Branch target: ADDI x5, x0, 42
        // Address 0x18 must be skipped.
        check_step(32'h0000001C, 32'h02A00293,
                   1, 5, 42, 0, 0, 0);

        // JAL x0, +8
        check_step(32'h00000020, 32'h0080006F,
                   1, 0, 36, 0, 0, 0);

        // Jump target: ADDI x6, x0, 11
        // Address 0x24 must be skipped.
        check_step(32'h00000028, 32'h00B00313,
                   1, 6, 11, 0, 0, 0);

        // Next instruction is NOP
        check_step(32'h0000002C, 32'h00000013,
                   1, 0, 0, 0, 0, 0);
	// Invalid R-type: unsupported funct7
	check_step(32'h00000030, 32'h020081B3,
           0, 0, 0, 0, 0, 0);

	// Invalid SB: byte store is not supported
	check_step(32'h00000034, 32'h00100023,
	   0, 0, 0, 0, 0, 0);

	// ----------------------------------------
// Integrated branch verification
// ----------------------------------------

// BEQ: 5 == 7 is false
check_step(32'h00000038, 32'h00208463,
           0, 0, 0, 0, 0, 0);

// Sequential instruction executes
check_step(32'h0000003C, 32'h00100393,
           1, 7, 1, 0, 0, 0);

// BNE: 5 != 7 is true
check_step(32'h00000040, 32'h00209463,
           0, 0, 0, 0, 0, 0);

// BLT: 5 < 7 is true
check_step(32'h00000048, 32'h0020C463,
           0, 0, 0, 0, 0, 0);

// BGE: 5 >= 7 is false
check_step(32'h00000050, 32'h0020D463,
           0, 0, 0, 0, 0, 0);

// Sequential instruction executes
check_step(32'h00000054, 32'h00200413,
           1, 8, 2, 0, 0, 0);

// BLTU: 5 < 7 is true
check_step(32'h00000058, 32'h0020E463,
           0, 0, 0, 0, 0, 0);

// BGEU: 5 >= 7 is false
check_step(32'h00000060, 32'h0020F463,
           0, 0, 0, 0, 0, 0);

// Sequential instruction executes
check_step(32'h00000064, 32'h00300493,
           1, 9, 3, 0, 0, 0);

// Final NOP
check_step(32'h00000068, 32'h00000013,
           1, 0, 0, 0, 0, 0);	
        // Signed vs unsigned branch verification

        // x10 = -1, x11 = 1
        check_step(32'h0000006C, 32'hFFF00513,
                   1, 10, 32'hFFFFFFFF, 0, 0, 0);

        check_step(32'h00000070, 32'h00100593,
                   1, 11, 32'd1, 0, 0, 0);

        // BLT: -1 < 1 signed -> TAKEN
        check_step(32'h00000074, 32'h00B54463,
                   0, 0, 0, 0, 0, 0);

        // BLTU: 0xFFFFFFFF < 1 unsigned -> NOT TAKEN
        check_step(32'h0000007C, 32'h00B56463,
                   0, 0, 0, 0, 0, 0);

        // BGE: -1 >= 1 signed -> NOT TAKEN
        check_step(32'h00000080, 32'h00B55463,
                   0, 0, 0, 0, 0, 0);

        // BGEU: 0xFFFFFFFF >= 1 unsigned -> TAKEN
        check_step(32'h00000084, 32'h00B57463,
                   0, 0, 0, 0, 0, 0);

        // x13 = 3
        check_step(32'h0000008C, 32'h00300693,
                   1, 13, 32'd3, 0, 0, 0);

        // Final NOP
        check_step(32'h00000090, 32'h00000013,
                   1, 0, 0, 0, 0, 0);

        // JALR: construct odd target address 0xA5
        check_step(32'h00000094, 32'h0A500713,
                   1, 14, 32'h000000A5, 0, 0, 0);

        // JALR x15, 0(x14)
        // Target = 0xA5 & ~1 = 0xA4
        // Return address = PC + 4 = 0x9C
        check_step(32'h00000098, 32'h000707E7,
                   1, 15, 32'h0000009C, 0, 0, 0);

        // Instruction at 0x9C and 0xA0 must be skipped

        // Execution resumes at 0xA4
        check_step(32'h000000A4, 32'h02A00813,
                   1, 16, 32'd42, 0, 0, 0);

        check_step(32'h000000A8, 32'h00000013,
                   1, 0, 0, 0, 0, 0);	

        // ALU integration verification

        // Prepare operands
        check_step(32'h000000AC, 32'hFF000913,
                   1, 18, 32'hFFFFFFF0, 0, 0, 0);

        check_step(32'h000000B0, 32'h00200993,
                   1, 19, 32'd2, 0, 0, 0);

        // ADD: 5 + 7 = 12
        check_step(32'h000000B4, 32'h00208A33,
                   1, 20, 32'd12, 0, 0, 0);

        // SUB: 5 - 7 = -2
        check_step(32'h000000B8, 32'h40208AB3,
                   1, 21, 32'hFFFFFFFE, 0, 0, 0);

        // AND: 5 & 7 = 5
        check_step(32'h000000BC, 32'h0020FB33,
                   1, 22, 32'd5, 0, 0, 0);

        // OR: 5 | 7 = 7
        check_step(32'h000000C0, 32'h0020EBB3,
                   1, 23, 32'd7, 0, 0, 0);

        // XOR: 5 ^ 7 = 2
        check_step(32'h000000C4, 32'h0020CC33,
                   1, 24, 32'd2, 0, 0, 0);

        // SLL: 5 << 7 = 640
        check_step(32'h000000C8, 32'h00209CB3,
                   1, 25, 32'd640, 0, 0, 0);

        // SRL: 5 >> 7 = 0
        check_step(32'h000000CC, 32'h0020DD33,
                   1, 26, 32'd0, 0, 0, 0);

        // SRA: -16 >>> 2 = -4
        check_step(32'h000000D0, 32'h41395DB3,
                   1, 27, 32'hFFFFFFFC, 0, 0, 0);

        // SLT: 5 < 7 signed = 1
        check_step(32'h000000D4, 32'h0020AE33,
                   1, 28, 32'd1, 0, 0, 0);

        // SLTU: 5 < 7 unsigned = 1
        check_step(32'h000000D8, 32'h0020BEB3,
                   1, 29, 32'd1, 0, 0, 0);

        // Final NOP
        check_step(32'h000000DC, 32'h00000013,
                   1, 0, 0, 0, 0, 0);
// Immediate ALU operation verification
check_step(32'h000000E0, 32'hFFD08F13, 1'b1, 5'd30,
           32'd2, 1'b0, 32'd0, 32'd0);  // ADDI

check_step(32'h000000E4, 32'h0070AF93, 1'b1, 5'd31,
           32'd1, 1'b0, 32'd0, 32'd0);  // SLTI

check_step(32'h000000E8, 32'h0070BF13, 1'b1, 5'd30,
           32'd1, 1'b0, 32'd0, 32'd0);  // SLTIU

check_step(32'h000000EC, 32'h0030FF93, 1'b1, 5'd31,
           32'd1, 1'b0, 32'd0, 32'd0);  // ANDI

check_step(32'h000000F0, 32'h0080EF13, 1'b1, 5'd30,
           32'd13, 1'b0, 32'd0, 32'd0); // ORI

check_step(32'h000000F4, 32'h0030CF93, 1'b1, 5'd31,
           32'd6, 1'b0, 32'd0, 32'd0);  // XORI

check_step(32'h000000F8, 32'h00209F13, 1'b1, 5'd30,
           32'd20, 1'b0, 32'd0, 32'd0); // SLLI

check_step(32'h000000FC, 32'h00115F93, 1'b1, 5'd31,
           32'd3, 1'b0, 32'd0, 32'd0);  // SRLI

check_step(32'h00000100, 32'h40295F13, 1'b1, 5'd30,
           32'hFFFFFFFC, 1'b0, 32'd0, 32'd0); // SRAI
// Verify x0 read ports while the NOP instruction is active
check_state(dut.rs1_data, 32'd0, "X0 READ PORT 1");
check_state(dut.rs2_data, 32'd0, "X0 READ PORT 2");
check_step(32'h00000104, 32'h00000013, 1'b1, 5'd0,
           32'd0, 1'b0, 32'd0, 32'd0); // NOP
// LUI and AUIPC integration verification

check_step(32'h00000108, 32'h12345637, 1'b1, 5'd12,
           32'h12345000, 1'b0, 32'd0, 32'd0); // LUI

check_step(32'h0000010C, 32'h00012897, 1'b1, 5'd17,
           32'h0001210C, 1'b0, 32'd0, 32'd0); // AUIPC

check_step(32'h00000110, 32'h00000013, 1'b1, 5'd0,
           32'd0, 1'b0, 32'd0, 32'd0); // NOP

// Load/store address verification

check_step(32'h00000114, 32'h08000913, 1'b1, 5'd18,
           32'd128, 1'b0, 32'd0, 32'd0);

check_step(32'h00000118, 32'h09000993, 1'b1, 5'd19,
           32'd144, 1'b0, 32'd0, 32'd0);

check_step(32'h0000011C, 32'h00392223, 1'b0, 5'd0,
           32'd0, 1'b1, 32'd132, 32'd12);

check_step(32'h00000120, 32'h00492603, 1'b1, 5'd12,
           32'd12, 1'b0, 32'd0, 32'd0);

check_step(32'h00000124, 32'hFE39AE23, 1'b0, 5'd0,
           32'd0, 1'b1, 32'd140, 32'd12);

check_step(32'h00000128, 32'hFFC9A883, 1'b1, 5'd17,
           32'd12, 1'b0, 32'd0, 32'd0);

check_step(32'h0000012C, 32'h00292023, 1'b0, 5'd0,
           32'd0, 1'b1, 32'd128, 32'd7);

check_step(32'h00000130, 32'h00092903, 1'b1, 5'd18,
           32'd7, 1'b0, 32'd0, 32'd0);check_state(dut.RF.registers[12], 32'd12,
            "POSITIVE OFFSET LOAD");

check_state(dut.RF.registers[17], 32'd12,
            "NEGATIVE OFFSET LOAD");

check_state(dut.RF.registers[18], 32'd7,
            "ZERO OFFSET LOAD");

check_state(dut.RF.registers[19], 32'd144,
            "SECOND BASE REGISTER");

	// ----------------------------------------
	// Architectural state verification
	// ----------------------------------------

	check_state(dut.RF.registers[1], 32'd5,  "REGISTER X1");
	check_state(dut.RF.registers[2], 32'd7,  "REGISTER X2");
	check_state(dut.RF.registers[3], 32'd12, "REGISTER X3");
	check_state(dut.RF.registers[4], 32'd12, "REGISTER X4");
	check_state(dut.RF.registers[5], 32'd42, "REGISTER X5");
	check_state(dut.RF.registers[6], 32'd11, "REGISTER X6");
	check_state(dut.RF.registers[7], 32'd1, "REGISTER X7");
	check_state(dut.RF.registers[8], 32'd2, "REGISTER X8");
	check_state(dut.RF.registers[9], 32'd3, "REGISTER X9");
	check_state(dut.DMEM.memory[0], 32'd12, "DATA MEMORY WORD 0");
        check_state(dut.RF.registers[10],
                    32'hFFFFFFFF, "REGISTER X10");

        check_state(dut.RF.registers[11],
                    32'd1, "REGISTER X11");


        check_state(dut.RF.registers[13],
                    32'd3, "REGISTER X13");

        check_state(dut.RF.registers[14],
                    32'h000000A5, "REGISTER X14");

        check_state(dut.RF.registers[15],
                    32'h0000009C, "JALR RETURN ADDRESS");

        check_state(dut.RF.registers[16],
                    32'd42, "REGISTER X16");


        check_state(dut.RF.registers[20],
                    32'd12, "ADD RESULT");

        check_state(dut.RF.registers[21],
                    32'hFFFFFFFE, "SUB RESULT");

        check_state(dut.RF.registers[22],
                    32'd5, "AND RESULT");

        check_state(dut.RF.registers[23],
                    32'd7, "OR RESULT");

        check_state(dut.RF.registers[24],
                    32'd2, "XOR RESULT");

        check_state(dut.RF.registers[25],
                    32'd640, "SLL RESULT");

        check_state(dut.RF.registers[26],
                    32'd0, "SRL RESULT");

        check_state(dut.RF.registers[27],
                    32'hFFFFFFFC, "SRA RESULT");

        check_state(dut.RF.registers[28],
                    32'd1, "SLT RESULT");

        check_state(dut.RF.registers[29],
                    32'd1, "SLTU RESULT");
check_state(dut.RF.registers[30], 32'hFFFFFFFC,
            "FINAL X30 AFTER SRAI");

check_state(dut.RF.registers[31], 32'd3,
            "FINAL X31 AFTER SRLI");


// Load/store register verification

check_state(dut.RF.registers[12], 32'd12,
            "POSITIVE OFFSET LOAD");

check_state(dut.RF.registers[17], 32'd12,
            "NEGATIVE OFFSET LOAD");

check_state(dut.RF.registers[18], 32'd7,
            "ZERO OFFSET LOAD");

check_state(dut.RF.registers[19], 32'd144,
            "SECOND BASE REGISTER");
// Data memory verification

check_state(dut.DMEM.memory[32], 32'd7,
            "MEMORY ADDRESS 128");

check_state(dut.DMEM.memory[33], 32'd12,
            "MEMORY ADDRESS 132");

check_state(dut.DMEM.memory[35], 32'd12,
            "MEMORY ADDRESS 140");

	// Final NOP reads x0 through the register-file read port.
       $display("--------------------------------");
        $display("CPU TESTS PASSED: %0d", passed);
        $display("CPU TESTS FAILED: %0d", failed);
        $display("--------------------------------");

        if (failed == 0 && passed == 109)
            $display("CPU PROGRAM TEST PASSED");
        else
            $display("CPU PROGRAM TEST FAILED");

        $finish;
    end

endmodule
