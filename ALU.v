`timescale 1ns / 1ps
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
	input [31:0] Src_A,
	input [31:0] Src_B,
	input [2:0] OP,
	output Zero,
	output reg [31:0] Result
    );
	
	// Zero�����߼�
	assign Zero = (Src_A == Src_B) ? 1 : 0;
	
	// Result�����߼�������߼���
	always @(*)
		begin
			if (OP == 3'b0)
				begin
					Result = Src_A + Src_B;
				end
			else if (OP == 3'b1)
				begin
					Result = Src_A - Src_B;
				end
			else if (OP == 3'b10)
				begin
					Result = Src_A | Src_B;
				end
			else if (OP == 3'b11)
				begin
					Result = Src_B << 5'h10;
				end
			else 
				begin
					Result = Src_A + Src_B;
				end
		end

endmodule

