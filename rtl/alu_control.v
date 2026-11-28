`timescale 1ns/1ps
module alu_control(
input wire[1:0] alu_op,
input wire[6:0] opcode,
input wire[2:0] funct3,
input  wire[6:0] funct7,
output reg [3:0] alu_control_out
);



always @(*) begin
case(alu_op)
//load and store add
2'b00:
alu_control_out=4'b0000;

//branch sub
2'b01:
alu_control_out=4'b0001;

//R-type and I-type arithmetic
2'b10: begin
case(funct3)
	3'b000:begin
		if(funct7==7'b0100000&& opcode==7'b0110011)
			alu_control_out=4'b0001; //sub
		else
			alu_control_out=4'b0000;//add
	end

        3'b111: alu_control_out = 4'b0010; // AND
        3'b110: alu_control_out = 4'b0011; // OR
        3'b100: alu_control_out = 4'b0100; // XOR
        3'b001: alu_control_out = 4'b0101; // SLL
        3'b101:begin
		if(funct7==7'b0100000)
			alu_control_out=4'b0111;//sra
		else
			alu_control_out=4'b0110;//srl
	end
        3'b010: alu_control_out = 4'b1000; // SLT
        3'b011: alu_control_out = 4'b1001; // SLTU

        default: alu_control_out = 4'b0000;
      endcase
    end

    default:
           alu_control_out = 4'b0000;

    endcase

end

endmodule
