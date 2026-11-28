`timescale 1ns/1ps

module instruction_decoder(
input wire[31:0] instruction,
output reg [6:0] opcode,
output reg[4:0] rd,
output reg[2:0] funct3,
output reg[4:0] rs1,
output reg[4:0] rs2,
output reg[6:0] funct7,

output reg reg_write,
output reg mem_read,
output reg mem_write,
output reg mem_to_reg,
output reg alu_src,
output reg branch,
output reg jump,
output reg [1:0] alu_op
);

always @(*) begin
//Extract instruction fields
opcode= instruction[6:0];
rd=instruction[11:7];
funct3= instruction[14:12];
rs1=instruction[19:15];
rs2=instruction[24:20];
funct7=instruction[31:25];

//Default control signals
reg_write=1'b0;
mem_read=1'b0;
mem_write = 1'b0;
mem_to_reg = 1'b0;
alu_src   = 1'b0;
branch    = 1'b0;
jump      = 1'b0;
alu_op    = 2'b00;

case(opcode)

//R-type
7'b0110011: begin
reg_write=1'b1;
alu_src=1'b0;
alu_op=2'b10;
end

//I-type arithmetic
7'b0010011:begin
reg_write=1'b1;
alu_src=1'b1;
alu_op=2'b10;
end

//load
7'b0000011:begin
reg_write=1'b1;
mem_read=1'b1;
mem_to_reg=1'b1;
alu_src=1'b1;
alu_op=2'b00;
end

//store
7'b0100011:begin
mem_write=1'b1;
alu_src=1'b1;
alu_op=2'b00;
end

//Branch
7'b1100011: begin
branch=1'b1;
alu_op=2'b01;
end

//jal
7'b1101111:begin
reg_write=1'b1;
jump=1'b1;
end

//jalr
7'b1100111:begin
reg_write=1'b1;
jump=1'b1;
alu_src=1'b1;
end

//lui
7'b0110111:begin
reg_write=1'b1;
end

//auipc
7'b0010111:begin
reg_write=1'b1;
end
default:begin
//All control signal remains aat default
end
endcase
end
endmodule








