`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    17:37:53 11/05/2024 
// Design Name: 
// Module Name:    DtoE 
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
module DtoE(
    input wire clk,
    input wire reset,
    input wire clr_E,
    input wire Req,
    input wire BHExt_D2,
    input wire Byte_D2,
    input wire Half_D2,
    input wire RaLink_D2,
    input wire MemtoReg_D2,
    input wire ALUSrc_D2,
    input wire RegDst_D2,
    input wire RegWrite_D2,
    input wire MemWrite_D2,
    input wire Start_D2,
    input wire Mfhl_D2,
    input wire CP0Write_D2,
    input wire CP0toReg_D2,
    input wire Eret_D2,
    input wire [3:0] ALU_Op_D2,
    input wire [3:0] MD_Op_D2,
    input wire [31:0] RD1_D2,
    input wire [31:0] RD2_D2,
    input wire [4:0] Rs_D2,
    input wire [4:0] Rt_D2,
    input wire [4:0] Rd_D2,
    input wire [31:0] Imm_D2,
    input wire [31:0] PC_plus_8_D2,
    input wire [31:0] PC_D2,
    input wire [6:2] ExcCode_D2,
    input wire BD_D2,
    input wire AriOv_D2,
    input wire DMOv_D2,

    output wire BHExt_E1,
    output wire Byte_E1,
    output wire Half_E1,
    output wire RaLink_E1, 
    output wire MemtoReg_E1,
    output wire ALUSrc_E1,
    output wire RegDst_E1,
    output wire RegWrite_E1,
    output wire MemWrite_E1,
    output wire Start_E1,
    output wire Mfhl_E1,
    output wire CP0Write_E1,
    output wire CP0toReg_E1,
    output wire Eret_E1,
    output wire [3:0] ALU_Op_E1,
    output wire [3:0] MD_Op_E1, 
    output wire [31:0] RD1_E1,
    output wire [31:0] RD2_E1,
    output wire [4:0] Rs_E1,
    output wire [4:0] Rt_E1,
    output wire [4:0] Rd_E1,
    output wire [31:0] Imm_E1,
    output wire [31:0] PC_plus_8_E1,
    output wire [31:0] PC_E1,
    output wire [6:2] ExcCode_E1,
    output wire BD_E1,
    output wire AriOv_E1,
    output wire DMOv_E1
    );

    parameter RI = 5'd10;

    reg BHExt;
    reg Byte;
    reg Half;
    reg RaLink;
    reg MemtoReg;
    reg ALUSrc;
    reg RegDst;
    reg RegWrite;
    reg MemWrite;
    reg Start;
    reg Mfhl;
    reg CP0Write;
    reg CP0toReg;
    reg Eret;
    reg [3:0] ALU_Op;
    reg [3:0] MD_Op;
    reg [31:0] RD1;
    reg [31:0] RD2;
    reg [4:0] Rs;
    reg [4:0] Rt;
    reg [4:0] Rd;
    reg [31:0] Imm;
    reg [31:0] PC_plus_8;
    reg [31:0] PC;
    reg [6:2] ExcCode;
    reg BD;
    reg AriOv;
    reg DMOv;

    assign BHExt_E1 = BHExt;
    assign Byte_E1 = Byte;
    assign Half_E1 = Half;
    assign RaLink_E1 = RaLink;
    assign MemtoReg_E1 = MemtoReg;
    assign ALUSrc_E1 = ALUSrc;
    assign RegDst_E1 = RegDst;
    assign RegWrite_E1 = RegWrite;
    assign MemWrite_E1 = MemWrite;
    assign Start_E1 = Start;
    assign Mfhl_E1 = Mfhl;
    assign CP0Write_E1 = CP0Write;
    assign CP0toReg_E1 = CP0toReg;
    assign Eret_E1 = Eret;
    assign ALU_Op_E1 = ALU_Op;
    assign MD_Op_E1 = MD_Op;
    assign RD1_E1 = RD1; 
    assign RD2_E1 = RD2;
    assign Rs_E1 = Rs;
    assign Rt_E1 = Rt;
    assign Rd_E1 = Rd;
    assign Imm_E1 = Imm;
    assign PC_plus_8_E1 = PC_plus_8;
    assign PC_E1 = PC;
    assign ExcCode_E1 = ExcCode;
    assign BD_E1 = BD;
    assign AriOv_E1 = AriOv;
    assign DMOv_E1 = DMOv;

    always @(posedge clk) 
        begin
            if (reset == 1'b1)
                begin
                    BHExt <= 1'b0;
                    Byte <= 1'b0;
                    Half <= 1'b0;
                    RaLink <= 1'b0;
                    MemtoReg <= 1'b0;
                    ALUSrc <= 1'b0;
                    RegDst <= 1'b0;
                    RegWrite <= 1'b0;
                    MemWrite <= 1'b0;
                    Start <= 1'b0;
                    Mfhl <= 1'b0;
                    CP0Write <= 1'b0;
                    CP0toReg <= 1'b0;
                    Eret <= 1'b0;
                    ALU_Op <= 4'b0;
                    MD_Op <= 4'b0;
                    RD1 <= 32'b0;
                    RD2 <= 32'b0;
                    Rs <= 5'b0;
                    Rt <= 5'b0;
                    Rd <= 5'b0;
                    Imm <= 32'b0;
                    PC_plus_8 <= 32'b0;
                    PC <= 32'b0;
                    ExcCode <= 5'b0;
                    BD <= 1'b0;
                    AriOv <= 1'b0;
                    DMOv <= 1'b0;
                end
            else if (clr_E == 1'b1 || Req == 1'b1)
                begin
                    BHExt <= 1'b0;
                    Byte <= 1'b0;
                    Half <= 1'b0;
                    RaLink <= 1'b0;
                    MemtoReg <= 1'b0;
                    ALUSrc <= 1'b0;
                    RegDst <= 1'b0;
                    RegWrite <= 1'b0;
                    MemWrite <= 1'b0;
                    Start <= 1'b0;
                    Mfhl <= 1'b0;
                    CP0Write <= 1'b0;
                    CP0toReg <= 1'b0;
                    Eret <= 1'b0;
                    ALU_Op <= 4'b0;
                    MD_Op <= 4'b0;
                    RD1 <= 32'b0;
                    RD2 <= 32'b0;
                    Rs <= 5'b0;
                    Rt <= 5'b0;
                    Rd <= 5'b0;
                    Imm <= 32'b0;
                    PC_plus_8 <= 32'b0;
                    PC <= (Req == 1'b1) ? 32'h4180 : PC_D2;
                    ExcCode <= 5'b0;
                    BD <= (Req == 1'b1) ? 1'b0 : BD_D2;
                    AriOv <= 1'b0;
                    DMOv <= 1'b0;
                end
            else if (ExcCode_D2 == RI)
                begin
                    BHExt <= 1'b0;
                    Byte <= 1'b0;
                    Half <= 1'b0;
                    RaLink <= 1'b0;
                    MemtoReg <= 1'b0;
                    ALUSrc <= 1'b0;
                    RegDst <= 1'b0;
                    RegWrite <= 1'b0;
                    MemWrite <= 1'b0;
                    Start <= 1'b0;
                    Mfhl <= 1'b0;
                    CP0Write <= 1'b0;
                    CP0toReg <= 1'b0;
                    Eret <= 1'b0;
                    ALU_Op <= 4'b0;
                    MD_Op <= 4'b0;
                    RD1 <= 32'b0;
                    RD2 <= 32'b0;
                    Rs <= 5'b0;
                    Rt <= 5'b0;
                    Rd <= 5'b0;
                    Imm <= 32'b0;
                    PC_plus_8 <= 32'b0;
                    PC <= PC_D2;
                    ExcCode <= ExcCode_D2;
                    BD <= BD_D2;
                    AriOv <= 1'b0;
                    DMOv <= 1'b0;
                end
            else 
                begin
                    BHExt <= BHExt_D2;
                    Byte <= Byte_D2;
                    Half <= Half_D2;
                    RaLink <= RaLink_D2;
                    MemtoReg <= MemtoReg_D2;
                    ALUSrc <= ALUSrc_D2;
                    RegDst <= RegDst_D2;
                    RegWrite <= RegWrite_D2;
                    MemWrite <= MemWrite_D2;
                    Start <= Start_D2;
                    Mfhl <= Mfhl_D2;
                    CP0Write <= CP0Write_D2;
                    CP0toReg <= CP0toReg_D2;
                    Eret <= Eret_D2;
                    ALU_Op <= ALU_Op_D2;
                    MD_Op <= MD_Op_D2;
                    RD1 <= RD1_D2;
                    RD2 <= RD2_D2; 
                    Rs <= Rs_D2;
                    Rt <= Rt_D2;
                    Rd <= Rd_D2;
                    Imm <= Imm_D2;
                    PC_plus_8 <= PC_plus_8_D2;
                    PC <= PC_D2;
                    ExcCode <= ExcCode_D2;
                    BD <= BD_D2;
                    AriOv <= AriOv_D2;
                    DMOv <= DMOv_D2;
                end
        end

endmodule
