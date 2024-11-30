`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    08:38:01 10/30/2024 
// Design Name: 
// Module Name:    ALU 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module ALU(
	input wire [31:0] Src_A,
	input wire [31:0] Src_B,
	input wire [3:0] ALU_OP,

	output reg [31:0] ALUOut,
	output reg Overflow
    );
	
	wire [32:0] Src_A_Ov, Src_B_Ov, SUM, SUB;

	assign Src_A_Ov = { Src_A[31], Src_A };
	assign Src_B_Ov = { Src_B[31], Src_B };
	assign SUM = Src_A_Ov + Src_B_Ov;
	assign SUB = Src_A_Ov - Src_B_Ov;

	// calculate Result
	always @(*)
		begin
			if (ALU_OP == 4'b0)
				begin
					ALUOut = Src_A + Src_B;
					if (SUM[32] != SUM[31])
					    begin
							Overflow = 1'b1;
						end
					else 
						begin
							Overflow = 1'b0;
						end
				end
			else if (ALU_OP == 4'b1)
				begin
					ALUOut = Src_A - Src_B;
					if (SUB[32] != SUB[31])
					    begin
							Overflow = 1'b1;
						end
					else 
						begin
							Overflow = 1'b0;
						end
				end
			else if (ALU_OP == 4'b10)
				begin
					Overflow = 1'b0;
					ALUOut = Src_A | Src_B;
				end
			else if (ALU_OP == 4'b11)
				begin
					Overflow = 1'b0;
					ALUOut = Src_B << 5'h10;
				end
			else if (ALU_OP == 4'b100)
				begin
					Overflow = 1'b0;
					ALUOut = Src_A & Src_B;
				end
			else if (ALU_OP == 4'b101)
				begin
					Overflow = 1'b0;
					if ($signed(Src_A) < $signed(Src_B))
					    begin
							ALUOut = 32'b1;
						end
					else 
						begin
							ALUOut = 32'b0;
						end
				end
			else if (ALU_OP == 4'b110)
				begin
					Overflow = 1'b0;
					if (Src_A < Src_B)
					    begin
							ALUOut = 32'b1;
						end
					else 
						begin
							ALUOut = 32'b0;
						end
				end
			else 
				begin
					Overflow = 1'b0;
					ALUOut = Src_A + Src_B;
				end
		end

endmodule

