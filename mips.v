`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    21:23:24 11/27/2024 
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
	input wire reset,
    input wire interrupt,

	input wire [31:0] i_inst_rdata,
	input wire [31:0] m_data_rdata,

    output wire [31:0] macroscopic_pc,

	output wire [31:0] i_inst_addr,
	output wire [31:0] m_data_addr,
	output wire [31:0] m_data_wdata,
	output wire [3:0] m_data_byteen,
	output wire [31:0] m_inst_addr,
    output wire [31:0] m_int_addr,
    output wire [3:0] m_int_byteen,

	output wire w_grf_we,
	output wire [4:0] w_grf_addr,
	output wire [31:0] w_grf_wdata,
	output wire [31:0] w_inst_addr  
    );


    CPU cpu(.clk(clk), 	.reset(reset), .i_inst_rdata(i_inst_rdata), .m_data_rdata(m_data_rdata), 
            .i_inst_addr(i_inst_addr), .m_data_addr(m_data_addr), .m_data_wdata(m_data_wdata), .m_data_byteen(m_data_byteen), .m_inst_addr(m_inst_addr), 
    .w_grf_we(w_grf_we), .w_grf_addr(w_grf_addr), .w_grf_wdata(w_grf_wdata), .w_inst_addr(w_inst_addr));

    TC Timer0(.clk(clk), .reset(reset), .Addr(), .WE(), .Din(),
              .Dout(), .IRQ());

    TC Timer1(.clk(clk), .reset(reset), .Addr(), .WE(), .Din(),
              .Dout(), .IRQ());

    Bridge bridge(.Timer0_RD(), .Timer1_RD(), .DM_RD(), .Addr_in(), .WD_in(), .ByteEn(),
                  .DM_WE(), .Timer0_WE(), .Timer1_WE(), .Int_WE(), .RD(), .Addr_out(), .WD_out(), .ByteEn_int());

endmodule
