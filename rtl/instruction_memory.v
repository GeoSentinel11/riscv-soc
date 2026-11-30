
`timescale 1ns/1ps

module instruction_memory(
    input wire [31:0] address,
    output reg [31:0] instruction
);

    reg [31:0] memory [0:127];
    integer i;

    initial begin
        for (i = 0; i < 64; i = i + 1)
            memory[i] = 32'h00000013; // NOP

        memory[0]  = 32'h00500093; // ADDI x1, x0, 5
        memory[1]  = 32'h00700113; // ADDI x2, x0, 7
        memory[2]  = 32'h002081B3; // ADD  x3, x1, x2
        memory[3]  = 32'h00302023; // SW   x3, 0(x0)
        memory[4]  = 32'h00002203; // LW   x4, 0(x0)
        memory[5]  = 32'h00418463; // BEQ  x3, x4, +8
        memory[6]  = 32'h06300293; // ADDI x5, x0, 99 (skipped)
        memory[7]  = 32'h02A00293; // ADDI x5, x0, 42
        memory[8]  = 32'h0080006F; // JAL  x0, +8
        memory[9]  = 32'h06300313; // ADDI x6, x0, 99 (skipped)
        memory[10] = 32'h00B00313; // ADDI x6, x0, 11
	memory[12] = 32'h020081B3; // Invalid R-type: unsupported funct7
	memory[13] = 32'h00100023; // Invalid store: SB (unsupported)
	// Integrated branch verification: x1=5, x2=7

	memory[14] = 32'h00208463; // BEQ  x1, x2, +8: not taken
	memory[15] = 32'h00100393; // ADDI x7, x0, 1: executes

	memory[16] = 32'h00209463; // BNE  x1, x2, +8: taken
	memory[17] = 32'h06300393; // ADDI x7, x0, 99: skipped
	memory[18] = 32'h0020C463; // BLT  x1,x2,+8
	memory[19] = 32'h05800393; // Skipped
	memory[20] = 32'h0020D463; // BGE  x1, x2, +8: not taken
	memory[21] = 32'h00200413; // ADDI x8, x0, 2: executes
	memory[22] = 32'h0020E463; // BLTU x1,x2,+8
	memory[23] = 32'h06300413; // ADDI x8, x0, 99: skipped
	memory[24] = 32'h0020F463; // BGEU x1,x2,+8
	memory[25] = 32'h00300493; // ADDI x9, x0, 3: executes

	memory[26] = 32'h00000013; // NOP
        // Signed vs unsigned branch verification
        memory[27] = 32'hFFF00513; // ADDI x10, x0, -1
        memory[28] = 32'h00100593; // ADDI x11, x0, 1

        memory[29] = 32'h00B54463; // BLT  x10, x11, +8: taken
        memory[30] = 32'h06300613; // ADDI x12, x0, 99: skipped

        memory[31] = 32'h00B56463; // BLTU x10, x11, +8: not taken
        memory[32] = 32'h00B55463; // BGE  x10, x11, +8: not taken
        memory[33] = 32'h00B57463; // BGEU x10, x11, +8: taken

        memory[34] = 32'h06300693; // ADDI x13, x0, 99: skipped
        memory[35] = 32'h00300693; // ADDI x13, x0, 3
        memory[36] = 32'h00000013; // NOP
        // JALR verification: odd target address
        memory[37] = 32'h0A500713; // ADDI x14, x0, 165 (0xA5)
        memory[38] = 32'h000707E7; // JALR x15, 0(x14)

        memory[39] = 32'h06300813; // ADDI x16, x0, 99: skipped
        memory[40] = 32'h06300893; // ADDI x17, x0, 99: skipped

        memory[41] = 32'h02A00813; // ADDI x16, x0, 42: target 0xA4
        memory[42] = 32'h00000013; // NOP
        // ALU integration verification
        memory[43] = 32'hFF000913; // ADDI x18, x0, -16
        memory[44] = 32'h00200993; // ADDI x19, x0, 2

        memory[45] = 32'h00208A33; // ADD  x20, x1, x2
        memory[46] = 32'h40208AB3; // SUB  x21, x1, x2
        memory[47] = 32'h0020FB33; // AND  x22, x1, x2
        memory[48] = 32'h0020EBB3; // OR   x23, x1, x2
        memory[49] = 32'h0020CC33; // XOR  x24, x1, x2
        memory[50] = 32'h00209CB3; // SLL  x25, x1, x2
        memory[51] = 32'h0020DD33; // SRL  x26, x1, x2
        memory[52] = 32'h41395DB3; // SRA  x27, x18, x19
        memory[53] = 32'h0020AE33; // SLT  x28, x1, x2
        memory[54] = 32'h0020BEB3; // SLTU x29, x1, x2

        memory[55] = 32'h00000013; // NOP
	// Immediate ALU operation verification
	memory[56] = 32'hFFD08F13; // ADDI  x30, x1, -3  -> 2
	memory[57] = 32'h0070AF93; // SLTI  x31, x1, 7   -> 1
	memory[58] = 32'h0070BF13; // SLTIU x30, x1, 7   -> 1
	memory[59] = 32'h0030FF93; // ANDI  x31, x1, 3   -> 1
	memory[60] = 32'h0080EF13; // ORI   x30, x1, 8   -> 13
	memory[61] = 32'h0030CF93; // XORI  x31, x1, 3   -> 6
	memory[62] = 32'h00209F13; // SLLI  x30, x1, 2   -> 20
	memory[63] = 32'h00115F93; // SRLI  x31, x2, 1   -> 3
	memory[64] = 32'h40295F13; // SRAI  x30, x18, 2  -> -4
	memory[65] = 32'h00000013; // NOP
	// LUI and AUIPC integration verification
	memory[66] = 32'h12345637; // LUI   x12, 0x12345
	memory[67] = 32'h00012897; // AUIPC x17, 0x12
	memory[68] = 32'h00000013; // NOP
	// Load/store address verification


	memory[69] = 32'h08000913; // ADDI x18, x0, 128
	memory[70] = 32'h09000993; // ADDI x19, x0, 144

	memory[71] = 32'h00392223; // SW x3, 4(x18)
	memory[72] = 32'h00492603; // LW x12, 4(x18)

	memory[73] = 32'hFE39AE23; // SW x3, -4(x19)
	memory[74] = 32'hFFC9A883; // LW x17, -4(x19)

	memory[75] = 32'h00292023; // SW x2, 0(x18)
	memory[76] = 32'h00092903; // LW x18, 0(x18)
    end

    always @(*) begin
        if (address[1:0] == 2'b00 && address[31:9] == 23'b0)
            instruction = memory[address[8:2]];
        else
            instruction = 32'h00000013;
    end

endmodule
