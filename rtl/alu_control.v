
`timescale 1ns/1ps

module alu_control(
    input wire [1:0] alu_op,
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire [6:0] funct7,

    output reg [3:0] alu_control_out,
    output reg alu_control_valid
);

localparam ADD  = 4'b0000;
localparam SUB  = 4'b0001;
localparam AND_ = 4'b0010;
localparam OR_  = 4'b0011;
localparam XOR_ = 4'b0100;
localparam SLL  = 4'b0101;
localparam SRL  = 4'b0110;
localparam SRA  = 4'b0111;
localparam SLT  = 4'b1000;
localparam SLTU = 4'b1001;

localparam R_TYPE = 7'b0110011;
localparam I_TYPE = 7'b0010011;
localparam LOAD   = 7'b0000011;
localparam STORE  = 7'b0100011;
localparam BRANCH = 7'b1100011;

always @(*) begin

    // Safe defaults
    alu_control_out   = ADD;
    alu_control_valid = 1'b0;

    case (alu_op)

        // Load and store address calculation
        2'b00: begin

            // LW: only word loads are currently supported
            if (opcode == LOAD && funct3 == 3'b010) begin
                alu_control_out = ADD;
                alu_control_valid = 1'b1;
            end

            // SW: only word stores are currently supported
            else if (opcode == STORE && funct3 == 3'b010) begin
                alu_control_out = ADD;
                alu_control_valid = 1'b1;
            end

            // LUI and AUIPC
            else if (opcode == 7'b0110111 ||
                     opcode == 7'b0010111) begin
                alu_control_out = ADD;
                alu_control_valid = 1'b1;
            end

            // JAL
            else if (opcode == 7'b1101111) begin
                alu_control_out = ADD;
                alu_control_valid = 1'b1;
            end

            // JALR requires funct3 = 000
            else if (opcode == 7'b1100111 &&
                     funct3 == 3'b000) begin
                alu_control_out = ADD;
                alu_control_valid = 1'b1;
            end

        end
        // Branch comparison uses the branch comparator.
        // SUB is selected as the ALU operation.
        2'b01: begin
            if (opcode == BRANCH) begin
                case (funct3)
                    3'b000,
                    3'b001,
                    3'b100,
                    3'b101,
                    3'b110,
                    3'b111: begin
                        alu_control_out = SUB;
                        alu_control_valid = 1'b1;
                    end
                    default: begin
                        alu_control_out = ADD;
                        alu_control_valid = 1'b0;
                    end
                endcase
            end
        end

        // R-type and I-type arithmetic
        2'b10: begin

            if (opcode == R_TYPE) begin

                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = ADD;
                            alu_control_valid = 1'b1;
                        end
                        else if (funct7 == 7'b0100000) begin
                            alu_control_out = SUB;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = SLL;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b010: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = SLT;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b011: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = SLTU;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b100: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = XOR_;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = SRL;
                            alu_control_valid = 1'b1;
                        end
                        else if (funct7 == 7'b0100000) begin
                            alu_control_out = SRA;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b110: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = OR_;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b111: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = AND_;
                            alu_control_valid = 1'b1;
                        end
                    end

                    default: begin
                        alu_control_out = ADD;
                        alu_control_valid = 1'b0;
                    end

                endcase

            end

            else if (opcode == I_TYPE) begin

                case (funct3)

                    3'b000: begin
                        alu_control_out = ADD;
                        alu_control_valid = 1'b1;
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = SLL;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b010: begin
                        alu_control_out = SLT;
                        alu_control_valid = 1'b1;
                    end

                    3'b011: begin
                        alu_control_out = SLTU;
                        alu_control_valid = 1'b1;
                    end

                    3'b100: begin
                        alu_control_out = XOR_;
                        alu_control_valid = 1'b1;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            alu_control_out = SRL;
                            alu_control_valid = 1'b1;
                        end
                        else if (funct7 == 7'b0100000) begin
                            alu_control_out = SRA;
                            alu_control_valid = 1'b1;
                        end
                    end

                    3'b110: begin
                        alu_control_out = OR_;
                        alu_control_valid = 1'b1;
                    end

                    3'b111: begin
                        alu_control_out = AND_;
                        alu_control_valid = 1'b1;
                    end

                    default: begin
                        alu_control_out = ADD;
                        alu_control_valid = 1'b0;
                    end

                endcase

            end

        end

        default: begin
            alu_control_out = ADD;
            alu_control_valid = 1'b0;
        end

    endcase

end

endmodule
