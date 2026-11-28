`timescale 1ns/1ps

module instruction_memory(
    input wire [31:0] address,
    output reg [31:0] instruction
);

reg [31:0] memory [0:63];

integer i;

initial begin

    // Initialize unused locations with NOP
    for (i = 0; i < 64; i = i + 1)
        memory[i] = 32'h00000013;

    // Sample RISC-V instructions
    memory[0] = 32'h002081B3; // ADD x3, x1, x2
    memory[1] = 32'h40118233; // SUB x4, x3, x1
    memory[2] = 32'h0020F2B3; // AND x5, x1, x2
    memory[3] = 32'h00A08313; // ADDI x6, x1, 10

end

// Combinational instruction read
always @(*) begin

    if (address[1:0] == 2'b00 && address[31:8] == 24'b0)
        instruction = memory[address[7:2]];

    else
        instruction = 32'h00000013; // NOP for invalid address

end

endmodule
