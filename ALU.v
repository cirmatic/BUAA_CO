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
	input wire [2:0] OP,
	input wire [2:0] Branch_Op,
	output reg Zero,
	output reg [31:0] Result
    );
	
	// calculate Zero
	always @(*) 
	    begin
			if (Branch_Op == 3'b1)
			    begin
					Zero = (Src_A == Src_B);
				end
			else if (Branch_Op == 3'b10)
				begin
					Zero = (Src_A != Src_B);
				end
			else if (Branch_Op == 3'b11)
				begin
					Zero = (Src_A > 0);
				end
			else
				begin
					Zero = 1'b0;
				end
		end
	
	// calculate Result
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

