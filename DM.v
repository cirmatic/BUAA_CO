`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    09:29:49 10/30/2024 
// Design Name: 
// Module Name:    DM 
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
module DM(
	input wire clk,
	input wire reset, 
	input wire DMReq,

	input wire [31:0] A,
	input wire [31:0] WD,
	input wire Byte,  // judge use LS or not
	input wire Half,
	input wire BHExt,
	input wire WE,
	input wire [31:0] m_data_rdata,

	output reg [31:0] m_data_wdata, 
	output reg [3:0] m_data_byteen,
	output reg [31:0] RD
    );
	 
	 integer i;
	 parameter WordEn = 4'b1111;

	 wire [31:0] RData;
     wire [31:0] newWD;
	 wire [3:0] ByteEn;
	 wire [31:0] WData;

	 LS_Control ls_control(.A(A), .temp_RD(m_data_rdata), .Byte(Byte), .Half(Half), .BHExt(BHExt), .WD(WD), 
			.RData(RData), .newWD(WData), .ByteEn(ByteEn));
	
	 // cal write data
	 always @(*)
		begin
			if (reset == 1'b1)
			    begin
					m_data_byteen = WordEn;
					m_data_wdata = 32'b0;
				end
			else if (WE == 1'b1 && !DMReq)
				begin
					if (Byte == 1'b1 || Half == 1'b1)
						begin
							m_data_byteen = ByteEn;
						    m_data_wdata = WData;
						end
					else 
						begin
						    m_data_byteen = WordEn;
							m_data_wdata = WD;
						end
				end
			else 
				begin
					m_data_wdata = 32'b0;
				    m_data_byteen = 4'b0;
				end
		end
	
	// process read data
	always @(*)
		begin
			if (Byte == 1'b1 || Half == 1'b1)
			    begin
					RD = RData;
				end
			else 
				begin
					RD = m_data_rdata;
				end
		end


endmodule


module LS_Control(
	input wire [31:0] A,
	input wire [31:0] temp_RD,
	input wire [31:0] WD,
	input wire BHExt,
	input wire Byte, 
	input wire Half,

	output reg [31:0] newWD,
	output reg [31:0] RData,
	output reg [3:0] ByteEn
	);

	reg [7:0] byte_data;
	reg [15:0] half_data;
	
	// readByte or readHalf
	always @(*)
		begin
			if (Byte == 1'b1)
			    begin
					half_data = 16'b0;
					if (A[1:0] == 2'b0)
						begin
							byte_data = temp_RD[7:0];
						end
					else if (A[1:0] == 2'b1)
						begin
							byte_data = temp_RD[15:8];
						end
					else if (A[1:0] == 2'b10)
						begin
							byte_data = temp_RD[23:16];
						end
					else if (A[1:0] == 2'b11)
						begin
							byte_data = temp_RD[31:24];
						end
					else 
						begin
							byte_data = temp_RD[7:0];
						end
				end
			else if (Half == 1'b1)
			    begin
					byte_data = 8'b0;
					if (A[1] == 1'b0)
					    begin
							half_data = temp_RD[15:0];
						end
					else if (A[1] == 1'b1)
						begin
							half_data = temp_RD[31:16];
						end
					else 
						begin
							half_data = temp_RD[15:0];
						end
				end
			else 
			    begin
					byte_data = 8'b0;
					half_data = 16'b0;
				end
		end
		
	// Byte Extend readData
	always @(*)
		begin
			if (Byte == 1'b1)
			    begin
					if (BHExt == 1'b1)
						begin
							RData = { {24{byte_data[7]}}, byte_data };
						end
					else if (BHExt == 1'b0)
						begin
							RData = { {24{1'b0}}, byte_data };
						end
					else 
						begin
							RData = { {24{1'b0}}, byte_data };
						end
				end
			else if (Half == 1'b1)
				begin
					if (BHExt == 1'b1)
					    begin
							RData = { {16{half_data[15]}}, half_data};
						end
					else if (BHExt == 1'b0)
						begin
							RData = { {16{1'b0}}, half_data};
						end
					else 
						begin
							RData = { {16{1'b0}}, half_data};
						end
				end
			else 
				begin
					RData = temp_RD;
				end
		end

	// cal newWD
	always @(*)
		begin
			if (Byte == 1'b1)
			    begin
					if (A[1:0] == 2'b0)
						begin
							newWD = { {24{1'b0}}, WD[7:0] };
							ByteEn = 4'b0001;
						end
					else if (A[1:0] == 2'b1)
						begin
							newWD = { {16{1'b0}}, WD[7:0], {8{1'b0}} };
							ByteEn = 4'b0010;
						end
					else if (A[1:0] == 2'b10)
						begin
							newWD = { {8{1'b0}}, WD[7:0], {16{1'b0}} };
							ByteEn = 4'b0100;
						end
					else if (A[1:0] == 2'b11)
						begin
							newWD = { WD[7:0], {24{1'b0}} };
							ByteEn = 4'b1000;
						end
					else
						begin
							newWD = WD;
							ByteEn = 4'b1111;
						end
				end
			else if (Half == 1'b1)
				begin
					if (A[1] == 1'b0)
					    begin
							newWD = { {16{1'b0}}, WD[15:0] };
							ByteEn = 4'b0011;
						end
					else if (A[1] == 1'b1)
						begin
							newWD = { WD[15:0], {16{1'b0}} };
							ByteEn = 4'b1100;
						end
					else 
						begin
							newWD = WD;
							ByteEn = 4'b1111;
						end
				end
			else 
				begin
					newWD = WD;
					ByteEn = 4'b1111;
				end
		end
	
endmodule 

