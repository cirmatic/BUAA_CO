`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    09:16:36 10/30/2024 
// Design Name: 
// Module Name:    Branch 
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
module Branch(
	input wire Branch,
	input wire Zero,
	input wire [2:0] Branch_Op,
	output reg Result
    );

	always @(*)
		begin
			if (Branch_Op == 3'b0)
				begin
					Result = 1'b0;
				end
			else if (Branch_Op == 3'b1)
				begin
					Result = Branch & Zero;
				end
			else if (Branch_Op == 3'b10)
				begin
					Result = Branch & Zero;
				end
			else if (Branch_Op == 3'b11)
				begin
					Result = Branch & Zero;
				end
			else 
				begin
					Result = 1'b0;
				end
		end

endmodule

