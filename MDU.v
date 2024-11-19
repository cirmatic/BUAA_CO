`timescale 1ns / 1ps
`default_nettype none
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    15:17:16 11/14/2024 
// Design Name: 
// Module Name:    MDUnit 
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
module MDU(
    input wire clk,
    input wire reset,

    input wire [31:0] A,
    input wire [31:0] B,
    input wire [3:0] MD_Op,
    input wire start,
    
    output reg [31:0] HiLo,
    output wire Busy
    );

    parameter max_mult = 4'b0101;
    parameter max_div  = 4'b1010;

    parameter mult = 4'b0001;	
    parameter multu = 4'b0010;
    parameter div  = 4'b0011;
    parameter divu = 4'b0100;
    parameter mfhi = 4'b0101;
    parameter mflo = 4'b0110;
    parameter mthi = 4'b0111;
    parameter mtlo = 4'b1000;

    reg busy;
    reg opType; // 0 is mul, 1 is div
    reg [3:0] cnt;

    reg [31:0] HI;
    reg [31:0] LO;

    reg [31:0] temp_hi;
    reg [31:0] temp_lo;

    assign Busy = busy;

    // MUX HiLo
    always @(*) 
        begin
           if (start == 1'b0 && busy == 1'b0) 
               begin
                    case (MD_Op)
                        mfhi:
                            begin
                                HiLo = HI;
                            end
                        mflo:
                            begin
                                HiLo = LO;
                            end
                        default 
                            begin
                                HiLo = HiLo; 
                            end
                    endcase
               end
            else 
                begin
                    HiLo = HI; 
                end
        end

    // cal control signal
    always @(posedge clk) 
        begin
            if (reset == 1'b1)
                begin
                    busy <= 1'b0;
                    opType <= 1'b0;
                    cnt <= 4'b0;
                end
            else if (start == 1'b1)
                begin
                    if (MD_Op == mult || MD_Op == multu)
                        begin
                            opType <= 1'b0;
                        end
                    else if (MD_Op == div || MD_Op == divu)
                        begin
                            opType <= 1'b1;
                        end
                    else 
                        begin
                            opType <= 1'b0;
                        end
                    busy <= 1'b1;
                    cnt <= 4'b1;
                end
            else if (start == 1'b0 && busy == 1'b1)
                begin
                    if ((opType == 1'b0 && cnt == max_mult) || (opType == 1'b1 && cnt == max_div))
                        begin
                            cnt <= 4'b0;
                            busy <= 1'b0;
                            opType <= 1'b0;
                        end
                    else 
                        begin
                            cnt <= cnt + 4'b1;
                        end
                end
            else 
                begin
                    busy <= 1'b0;
                    opType <= 1'b0;
                    cnt <= 4'b0;
                end
        end

    // cal result
    always @(posedge clk) 
        begin
            if (reset == 1'b1)
                begin
                    temp_hi <= 32'b0;
                    temp_lo <= 32'b0;
                    HiLo <= 32'b0;
                    HI <= 32'b0;
                    LO <= 32'b0;
                end
            else if (start == 1'b1)
                begin
                     case (MD_Op)
                        mult:
                            begin
                                {temp_hi, temp_lo} <= $signed(A) * $signed(B);
                            end
                        multu:
                            begin
                                {temp_hi, temp_lo} <= A * B;
                            end
                        div:
                            begin
                                {temp_hi, temp_lo} <= {($signed(A) % $signed(B)), ($signed(A) / $signed(B))};
                            end
                        divu:
                            begin
                                {temp_hi, temp_lo} <= {(A % B), (A / B)};
                            end
                        default 
                            begin
                                temp_hi <= temp_hi;
                                temp_lo <= temp_lo;
                            end
                     endcase 
                end
            else if (busy == 1'b0)
                begin
                    case (MD_Op)
                        mult:
                            begin
                                {temp_hi, temp_lo} <= $signed(A) * $signed(B);
                            end
                        multu:
                            begin
                                {temp_hi, temp_lo} <= A * B;
                            end
                        div:
                            begin
                                {temp_hi, temp_lo} <= {($signed(A) % $signed(B)), ($signed(A) / $signed(B))};
                            end
                        divu:
                            begin
                                {temp_hi, temp_lo} <= {(A % B), (A / B)};
                            end
                        mthi:
                            begin
                                HI <= A;
                            end
                        mtlo:
                            begin
                                LO <= A;
                            end
                        default
                            begin
                                temp_hi <= temp_hi;
                                temp_lo <= temp_lo;
                                HI <= HI;
                                LO <= LO;
                            end
                    endcase
                end
            else 
                begin
                    if ((opType == 1'b0 && cnt == max_mult) || (opType == 1'b1 && cnt == max_div))
                        begin
                            HI <= temp_hi;
                            LO <= temp_lo;
                        end
                    else 
                        begin
                            HI <= HI;
                            LO <= LO;
                        end
                end
        end
endmodule
