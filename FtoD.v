`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:22:43 11/05/2024 
// Design Name: 
// Module Name:    D 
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
module FtoD(
    input wire clk,
    input wire reset,
    input wire Req,
    input wire Eret_D,
    input wire EN_D,
    input wire [31:0] Instr_F2,
    input wire [31:0] PC_F2,
    input wire [31:0] Next_PC_F2,
    input wire BD_F2, 
    input wire [6:2] ExcCode_F2,

    output wire [31:0] Instr_D1,
    output wire [31:0] PC_D1,	
    output wire BD_D1,
    output wire [6:2] ExcCode_D1
    );

    parameter AdEL = 5'd4;

    reg [31:0] Instr;
    reg [31:0] PC;
    reg BD;
    reg [6:2] ExcCode;

    assign Instr_D1 = Instr;
    assign PC_D1 = PC;
    assign BD_D1 = BD;
    assign ExcCode_D1 = ExcCode;

    always @(posedge clk)
        begin
            if (reset == 1'b1)
                begin
                    Instr <= 32'b0;
                    PC <= 32'b0;
                    BD <= 1'b1;
                    ExcCode <= 5'b0;
                end
            else if (Req == 1'b1)
                begin
                    Instr <= 32'b0;
                    PC <= 32'h4180;
                    BD <= 1'b0;
                    ExcCode <= 5'b0;
                end
            else if (Eret_D == 1'b1)
                begin
                    Instr <= 32'b0;
                    PC <= Next_PC_F2;
                    BD <= 1'b0;
                    ExcCode <= 5'b0;
                end
            else if (ExcCode_F2 == AdEL)
                begin
                    Instr <= 32'b0;
                    PC <= PC_F2;
                    BD <= BD_F2;
                    ExcCode <= ExcCode_F2;
                end
            else if (EN_D == 1'b1)
                begin
                    Instr <= Instr_F2;
                    PC <= PC_F2;
                    BD <= BD_F2;
                    ExcCode <= ExcCode_F2;
                end
            else 
                begin
                    Instr <= Instr;
                    PC <= PC;
                    BD <= BD;
                    ExcCode <= ExcCode;
                end
        end
endmodule
