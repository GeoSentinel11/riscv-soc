`timescale 1ns/1ps

module data_memory(
    input wire clk,
    input wire mem_read,
    input wire mem_write,
    input wire [31:0] address,
    input wire [31:0] write_data,
    output reg [31:0] read_data
);

    // 64 words, each 32 bits wide
    reg [31:0] memory [0:63];

    integer i;

    // Initialize all memory locations to zero
    initial begin
        for (i = 0; i < 64; i = i + 1)
            memory[i] = 32'b0;
    end

    // Synchronous write
    always @(posedge clk) begin
        if (mem_write &&
            address[1:0] == 2'b00 &&
            address[31:8] == 24'b0) begin

            memory[address[7:2]] <= write_data;

        end
    end

    // Asynchronous read
    always @(*) begin
        if (mem_read &&
            address[1:0] == 2'b00 &&
            address[31:8] == 24'b0) begin

            read_data = memory[address[7:2]];

        end
        else begin
            read_data = 32'b0;
        end
    end

endmodule
