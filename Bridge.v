`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    22:29:07 11/27/2024 
// Design Name: 
// Module Name:    Bridge 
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
module Bridge(
    input wire [31:0] Timer0_RD,
    input wire [31:0] Timer1_RD,
    input wire [31:0] DM_RD,
    input wire [31:0] Addr_in,
    input wire [31:0] WD_in,
    input wire [3:0] ByteEn,
    
    output wire DM_WE,
    output wire Timer0_WE,
    output wire Timer1_WE,
    output wire Int_WE,
    output wire [31:0] RD,
    output wire [31:0] Addr_out,
    output wire [31:0] WD_out,
    output wire [3:0] ByteEn_int
    );

    assign Addr_out = Addr_in;
    assign ByteEn_int = ByteEn;
    assign WD_out = WD_in;

    assign DM_WE = (Addr_in >= 32'h0 && Addr_in <= 32'h2fff) && (|ByteEn);
    assign Timer0_WE = (Addr_in >= 32'h7f00 && Addr_in <= 32'h7f07) && (&ByteEn);
    assign Timer1_WE = (Addr_in >= 32'h7f10 && Addr_in <= 32'h7f17) && (&ByteEn);
    assign Int_WE = (Addr_in >= 32'h7f20 && Addr_in <= 32'h7f23) && (|ByteEn);

    assign RD = (Addr_in >= 32'h0 && Addr_in <= 32'h2fff) ? DM_RD :
                (Addr_in >= 32'h7f00 && Addr_in <= 32'h7f0b) ? Timer0_RD :
                (Addr_in >= 32'h7f10 && Addr_in <= 32'h7f1b) ? Timer1_RD : 32'b0;
endmodule
