`timescale 1ns / 1ps
`default_nettype none

`define add 6'b100000
`define sub 6'b100010
`define jr  6'b001000
`define ori 6'b001101
`define lui 6'b001111
`define j   6'b000010
`define jal 6'b000011
`define lw  6'b100011
`define sw  6'b101011
`define lb  6'b100000
`define lbu 6'b100100
`define beq 6'b000100
`define bne 6'b000101
`define bgtz 6'b000111
`define sb  6'b101000
`define lh  6'b100001
`define sh  6'b101001
`define and 6'b100100
`define or  6'b100101
`define slt 6'b101010
`define sltu 6'b101011
`define addi 6'b001000
`define andi 6'b001100
`define mult 6'b011000
`define multu 6'b011001
`define div  6'b011010
`define divu 6'b011011
`define mfhi 6'b010000
`define mflo 6'b010010
`define mthi 6'b010001
`define mtlo 6'b010011
`define mtc0 5'b00100
`define mfc0 5'b00000
`define syscall 6'b001100
`define eret 6'b011000
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    11:07:47 10/29/2024 
// Design Name: 
// Module Name:    controlUnit 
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
module controlUnit(
	input wire [31:26] opcode,
	input wire [5:0] funct,
	input wire [25:21] CP0code, 
	
	output wire BHExt,
	output wire Byte, 
	output wire Half,
	output wire RaLink, 
	output wire MemtoReg, 
	output wire ALUSrc, 
	output wire RegDst,	
	output wire RegWrite, 
	output wire MemWrite, 
	output wire SignedExt, 
	output wire Branch,
	output wire Start, 
	output wire Mfhl,
	output wire MD_nop,
    output wire CP0Write,
	output wire CP0toReg,
	output wire Eret, 
	output wire AriOv,
	output wire DMOv,
	output reg [2:0] J_Op,
	output reg [2:0] Branch_Op,
	output reg [3:0] ALU_Op,
	output reg [3:0] MD_Op,
	output wire [6:2] ExcCode
    );

	// var
	wire add, sub, ori, lui, j, jal, jr, lw, sw, beq, bne, lb, lbu, sb, bgtz, lh, sh, 
	and_instr, or_instr, slt, sltu, addi, andi, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, 
	mtc0, mfc0, syscall, eret, nop;
	
	parameter Syscall = 5'd8;
	parameter RI = 5'd10;

	// Exception
	assign ExcCode = (syscall == 1'b1) ? Syscall :
	                 ( (add | sub | ori | lui | j | jal | jr | lw | sw | beq | bne | lb | lbu | sb | bgtz | lh | sh | 
					 and_instr | or_instr | slt | sltu | addi | andi | mult | multu | div | divu | mfhi | mflo | mthi | mtlo | 
	                 mtc0 | mfc0 | syscall | eret | nop) == 1'b0 ) ? RI : 5'b0;

	// output assign
	assign BHExt = lb | lh;
	assign Byte = lbu | lb | sb;
	assign Half = lh | sh;
	assign RaLink = jal;
	assign MemtoReg = lbu | lb | lw | lh;
	assign ALUSrc = lbu | lb | sb | sw | lw | lui | ori | lh | sh | addi | andi;
	assign RegDst = add | sub | and_instr | or_instr | slt | sltu | mfhi | mflo;
	assign RegWrite = lbu | lb | lw | lh | jal | lui | ori | add | sub | and_instr | or_instr | slt | sltu | addi | andi | mfhi | mflo | mfc0;
	assign MemWrite = sw | sb | sh;
	assign SignedExt = lbu | lb | sb | bne | beq | sw | lw | bgtz | lh | sh | addi;
	assign Branch = bne | beq | bgtz;
	assign Start = mult | multu | div | divu;
	assign Mfhl = mfhi | mflo;
	assign MD_nop = mfhi | mflo | mthi | mtlo;
	assign CP0Write = mtc0;
	assign CP0toReg = mfc0;
	assign Eret = eret;
	assign AriOv = add | sub | addi;
	assign DMOv = sw | lw | sh | lh | sb | lb | lbu;

	// J_Op
	always @(*)
		begin
			if (j == 1'b1)
				begin
					J_Op = 3'b1;
				end
			else if (jal == 1'b1)
				begin
					J_Op = 3'b10;
				end
			else if (jr == 1'b1)
				begin
					J_Op = 3'b11;
				end
			else 
				begin
					J_Op = 3'b0;
				end
		end
	
	// ALU_Op
	always @(*)
		begin
			if (add == 1'b1 || addi == 1'b1)
				begin
					ALU_Op = 4'b0;
				end
			else if (sub == 1'b1)
				begin
					ALU_Op = 4'b1;
				end
			else if (ori == 1'b1 || or_instr == 1'b1)
				begin
					ALU_Op = 4'b10;
				end
			else if (lui == 1'b1)
				begin
					ALU_Op = 4'b11;
				end
			else if (and_instr == 1'b1 || andi == 1'b1)
				begin
					ALU_Op = 4'b100;
				end
			else if (slt == 1'b1)
				begin
					ALU_Op = 4'b101;
				end
			else if (sltu == 1'b1)
				begin
					ALU_Op = 4'b110;
				end
			else 
				begin
					ALU_Op = 4'b0;
				end
		end
		
	// Branch_Op
	always @(*)
		begin
			if (beq == 1'b1)
				begin
					Branch_Op = 3'b1;
				end
			else if (bne == 1'b1)
				begin
					Branch_Op = 3'b10;
				end
			else if (bgtz == 1'b1)
				begin
					Branch_Op = 3'b11;
				end
			else 
				begin
					Branch_Op = 3'b0;
				end
		end

	// MD_Op
	always @(*) 
	    begin
			if (mult == 1'b1)
			    begin
					MD_Op = 4'b0001;
				end
			else if (multu == 1'b1)
				begin
					MD_Op = 4'b0010;
				end
			else if (div == 1'b1)
				begin
					MD_Op = 4'b0011;
				end
			else if (divu == 1'b1)
				begin
					MD_Op = 4'b0100;
				end
			else if (mfhi == 1'b1)
				begin
					MD_Op = 4'b0101;
				end
			else if (mflo == 1'b1)
				begin
					MD_Op = 4'b0110;
				end
			else if (mthi == 1'b1)
				begin
					MD_Op = 4'b0111;
				end
			else if (mtlo == 1'b1)
				begin
					MD_Op = 4'b1000;
				end
			else 
				begin
					MD_Op = 4'b0000;
				end
		end
		
	// recognize operation
	assign nop = (opcode == 6'b000000) && (CP0code == 5'b00000) && (funct == 6'b000000);
	assign add = (opcode == 6'b000000) && (funct == `add);
	assign sub = (opcode == 6'b000000) && (funct == `sub);
	assign and_instr = (opcode == 6'b000000 && funct == `and);
	assign or_instr  = (opcode == 6'b000000 && funct == `or);
	assign slt = (opcode == 6'b000000) && (funct == `slt);
	assign sltu = (opcode == 6'b000000) && (funct == `sltu);
	assign jr  = (opcode == 6'b000000) && (funct == `jr);
	assign mult = (opcode == 6'b000000) && (funct == `mult);
	assign multu = (opcode == 6'b000000) && (funct == `multu);
	assign div = (opcode == 6'b000000) && (funct == `div);
	assign divu = (opcode == 6'b000000) && (funct == `divu);
	assign mfhi = (opcode == 6'b000000) && (funct == `mfhi);
	assign mflo = (opcode == 6'b000000) && (funct == `mflo);
	assign mthi = (opcode == 6'b000000) && (funct == `mthi);
	assign mtlo = (opcode == 6'b000000) && (funct == `mtlo);
	assign syscall = (opcode == 6'b000000) && (funct == `syscall);
	assign eret = (opcode == 6'b010000) && (funct == `eret);
	assign mtc0 = (opcode == 6'b010000) && (CP0code == `mtc0);
	assign mfc0 = (opcode == 6'b010000) && (CP0code == `mfc0);
	assign ori = (opcode == `ori);
	assign lui = (opcode == `lui);
	assign j   = (opcode == `j);
	assign jal = (opcode == `jal);
	assign lw  = (opcode == `lw);
	assign sw  = (opcode == `sw);
	assign beq = (opcode == `beq);
	assign bne = (opcode == `bne);
	assign bgtz = (opcode == `bgtz);
	assign lb  = (opcode == `lb);
	assign lbu = (opcode == `lbu);
	assign sb  = (opcode == `sb);
	assign lh  = (opcode == `lh);
	assign sh  = (opcode == `sh);
	assign addi = (opcode == `addi);
	assign andi = (opcode == `andi);

endmodule

