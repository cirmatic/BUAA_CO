`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    11:05:23 10/29/2024 
// Design Name: 
// Module Name:    mips 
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
module mips(
	input wire clk,
	input wire reset
    );

// line define
	// IFU line
	wire [31:0] Instr, PC;

	// controlUnit line
	wire [5:0] opcode, funct;

	wire [2:0] J_Op, Branch_Op, ALU_Op;
	wire BHExt, BH, RaLink, MemtoReg, ALUSrc, RegDst, RegWrite, MemWrite, SignedExt, Branch;
	// NPC line 
	wire [25:0] tarAddr;
	wire [31:0] offset;
	wire [31:0] rs;

	wire [31:0] PC_plus_4;
    wire [31:0] Next_PC;

	// GRF line
	wire [4:0] A1, A2, A3;
	wire [31:0] WD, WPC;
	
	wire [31:0] RD1, RD2;

	// ALU line
	wire [31:0] Src_A, Src_B;

	wire Zero;
	wire [31:0] ALU_Result;

	// Extend line
	wire [15:0] imm;
	
	wire [31:0] out_imm;

	// Branch line
	wire If_Branch;

	// DM line 
	wire [31:0] DM_A, DM_WD, DM_pc;

	wire [31:0] DM_RD;
	
// module create
	IFU ifu(.clk(clk), .reset(reset), .Next_PC(Next_PC), .PC(PC), .Instr(Instr));
	
	controlUnit controlunit(.opcode(opcode), .funct(funct),
	.BHExt(BHExt), .BH(BH), .RaLink(RaLink), .MemtoReg(MemtoReg), 	.ALUSrc(ALUSrc), 
	.RegDst(RegDst), .RegWrite(RegWrite), .MemWrite(MemWrite), .SignedExt(SignedExt), .Branch(Branch), 
	.J_Op(J_Op), .Branch_Op(Branch_Op), .ALU_Op(ALU_Op));
	
	NPC npc(.PC(PC), .J_Op(J_Op), .rs(rs), .If_Branch(If_Branch), .tarAddr(tarAddr), .offset(offset), 
	  .PC_plus_4(PC_plus_4), .Next_PC(Next_PC));
	
	GRF grf(.A1(A1), .A2(A2), .A3(A3), .WD(WD), .WPC(WPC), .clk(clk), .reset(reset), .WE(RegWrite), 
	.RD1(RD1), .RD2(RD2));

	ALU alu(.Src_A(Src_A), .Src_B(Src_B), .OP(ALU_Op), .Branch_Op(Branch_Op), .Zero(Zero),  .Result(ALU_Result));
	
	Extend extend(.imm(imm), .SignedExt(SignedExt), .out_imm(out_imm));

	Branch branch(.Branch(Branch), .Zero(Zero), .Branch_Op(Branch_Op), .Result(If_Branch));

	DM dm(.A(DM_A), .WD(DM_WD), .pc(DM_pc), .BH(BH), .BHExt(BHExt), .WE(MemWrite), .clk(clk), .reset(reset), .RD(DM_RD));
// modules connection
	
	// IFU input
	//none

	//Branch input
	//none

	// controlUnit input
	assign opcode = Instr[31:26];
	assign funct = Instr[5:0];
	
	// Extend input
	assign imm = Instr[15:0];

	// GRF input
	assign A1 = Instr[25:21];
	assign A2 = Instr[20:16];
	assign A3 = (RaLink == 1'b1) ? 5'h1f :
	            (RegDst == 1'b1) ? Instr[15:11] : Instr[20:16];
	assign WD = (RaLink == 1'b1) ? PC_plus_4 : 
	            (MemtoReg == 1'b1) ? DM_RD : ALU_Result;
	assign WPC = PC;
	
	// NPC input
	assign rs = RD1;
	assign offset = out_imm;
	assign tarAddr = Instr[25:0];

    // DM input
	assign DM_A = ALU_Result;
	assign DM_WD = RD2;
	assign DM_pc = PC;
			
	// ALU input
	assign Src_A = RD1;
	assign Src_B = (ALUSrc == 1'b0) ? RD2 : out_imm;
	
endmodule

