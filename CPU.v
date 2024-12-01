`timescale 1ns / 1ps 
`default_nettype none 

`define Int 5'd0
`define AdEL 5'd4
`define AdES 5'd5
`define Syscall 5'd8
`define RI 5'd10
`define Ov 5'd12
//////////////////////////////////////////////////////////////////////////////////d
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
module CPU(
	input wire clk,
	input wire reset,
	input wire [5:0] HWInt,

	input wire [31:0] i_inst_rdata,
	input wire [31:0] m_data_rdata,

	output wire [31:0] macroscopic_pc,

	output wire [31:0] i_inst_addr,
	output wire [31:0] m_data_addr,
	output wire [31:0] m_data_wdata,
	output wire [3:0] m_data_byteen,
	output wire [31:0] m_inst_addr,

	output wire w_grf_we,
	output wire [4:0] w_grf_addr,
	output wire [31:0] w_grf_wdata,
	output wire [31:0] w_inst_addr 
    );

	/*********************F     area****************************/
	// Exception line
	wire Req;
	wire BD_F;
	wire [6:2] ExcCode_F;
	wire Branch_D;

	// IFU line
	wire [31:0] Instr_F, PC_F;
	wire [31:0] Next_PC_F;
	wire [31:0] PC_plus_4_F;
	wire EN_F;

	// ByPass line
    wire [31:0] Next_PC_D;
    wire [2:0] J_Op_D;
	wire Eret_D;
	wire If_Branch_D;

	// Exception
	assign BD_F = (Branch_D == 1'b1 || (|J_Op_D) == 1'b1) ? 1'b1 : 1'b0;
	assign ExcCode_F = ( (|PC_F[1:0]) == 1'b1 || PC_F < 32'h3000 || PC_F > 32'h6fff) ? `AdEL : 5'b0;
	// MUX Next_PC
	assign PC_plus_4_F = PC_F + 32'b100;
	assign Next_PC_F = (J_Op_D == 3'b0 && If_Branch_D == 1'b0 && Eret_D == 1'b0) ? PC_plus_4_F : Next_PC_D;
	// Connect out_im
	assign i_inst_addr = PC_F;
	assign Instr_F = i_inst_rdata;

	IFU ifu(.clk(clk), .reset(reset), .Req(Req), .Next_PC(Next_PC_F), .EN_F(EN_F),
		.PC(PC_F));
	/*********************F     area****************************/
	wire [31:0] Instr_D;
	wire [31:0] PC_D;
	wire EN_D;
	wire BD_D;
	wire [6:2] ExcCode_DF;

	FtoD f_to_d(.clk(clk), .reset(reset), .Instr_F2(Instr_F), .PC_F2(PC_F), .EN_D(EN_D), .Eret_D(Eret_D), .Req(Req), .Next_PC_F2(Next_PC_F), .BD_F2(BD_F), .ExcCode_F2(ExcCode_F),
		.Instr_D1(Instr_D), .PC_D1(PC_D), .BD_D1(BD_D), .ExcCode_D1(ExcCode_DF));

	/*********************D     area****************************/
	// Exception 
	wire [6:2] ExcCode_D;
	// CP0 line
	wire [31:0] EPC, EPC_M;
	// ByPass line
	wire [31:0] RegData_E;
	wire [31:0] RegData_M;
	wire [2:0] ByPass_Rs_D, ByPass_Rt_D;
	wire [2:0] ByPass_EPC_D;
	// controlUnit line
	wire [5:0] opcode_D, funct_D;
	wire [4:0] CP0code_D;

	wire [2:0] Branch_Op_D;
	wire [3:0] ALU_Op_D, MD_Op_D;
	wire [6:2] ExcCode_ctrl_D;
	wire BHExt_D, Byte_D, Half_D, RaLink_D, MemtoReg_D, ALUSrc_D, RegDst_D, RegWrite_D, MemWrite_D, SignedExt_D, Start_D, Mfhl_D, MD_nop_D, 
	CP0Write_D, CP0toReg_D, AriOv_D, DMOv_D;
	// NPC line 
	wire [25:0] tarAddr_D;
	wire [31:0] offset_D;
	wire [31:0] j_Reg_D;

	wire [31:0] PC_plus_8_D;
	// GRF line
	wire [4:0] A1_D, A2_D;
	wire [4:0] A3_W;
	wire [31:0] WD_W, WPC_W;
	
	wire [31:0] RD1_D, RD2_D;
	// Extend line
	wire [15:0] imm_D;
	
	wire [31:0] out_imm_D;
	// WriteReg line
	wire [4:0] Rs_D, Rt_D, Rd_D;
	// Branch line
	wire [31:0] Branch_RD1_D, Branch_RD2_D;

	// Exception
	assign ExcCode_D = ( (|ExcCode_ctrl_D) == 1'b1) ? ExcCode_ctrl_D : ExcCode_DF;
	// CP0 line
	assign EPC = (ByPass_EPC_D == 3'b1) ? RegData_E :
	             (ByPass_EPC_D == 3'b10) ? RegData_M : EPC_M;
	// controlUnit input
	assign opcode_D = Instr_D[31:26];
	assign funct_D = Instr_D[5:0];
	assign CP0code_D = Instr_D[25:21];
	// GRF input
	assign A1_D = Instr_D[25:21];
	assign A2_D = Instr_D[20:16];
	// NPC input
	assign j_Reg_D = (ByPass_Rs_D == 3'b1) ? RegData_E :
	                 (ByPass_Rs_D == 3'b10) ? RegData_M : RD1_D;

	assign offset_D = out_imm_D;
	assign tarAddr_D = Instr_D[25:0];
	// Extend input
	assign imm_D = Instr_D[15:0];
	// WriteReg input
	assign Rs_D = Instr_D[25:21];
	assign Rt_D = Instr_D[20:16];
	assign Rd_D = Instr_D[15:11];
	// Branch input
	assign Branch_RD1_D = (ByPass_Rs_D == 3'b1) ? RegData_E : 
	                      (ByPass_Rs_D == 3'b10) ? RegData_M : RD1_D;
	assign Branch_RD2_D = (ByPass_Rt_D == 3'b1) ? RegData_E :
	                      (ByPass_Rt_D == 3'b10) ? RegData_M : RD2_D;

	controlUnit controlunit(.opcode(opcode_D), .funct(funct_D), .CP0code(CP0code_D),
		.BHExt(BHExt_D), .Byte(Byte_D), .Half(Half_D), .RaLink(RaLink_D), .MemtoReg(MemtoReg_D), .ALUSrc(ALUSrc_D), .RegDst(RegDst_D), 
	.RegWrite(RegWrite_D), .MemWrite(MemWrite_D), .SignedExt(SignedExt_D), .Branch(Branch_D), .Start(Start_D), .Mfhl(Mfhl_D), .J_Op(J_Op_D), 
	.Branch_Op(Branch_Op_D), .ALU_Op(ALU_Op_D), .MD_Op(MD_Op_D), .MD_nop(MD_nop_D), .CP0Write(CP0Write_D), .CP0toReg(CP0toReg_D), .Eret(Eret_D), 
	.ExcCode(ExcCode_ctrl_D), .AriOv(AriOv_D), .DMOv(DMOv_D));

	NPC npc(.PC(PC_D), .J_Op(J_Op_D), .j_Reg(j_Reg_D), .If_Branch(If_Branch_D), .tarAddr(tarAddr_D), .offset(offset_D), .EPC(EPC), .Eret(Eret_D),
	  .PC_plus_8(PC_plus_8_D), .Next_PC(Next_PC_D));

	Branch branch(.Branch(Branch_D), .RD1(Branch_RD1_D), .RD2(Branch_RD2_D), .Branch_Op(Branch_Op_D),
		.If_Branch(If_Branch_D));

	GRF grf(.A1(A1_D), .A2(A2_D), .A3(A3_W), .WD(WD_W), .WPC(WPC_W), .clk(clk), .reset(reset), .WE(RegWrite_W), 
		.RD1(RD1_D), .RD2(RD2_D));

	Extend extend(.imm(imm_D), .SignedExt(SignedExt_D), .out_imm(out_imm_D));
	/***********************D     area***************************/
	wire clr_E;
	wire [3:0] ALU_Op_E, MD_Op_E;
	wire [4:0] Rs_E, Rt_E, Rd_E;
	wire [31:0] RD1_E, RD2_E, Imm_E, PC_E, PC_plus_8_E;
	wire BHExt_E, Byte_E, Half_E, RaLink_E, MemtoReg_E, ALUSrc_E, RegDst_E, RegWrite_E, MemWrite_E, SignedExt_E, Branch_E, Start_E, Mfhl_E, CP0Write_E, CP0toReg_E, Eret_E;
	wire [6:2] ExcCode_temp_E;
	wire BD_E;
	wire AriOv_E;
	wire DMOv_E;

	DtoE d_to_e(.clk(clk), .reset(reset), .clr_E(clr_E), .Req(Req), .BHExt_D2(BHExt_D), .Byte_D2(Byte_D), .Half_D2(Half_D), .RaLink_D2(RaLink_D), .MemtoReg_D2(MemtoReg_D), 
	.ALUSrc_D2(ALUSrc_D), .RegDst_D2(RegDst_D), .RegWrite_D2(RegWrite_D), .MemWrite_D2(MemWrite_D), .Start_D2(Start_D), .Mfhl_D2(Mfhl_D), .ALU_Op_D2(ALU_Op_D), 
	.MD_Op_D2(MD_Op_D), .RD1_D2(RD1_D), .RD2_D2(RD2_D), .Rs_D2(Rs_D), .Rt_D2(Rt_D), .Rd_D2(Rd_D), .Imm_D2(out_imm_D), .PC_D2(PC_D), .PC_plus_8_D2(PC_plus_8_D),
	.CP0Write_D2(CP0Write_D), .CP0toReg_D2(CP0toReg_D), .Eret_D2(Eret_D),  .ExcCode_D2(ExcCode_D), .BD_D2(BD_D), .AriOv_D2(AriOv_D), .DMOv_D2(DMOv_D),
			.BHExt_E1(BHExt_E), .Byte_E1(Byte_E), .Half_E1(Half_E), .RaLink_E1(RaLink_E), .MemtoReg_E1(MemtoReg_E), 
	.ALUSrc_E1(ALUSrc_E), .RegDst_E1(RegDst_E), .RegWrite_E1(RegWrite_E), .MemWrite_E1(MemWrite_E), .Start_E1(Start_E), .Mfhl_E1(Mfhl_E), .ALU_Op_E1(ALU_Op_E), 
	.MD_Op_E1(MD_Op_E), .RD1_E1(RD1_E), .RD2_E1(RD2_E), .Rs_E1(Rs_E), .Rt_E1(Rt_E), .Rd_E1(Rd_E), .Imm_E1(Imm_E), .PC_E1(PC_E), .PC_plus_8_E1(PC_plus_8_E),
	.CP0Write_E1(CP0Write_E), .CP0toReg_E1(CP0toReg_E), .Eret_E1(Eret_E), .ExcCode_E1(ExcCode_temp_E), .BD_E1(BD_E), .AriOv_E1(AriOv_E), .DMOv_E1(DMOv_E));

	/***********************E     area***************************/
	// Exception
	wire [6:2] ExcCode_E;
	wire [4:0] CP0tarReg_E;
	// E area line
	wire [4:0] WriteReg_E;
	wire [31:0] MemData_E;
	wire [2:0] ByPass_SrcA_E, ByPass_SrcB_E;
    wire [31:0] RegData_W;
	wire [31:0] NewRD1_E, NewRD2_E;
	// ALU line
	wire [31:0] Src_A_E, Src_B_E;
	wire Overflow_E;

	wire Zero;
	wire [31:0] ALUOut_E;
	// MDU line
	wire [31:0] HiLo_E;
	wire Busy_E;

	// Exception
	assign ExcCode_E = (AriOv_E == 1'b1 && Overflow_E == 1'b1) ? `Ov :
	                   (DMOv_E == 1'b1 && MemtoReg_E == 1'b1 && Overflow_E == 1'b1) ? `AdEL : 
					   (DMOv_E == 1'b1 && MemWrite_E == 1'b1 && Overflow_E == 1'b1) ? `AdES : ExcCode_temp_E;
	// ByPassing
	assign NewRD1_E = (ByPass_SrcA_E == 3'b0) ? RD1_E : 
					  (ByPass_SrcA_E == 3'b10) ? RegData_M : 
					  (ByPass_SrcA_E == 3'b11) ? RegData_W : RD1_E;
	assign NewRD2_E = (ByPass_SrcB_E == 3'b0) ? RD2_E :
					  (ByPass_SrcB_E == 3'b10) ? RegData_M :
					  (ByPass_SrcB_E == 3'b11) ? RegData_W : RD2_E ;

	// ALU input
	assign Src_A_E = NewRD1_E;
	assign Src_B_E = (ALUSrc_E == 1'b1) ? Imm_E : NewRD2_E;

    // MUX MemData
	assign MemData_E = NewRD2_E;
	
	// MUX WriteReg
    assign WriteReg_E = (RaLink_E == 1'b1) ? 5'h1f :
	                    (RegDst_E == 1'b1 || CP0Write_E == 1'b1) ? Rd_E : Rt_E;
	
	// MUX CP0Reg
	assign CP0tarReg_E = Rd_E;

	// MUX RegData
	assign RegData_E = (RaLink_E == 1'b1) ? PC_plus_8_E :
	                   (Mfhl_E == 1'b1) ? HiLo_E : NewRD2_E;

	ALU alu(.Src_A(Src_A_E), .Src_B(Src_B_E), .ALU_OP(ALU_Op_E), 
	        .ALUOut(ALUOut_E), .Overflow(Overflow_E));

	MDU mdu(.clk(clk), .reset(reset), .Req(Req), .A(Src_A_E), .B(Src_B_E), .MD_Op(MD_Op_E), .Start(Start_E),
	        .HiLo(HiLo_E), .Busy(Busy_E));
	/************************E     area****************************/
    wire BHExt_M;   
    wire Byte_M; 
	wire Half_M;
    wire RaLink_M;  
    wire MemtoReg_M; 
    wire RegWrite_M; 
    wire MemWrite_M;
	wire Mfhl_M;
	wire CP0Write_M;
	wire CP0toReg_M;
	wire Eret_M;
    wire [31:0] ALUOut_M; 
    wire [31:0] MemData_M;  
	wire [4:0] WriteReg_M;
	wire [31:0] PC_M;
	wire [31:0] PC_plus_8_M;
	wire [31:0] RegData_temp_M;
	wire [6:2] ExcCode_temp_M;
	wire BD_M;
	wire [4:0] CP0tarReg_M;
 

	EtoM e_to_m(.clk(clk), .reset(reset), .Req(Req), .BHExt_E2(BHExt_E), .Byte_E2(Byte_E), .Half_E2(Half_E), .RaLink_E2(RaLink_E), .MemtoReg_E2(MemtoReg_E), .RegWrite_E2(RegWrite_E), 
	.MemWrite_E2(MemWrite_E), .ALUOut_E2(ALUOut_E), .MemData_E2(MemData_E), .WriteReg_E2(WriteReg_E), .PC_E2(PC_E), .PC_plus_8_E2(PC_plus_8_E), 
	.Mfhl_E2(Mfhl_E), .RegData_E2(RegData_E), .CP0Write_E2(CP0Write_E), .CP0toReg_E2(CP0toReg_E), .Eret_E2(Eret_E), .ExcCode_E2(ExcCode_E), .BD_E2(BD_E), .CP0tarReg_E2(CP0tarReg_E),
			.BHExt_M1(BHExt_M), .Byte_M1(Byte_M), .Half_M1(Half_M), .RaLink_M1(RaLink_M), .MemtoReg_M1(MemtoReg_M), .RegWrite_M1(RegWrite_M), 
	.MemWrite_M1(MemWrite_M), .ALUOut_M1(ALUOut_M), .MemData_M1(MemData_M), .WriteReg_M1(WriteReg_M), .PC_M1(PC_M), .PC_plus_8_M1(PC_plus_8_M), 
	.Mfhl_M1(Mfhl_M), .RegData_M1(RegData_temp_M), .CP0Write_M1(CP0Write_M), .CP0toReg_M1(CP0toReg_M), .Eret_M1(Eret_M), .ExcCode_M1(ExcCode_temp_M), .BD_M1(BD_M), .CP0tarReg_M1(CP0tarReg_M));

	/************************M     area****************************/
	// Exception
	wire [6:2] ExcCode_M;
	reg LoadExc_M, StoreExc_M;
	wire Word_M;
	wire DMExc_M;
	// DM line 
	wire [31:0] Addr_M;

	wire [31:0] ReadData_M;
	// CP0 line 
	wire [31:0] CP0_RD_M;

	// Exception
	assign Word_M = (MemtoReg_M == 1'b1 || MemWrite_M == 1'b1) && ( !(Half_M == 1'b1 || Byte_M == 1'b1) );
	assign ExcCode_M = (MemtoReg_M == 1'b1 && LoadExc_M == 1'b1) ? `AdEL :
	                   (MemWrite_M == 1'b1 && StoreExc_M == 1'b1) ? `AdES : ExcCode_temp_M;
	assign DMExc_M = LoadExc_M || StoreExc_M;
	/**LoadExc_M**/
	always @(*)
	    begin
			if ( !( (Addr_M >= 32'h0 && Addr_M <= 32'h2fff) || (Addr_M >= 32'h7f00 && Addr_M <= 32'h7f0b) || (Addr_M >= 32'h7f10 && Addr_M <= 32'h7f1b) || (Addr_M >= 32'h7f20 && Addr_M <= 32'h7f23) ) )
			    begin
				    LoadExc_M = 1'b1;
				end
			else if ( (Half_M == 1'b1 || Byte_M == 1'b1) && ((Addr_M >= 32'h7f00 && Addr_M <= 32'h7f0b) || (Addr_M >= 32'h7f10 && Addr_M <= 32'h7f1b)) )
				begin
					LoadExc_M = 1'b1;
				end
			else if ( (Half_M == 1'b1 && Addr_M[0] == 1'b1) || (Word_M == 1'b1 && (|Addr_M[1:0]) == 1'b1) )
				begin
					LoadExc_M = 1'b1;
				end
			else 
				begin
					LoadExc_M = 1'b0;
				end
		end
	/**StoreExc_M**/
	always @(*) 
		begin
			if ( !( (Addr_M>= 32'h0 && Addr_M <= 32'h2fff) || (Addr_M >= 32'h7f00 && Addr_M <= 32'h7f0b) || (Addr_M >= 32'h7f10 && Addr_M <= 32'h7f1b) || (Addr_M >= 32'h7f20 && Addr_M <= 32'h7f23) ) )
			    begin
				    StoreExc_M = 1'b1;
				end
			else if ( (Half_M == 1'b1 || Byte_M == 1'b1) && ((Addr_M >= 32'h7f00 && Addr_M <= 32'h7f0b) || (Addr_M >= 32'h7f10 && Addr_M <= 32'h7f1b)) )
				begin
					StoreExc_M = 1'b1;
				end
			else if ( (Half_M == 1'b1 && Addr_M[0] == 1'b1) || (Word_M == 1'b1 && (|Addr_M[1:0]) == 1'b1) )
				begin
					StoreExc_M = 1'b1;
				end
			else if ( (Addr_M >= 32'h7f08 && Addr_M <= 32'h7f0b) || (Addr_M >= 32'h7f18 && Addr_M <= 32'h7f1b))
				begin
					StoreExc_M = 1'b1;
				end
			else 
				begin
					StoreExc_M = 1'b0;
				end
		end

	// MUX RegData_M
	assign RegData_M = (Mfhl_M == 1'b1 || RaLink_M == 1'b1 || CP0Write_M == 1'b1) ? RegData_temp_M : 
	                   (CP0toReg_M == 1'b1) ? CP0_RD_M : ALUOut_M;
    // DM input
	assign Addr_M = ALUOut_M;
	// outside dm
	assign m_inst_addr = PC_M;
	assign m_data_addr = Addr_M;
	assign macroscopic_pc = PC_M;

	DM dm(.clk(clk), .reset(reset), .A(Addr_M), .WD(MemData_M), .Byte(Byte_M), .Half(Half_M), .BHExt(BHExt_M), .WE(MemWrite_M), .m_data_rdata(m_data_rdata), .DMExc(DMExc_M),
		.m_data_wdata(m_data_wdata), .m_data_byteen(m_data_byteen), .RD(ReadData_M));

	CP0 cp0(.clk(clk), .reset(reset), .WE(CP0Write_M), .BD_in(BD_M), .EXL_Clr(Eret_M), .CP0_WAddr(WriteReg_M), .CP0_RAddr(CP0tarReg_M), .ExcCode_in(ExcCode_M), 
	.HWInt(HWInt), .CP0_WD(RegData_M), .VPC(PC_M),
	        .Req(Req), .EPC_out(EPC_M), .CP0_RD(CP0_RD_M));
	/*************************M    area****************************/
    wire RaLink_W;
    wire MemtoReg_W;
    wire RegWrite_W;
    wire [31:0] ReadData_W;
    wire [4:0] WriteReg_W;
	wire [31:0] PC_W;
	wire [31:0] RegData_temp_W;

	MtoW m_to_w(.clk(clk), .reset(reset), .Req(Req), .MemtoReg_M2(MemtoReg_M), .RegWrite_M2(RegWrite_M), .ReadData_M2(ReadData_M), 
	.WriteReg_M2(WriteReg_M), .PC_M2(PC_M), .RegData_M2(RegData_M),
	        .MemtoReg_W1(MemtoReg_W), .RegWrite_W1(RegWrite_W), .ReadData_W1(ReadData_W), 
	.WriteReg_W1(WriteReg_W), .PC_W1(PC_W), .RegData_W1(RegData_temp_W));

	/*************************W    area****************************/
    // W area line
	assign RegData_W = (MemtoReg_W == 1'b1) ? ReadData_W : RegData_temp_W;

	// system output
	assign w_grf_we = RegWrite_W;
	assign w_grf_addr = WriteReg_W;
	assign w_grf_wdata = RegData_W;
	assign w_inst_addr = PC_W;

	// GRF write line
	assign A3_W = WriteReg_W;
	assign WD_W = RegData_W;
	assign WPC_W = PC_W;

	/*************************W    area****************************/

	// Conflict Unit
	Conflict conflict(.Branch_D(Branch_D), .J_Op_D(J_Op_D), .Rs_D(Rs_D), .Rt_D(Rt_D), .MD_nop_D(MD_nop_D),
	.Rs_E(Rs_E), .Rt_E(Rt_E), .RegWrite_E(RegWrite_E), .MemtoReg_E(MemtoReg_E), .WriteReg_E(WriteReg_E), .Start_E(Start_E), .Busy_E(Busy_E), .RaLink_E(RaLink_E), 
	.Mfhl_E(Mfhl_E), .CP0Write_E(CP0Write_E),
	.MemtoReg_M(MemtoReg_M),  .RegWrite_M(RegWrite_M), .WriteReg_M(WriteReg_M), .WriteReg_W(WriteReg_W), .RegWrite_W(RegWrite_W), .CP0Write_M(CP0Write_M),
			.ByPass_Rs_D(ByPass_Rs_D), .ByPass_Rt_D(ByPass_Rt_D), .ByPass_EPC_D(ByPass_EPC_D), .ByPass_SrcA_E(ByPass_SrcA_E), .ByPass_SrcB_E(ByPass_SrcB_E), 
	.EN_F(EN_F), .EN_D(EN_D), .clr_E(clr_E));

endmodule

