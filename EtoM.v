`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    17:38:08 11/05/2024 
// Design Name: 
// Module Name:    EtoM 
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
module EtoM(
    input wire clk,
    input wire reset,
    input wire Req,
    input wire BHExt_E2,  
    input wire Byte_E2,    
    input wire Half_E2,
    input wire RaLink_E2,  
    input wire MemtoReg_E2, 
    input wire RegWrite_E2, 
    input wire MemWrite_E2, 
    input wire Mfhl_E2, 
    input wire CP0Write_E2,
    input wire CP0toReg_E2,
    input wire Eret_E2,
    input wire [31:0] ALUOut_E2,  
    input wire [31:0] MemData_E2, 
    input wire [4:0] WriteReg_E2,
    input wire [31:0] PC_E2,
    input wire [31:0] PC_plus_8_E2,
    input wire [31:0] RegData_E2, 
    input wire [6:2] ExcCode_E2,
    input wire BD_E2,
    input wire [4:0] CP0tarReg_E2, 

    output wire BHExt_M1,   
    output wire Byte_M1,    
    output wire Half_M1,
    output wire RaLink_M1,  
    output wire MemtoReg_M1, 
    output wire RegWrite_M1, 
    output wire MemWrite_M1, 
    output wire Mfhl_M1, 
    output wire CP0Write_M1,
    output wire CP0toReg_M1,
    output wire Eret_M1,
    output wire [31:0] ALUOut_M1,  
    output wire [31:0] MemData_M1,  
    output wire [4:0] WriteReg_M1,
    output wire [31:0] PC_M1,
    output wire [31:0] PC_plus_8_M1,
    output wire [31:0] RegData_M1,
    output wire [6:2] ExcCode_M1,
    output wire BD_M1,
    output wire [4:0] CP0tarReg_M1
    );

    reg BHExt;
    reg Byte;
    reg Half;
    reg RaLink;
    reg MemtoReg;
    reg RegWrite;
    reg MemWrite;
    reg Mfhl;
    reg CP0Write;
    reg CP0toReg;
    reg Eret;
    reg [31:0] ALUOut;
    reg [31:0] MemData; 
    reg [4:0] WriteReg;
    reg [31:0] PC;
    reg [31:0] PC_plus_8;
    reg [31:0] RegData;
    reg [6:2] ExcCode;
    reg BD;
    reg [4:0] CP0tarReg;

    assign BHExt_M1 = BHExt; 
    assign Byte_M1 = Byte; 
    assign Half_M1 = Half;
    assign RaLink_M1 = RaLink;   
    assign MemtoReg_M1 =  MemtoReg;
    assign RegWrite_M1 =  RegWrite;
    assign MemWrite_M1 =  MemWrite;
    assign Mfhl_M1 = Mfhl;
    assign CP0Write_M1 = CP0Write;
    assign CP0toReg_M1 = CP0toReg;
    assign Eret_M1 = Eret;
    assign ALUOut_M1 = ALUOut; 
    assign MemData_M1 = MemData; 
    assign WriteReg_M1 = WriteReg;
    assign PC_M1 = PC;
    assign PC_plus_8_M1 = PC_plus_8;
    assign RegData_M1 = RegData;
    assign ExcCode_M1 = ExcCode;
    assign BD_M1 = BD;
    assign CP0tarReg_M1 = CP0tarReg;

    always @(posedge clk) 
        begin
            if (reset == 1'b1)
                begin
                    BHExt <= 1'b0;
                    Byte <= 1'b0;
                    Half <= 1'b0;
                    RaLink <= 1'b0;
                    MemtoReg <= 1'b0;
                    RegWrite <= 1'b0;
                    MemWrite <= 1'b0;
                    Mfhl <= 1'b0;
                    CP0Write <= 1'b0;
                    CP0toReg <= 1'b0;
                    Eret <= 1'b0;
                    ALUOut <= 32'b0;
                    MemData <= 32'b0; 
                    WriteReg <= 5'b0;
                    PC <= 32'b0;
                    PC_plus_8 <= 32'b0;
                    RegData <= 32'b0;
                    ExcCode <= 5'b0;
                    BD <= 1'b0;
                    CP0tarReg <= 5'b0;
                end
            else if (Req == 1'b1)
                begin
                    BHExt <= 1'b0;
                    Byte <= 1'b0;
                    Half <= 1'b0;
                    RaLink <= 1'b0;
                    MemtoReg <= 1'b0;
                    RegWrite <= 1'b0;
                    MemWrite <= 1'b0;
                    Mfhl <= 1'b0;
                    CP0Write <= 1'b0;
                    CP0toReg <= 1'b0;
                    Eret <= 1'b0;
                    ALUOut <= 32'b0;
                    MemData <= 32'b0; 
                    WriteReg <= 5'b0;
                    PC <= 32'h4180;
                    PC_plus_8 <= 32'b0;
                    RegData <= 32'b0;
                    ExcCode <= 5'b0;
                    BD <= 1'b0;
                    CP0tarReg <= 5'b0;
                end
            else 
                begin
                    BHExt <= BHExt_E2;
                    Byte <= Byte_E2;
                    Half <= Half_E2;
                    RaLink <= RaLink_E2;
                    MemtoReg <= MemtoReg_E2;
                    RegWrite <= RegWrite_E2;
                    MemWrite <= MemWrite_E2;
                    Mfhl <= Mfhl_E2;
                    CP0Write <= CP0Write_E2;
                    CP0toReg <= CP0toReg_E2;
                    Eret <= Eret_E2;
                    ALUOut <= ALUOut_E2;
                    MemData <= MemData_E2; 
                    WriteReg <= WriteReg_E2;
                    PC <= PC_E2;
                    PC_plus_8 <= PC_plus_8_E2;
                    RegData <= RegData_E2;
                    ExcCode <= ExcCode_E2;
                    BD <= BD_E2;
                    CP0tarReg <= CP0tarReg_E2;
                end
        end

endmodule
