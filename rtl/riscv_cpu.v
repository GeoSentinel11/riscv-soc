
`timescale 1ns/1ps

module riscv_cpu(
    input wire clk,
    input wire reset,

    // Debug / instruction-retirement outputs
    output wire [31:0] debug_pc,
    output wire [31:0] debug_instruction,
    output wire debug_reg_write,
    output wire [4:0] debug_rd,
    output wire [31:0] debug_writeback_data,

    // Debug memory outputs
    output wire debug_mem_write,
    output wire [31:0] debug_mem_address,
    output wire [31:0] debug_mem_write_data
);

    // --------------------------------------------------
    // 1. Program Counter and Instruction Memory
    // --------------------------------------------------

    wire [31:0] pc;
    wire [31:0] pc_plus4;
    wire [31:0] next_pc;
    wire [31:0] instruction;
    wire reg_write_in;
    wire mem_read_in;
    wire mem_write_in;

    wire reg_write_control;
    wire mem_read_control;
    wire mem_write_control;

    wire reg_write;
    wire mem_read;
    wire mem_write;

    wire alu_control_valid;
    wire branch_valid;

    program_counter PC (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc),
        .pc_plus4(pc_plus4)
    );

    instruction_memory IMEM (
        .address(pc),
        .instruction(instruction)
    );

    // --------------------------------------------------
    // 2. Instruction Decoder
    // --------------------------------------------------

    wire [6:0] opcode;
    wire [4:0] rd;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [2:0] funct3;
    wire [6:0] funct7;

    assign reg_write = reg_write_control && alu_control_valid;
    assign mem_read  = mem_read_control && alu_control_valid;
    assign mem_write = mem_write_control && alu_control_valid;

    assign branch_valid = branch && alu_control_valid;
    wire alu_src;
    wire branch;
    wire jump;
    wire [1:0] alu_op;

    instruction_decoder DECODER (
        .instruction(instruction),
        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write_in),
        .mem_read(mem_read_in),
        .mem_write(mem_write_in),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .alu_op(alu_op)
    );

    // --------------------------------------------------
    // 3. Register File
    // --------------------------------------------------

    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] writeback_data;


    register_file RF (
        .clk(clk),
        .write_enable(reg_write),
        .write_address(rd),
        .write_data(writeback_data),
        .read_address1(rs1),
        .read_address2(rs2),
        .read_data1(rs1_data),
        .read_data2(rs2_data)
    );

    // --------------------------------------------------
    // 4. Main Control Unit
    // --------------------------------------------------

    wire [1:0] alu_a_select;
    wire alu_b_select;
    wire [2:0] writeback_select;
    wire [2:0] imm_type;
    wire [1:0] pc_select;
    wire [1:0] target_select;

    wire branch_taken;

    main_control CONTROL (
        .opcode(opcode),
        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .alu_src(alu_src),
        .branch(branch_valid),
        .jump(jump),
        .branch_taken(branch_taken),
        .reg_write(reg_write_control),
        .mem_read(mem_read_control),
        .mem_write(mem_write_control),
        .alu_a_select(alu_a_select),
        .alu_b_select(alu_b_select),
        .writeback_select(writeback_select),
        .imm_type(imm_type),
        .pc_select(pc_select),
        .target_select(target_select)
    );

    // --------------------------------------------------
    // 5. Immediate Generator
    // --------------------------------------------------

    wire [31:0] immediate;

    immediate_generator IMM_GEN (
        .instruction(instruction[31:7]),
        .imm_type(imm_type),
        .immediate(immediate)
    );

    // --------------------------------------------------
    // 6. ALU Operand Multiplexer
    // --------------------------------------------------

    wire [31:0] alu_operand_a;
    wire [31:0] alu_operand_b;

    alu_operand_mux ALU_MUX (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .pc(pc),
        .immediate(immediate),
        .alu_a_select(alu_a_select),
        .alu_b_select(alu_b_select),
        .alu_operand_a(alu_operand_a),
        .alu_operand_b(alu_operand_b)
    );

    // --------------------------------------------------
    // 7. ALU Control and ALU
    // --------------------------------------------------

    wire [3:0] alu_control_out;
    wire [31:0] alu_result;

    alu_control ALU_CONTROL (
        .alu_op(alu_op),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_control_out(alu_control_out),
	.alu_control_valid(alu_control_valid)
    );

    alu ALU (
        .operand_a(alu_operand_a),
        .operand_b(alu_operand_b),
        .alu_control(alu_control_out),
        .alu_result(alu_result)
    );

    // --------------------------------------------------
    // 8. Branch Comparator
    // --------------------------------------------------

    branch_comparator BRANCH_COMP (
        .operand_a(rs1_data),
        .operand_b(rs2_data),
        .branch_funct3(funct3),
        .branch_taken(branch_taken)
    );

    // --------------------------------------------------
    // 9. Branch and Jump Target Generator
    // --------------------------------------------------

    wire [31:0] target_address;

    branch_jump_target TARGET_GEN (
        .pc(pc),
        .rs1_data(rs1_data),
        .immediate(immediate),
        .target_select(target_select),
        .target_address(target_address)
    );

    // --------------------------------------------------
    // 10. Next PC Multiplexer
    // --------------------------------------------------

    next_pc_mux NEXT_PC (
        .pc_plus4(pc_plus4),
        .branch_target(target_address),
        .jump_target(target_address),
        .pc_select(pc_select),
        .next_pc(next_pc)
    );

    // --------------------------------------------------
    // 11. Data Memory
    // --------------------------------------------------

    wire [31:0] memory_data;

    data_memory DMEM (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(alu_result),
        .write_data(rs2_data),
        .read_data(memory_data)
    );

    // --------------------------------------------------
    // 12. Writeback Multiplexer
    // --------------------------------------------------

    writeback_mux WB_MUX (
        .alu_result(alu_result),
        .memory_data(memory_data),
        .pc_plus4(pc_plus4),
        .immediate(immediate),
        .writeback_select(writeback_select),
        .writeback_data(writeback_data)
    );

    // --------------------------------------------------
    // 13. Debug Outputs
    // --------------------------------------------------

    assign debug_pc = pc;
    assign debug_instruction = instruction;
    assign debug_reg_write = reg_write;
    assign debug_rd = rd;
    assign debug_writeback_data = writeback_data;

    assign debug_mem_write = mem_write;
    assign debug_mem_address = alu_result;
    assign debug_mem_write_data = rs2_data;

endmodule
