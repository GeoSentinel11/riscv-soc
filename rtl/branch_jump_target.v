`timescale 1ns/1ps

module branch_jump_target(
    input wire [31:0] pc,
    input wire [31:0] rs1_data,
    input wire [31:0] immediate,

    input wire [1:0] target_select,

    output reg [31:0] target_address
);

    wire [31:0] branch_target;
    wire [31:0] jal_target;
    wire [31:0] jalr_target;

    // Conditional branch target
    assign branch_target = pc + immediate;

    // JAL target
    assign jal_target = pc + immediate;

    // JALR target: clear bit 0
    assign jalr_target = (rs1_data + immediate) & 32'hFFFFFFFE;

    always @(*) begin
        case (target_select)
            2'b00: target_address = branch_target;
            2'b01: target_address = jal_target;
            2'b10: target_address = jalr_target;
            default: target_address = pc + 32'd4;
        endcase
    end

endmodule
