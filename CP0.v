`timescale 1ns / 1ps
`default_nettype none

`define SR 12
`define Cause 13
`define EPC 14

`define IM SR[15:10]
`define EXL SR[1]
`define IE SR[0]
`define BD Cause[31]
`define IP Cause[15:10]
`define ExcCode Cause[6:2]
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    17:28:17 11/27/2024 
// Design Name: 
// Module Name:    CP0 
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
module CP0(
    input wire clk,
    input wire reset,
    input wire WE,
    input wire BD_in,
    input wire EXL_Clr,
    input wire [4:0] CP0_WAddr,
    input wire [4:0] CP0_RAddr,
    input wire [4:0] ExcCode_in,
    input wire [5:0] HWInt,
    input wire [31:0] CP0_WD,
    input wire [31:0] VPC,
    
    output wire Req,
    output wire [31:0] EPC_out,
    output wire [31:0] CP0_RD
    );

    integer i = 0;
    wire IntReq, ExcReq;
    reg [31:0] SR = 32'b0; 
    reg [31:0] Cause = 32'b0; 
    reg [31:0] EPC = 32'b0;

    //  EPC out
    assign EPC_out = { EPC[31:2], 2'b0 };

    // Exception signal 
    assign IntReq = ( (|(`IM & HWInt)) & (!`EXL) & `IE );
    assign ExcReq = ( (|ExcCode_in) & (!`EXL) );
    assign Req = IntReq | ExcReq;

    //read register
    assign CP0_RD = (CP0_RAddr == `SR) ? SR :
                    (CP0_RAddr == `Cause) ? Cause :
                    (CP0_RAddr == `EPC) ? EPC : 32'b0;

    // write register 
    always @(posedge clk)
        begin
            if (reset == 1'b1)
                begin
                    SR <= 32'b0;
                    Cause <= 32'b0;
                    EPC <= 32'b0;
                end
            else if (Req == 1'b1)
                begin
                    `IP <= HWInt;
                    `EXL <= 1'b1;
                    `BD <= BD_in;
                    if (ExcReq == 1'b1 && IntReq != 1'b1)
                        begin
                            `ExcCode <= ExcCode_in;
                        end
                    else 
                        begin
                            `ExcCode <= 5'b0;
                        end
                    if (BD_in == 1'b1)
                        begin
                            EPC <= VPC - 32'd4;
                        end
                    else 
                        begin
                            EPC <= VPC;
                        end
                end
            else if (EXL_Clr == 1'b1)
                begin
                    `IP <= HWInt;
                    `EXL <= 1'b0;
                end
            else if (WE == 1'b1 )
                begin
                    `IP <= HWInt;
                    case (CP0_WAddr)
                        `SR: 
                            begin
                                SR <= CP0_WD;
                            end
                        `EPC: 
                            begin
                                EPC <= CP0_WD;
                            end
                        default 
                            begin
                                SR <= SR;
                                EPC <= EPC;
                            end
                    endcase
                end
            else 
                begin
                    `IP <= HWInt;
                    SR <= SR;
                    EPC <= EPC;
                end
        end

endmodule
