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
	output wire [31:0] m_data_wdata,//
	output wire [3:0] m_data_byteen,
	output wire [31:0] m_inst_addr,
    output wire [31:0] m_int_addr,//
    output wire [3:0] m_int_byteen,

	output wire w_grf_we,
	output wire [4:0] w_grf_addr,
	output wire [31:0] w_grf_wdata,
	output wire [31:0] w_inst_addr  
    );

    wire Timer0_IQR, Timer1_IQR, Timer0_WE, Timer1_WE;
    wire [5:0] HWInt;
    wire [31:0] Timer0_RD, Timer1_RD;
    wire [31:0] RD_CPU, Addr_CPU, WD_CPU;
    wire [3:0] ByteEn_CPU;
    wire [31:0] Addr_peri, WD_peri;
	 wire [31:2] Addr_Timer;

    assign m_data_addr = Addr_peri;
    assign m_data_wdata = WD_peri;
    assign m_int_addr = Addr_peri;
    assign HWInt = { {3{1'b0}}, interrupt, Timer1_IQR, Timer0_IQR };
    assign Addr_Timer = Addr_peri[31:2];

    CPU cpu(.clk(clk), 	.reset(reset), .HWInt(HWInt), .i_inst_rdata(i_inst_rdata), .m_data_rdata(RD_CPU), 
            .i_inst_addr(i_inst_addr), .m_data_addr(Addr_CPU), .m_data_wdata(WD_CPU), .m_data_byteen(ByteEn_CPU), .m_inst_addr(m_inst_addr), 
    .w_grf_we(w_grf_we), .w_grf_addr(w_grf_addr), .w_grf_wdata(w_grf_wdata), .w_inst_addr(w_inst_addr), .macroscopic_pc(macroscopic_pc));

    TC Timer0(.clk(clk), .reset(reset), .Addr(Addr_Timer), .WE(Timer0_WE), .Din(WD_peri),
              .Dout(Timer0_RD), .IRQ(Timer0_IQR));

    TC Timer1(.clk(clk), .reset(reset), .Addr(Addr_Timer), .WE(Timer1_WE), .Din(WD_peri),
              .Dout(Timer1_RD), .IRQ(Timer1_IQR));

    Bridge bridge(.Timer0_RD(Timer0_RD), .Timer1_RD(Timer1_RD), .DM_RD(m_data_rdata), .Addr_in(Addr_CPU), .WD_in(WD_CPU), .ByteEn(ByteEn_CPU),
                  .DM_WE(m_data_byteen), .Timer0_WE(Timer0_WE), .Timer1_WE(Timer1_WE), .Int_WE(m_int_byteen), .RD_out(RD_CPU), .Addr_out(Addr_peri), .WD_out(WD_peri)); 

endmodule
