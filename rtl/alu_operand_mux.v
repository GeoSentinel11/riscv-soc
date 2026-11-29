
`timescale 1ns/1ps

module alu_operand_mux(
    input wire [31:0] rs1_data,
    input wire [31:0] rs2_data,
    input wire [31:0] pc,
    input wire [31:0] immediate,

    input wire [1:0] alu_a_select,
    input wire alu_b_select,

    output reg [31:0] alu_operand_a,
    output reg [31:0] alu_operand_b
);

    // Select ALU operand A
    always @(*) begin
        case (alu_a_select)
            2'b00: alu_operand_a = rs1_data;
            2'b01: alu_operand_a = pc;
            2'b10: alu_operand_a = 32'b0;
            default: alu_operand_a = rs1_data;
        endcase
    end

    // Select ALU operand B
    always @(*) begin
        case (alu_b_select)
            1'b0: alu_operand_b = rs2_data;
            1'b1: alu_operand_b = immediate;
        endcase
    end

endmodule
