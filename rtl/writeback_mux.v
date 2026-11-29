
`timescale 1ns/1ps

module writeback_mux(
    input wire [31:0] alu_result,
    input wire [31:0] memory_data,
    input wire [31:0] pc_plus4,
    input wire [31:0] immediate,

    input wire [2:0] writeback_select,

    output reg [31:0] writeback_data
);

    always @(*) begin
        case (writeback_select)

            3'b000: writeback_data = alu_result;
            3'b001: writeback_data = memory_data;
            3'b010: writeback_data = pc_plus4;
            3'b011: writeback_data = immediate;

            default: writeback_data = 32'b0;

        endcase
    end

endmodule

