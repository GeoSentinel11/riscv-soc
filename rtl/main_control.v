`timescale 1ns/1ps

module main_control(
    input wire [6:0] opcode,

    input wire reg_write_in,
    input wire mem_read_in,
    input wire mem_write_in,
    input wire alu_src,
    input wire branch,
    input wire jump,

    input wire branch_taken,

    output reg reg_write,
    output reg mem_read,
    output reg mem_write,

    output reg [1:0] alu_a_select,
    output reg alu_b_select,

    output reg [2:0] writeback_select,
    output reg [2:0] imm_type,

    output reg [1:0] pc_select,
    output reg [1:0] target_select,

    output reg branch_enable,
    output reg jump_enable
);

    // Identify instruction subtypes
    wire is_jal;
    wire is_jalr;
    wire is_lui;
    wire is_auipc;

    assign is_jal  = (opcode == 7'b1101111);
    assign is_jalr = (opcode == 7'b1100111);
    assign is_lui  = (opcode == 7'b0110111);
    assign is_auipc = (opcode == 7'b0010111);

    always @(*) begin

        // Default control signals
        reg_write = reg_write_in;
        mem_read = mem_read_in;
        mem_write = mem_write_in;

        alu_a_select = 2'b00;
        alu_b_select = alu_src | jump;

        writeback_select = 3'b000;
        imm_type = 3'b000;

        pc_select = 2'b00;
        target_select = 2'b00;

        branch_enable = branch;
        jump_enable = jump;

        // Immediate format selection
        if (mem_write)
            imm_type = 3'b001;       // S-type

        else if (branch)
            imm_type = 3'b010;       // B-type

        else if (is_jal)
            imm_type = 3'b100;       // J-type

        else if (is_lui || is_auipc)
            imm_type = 3'b011;       // U-type

        else
            imm_type = 3'b000;       // I-type

        // ALU operand A selection
        if (is_jal || is_auipc)
            alu_a_select = 2'b01;    // PC

        else if (is_lui)
            alu_a_select = 2'b10;    // Zero

        else
            alu_a_select = 2'b00;    // rs1

        // Writeback selection
        if (mem_read)
            writeback_select = 3'b001;  // Memory

        else if (jump)
            writeback_select = 3'b010;  // PC + 4

        else if (is_lui)
            writeback_select = 3'b011;  // Immediate

        else
            writeback_select = 3'b000;  // ALU result

        // Branch and jump target selection
        if (branch && branch_taken)
            pc_select = 2'b01;

        else if (jump)
            pc_select = 2'b10;

        else
            pc_select = 2'b00;

        if (is_jal)
            target_select = 2'b01;

        else if (is_jalr)
            target_select = 2'b10;

        else
            target_select = 2'b00;

    end

endmodule

