`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.10.2026 08:46:59
// Design Name: 
// Module Name: video_timings
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module video_timings #(
    parameter WIDTH = 640,
    parameter H_FP = 16,
    parameter H_PW = 96,
    parameter H_BP = 48,
    parameter H_TOT = WIDTH + H_FP + H_PW + H_BP,
    parameter H_bits = $clog2(H_TOT - 1),
    
    
    parameter HEIGHT = 480,
    parameter V_FP = 10,
    parameter V_PW = 2,
    parameter V_BP = 33,
    parameter V_TOT = HEIGHT + V_FP + V_PW + V_BP,
    parameter V_bits = $clog2(V_TOT - 1)    
    )
    (
     input wire iClk, iRst,
     output wire [H_bits -1: 0] oCountH,
     output wire [V_bits -1: 0] oCountV,
     output wire oHS, oVS  
    );
    
    counter# (.LIMIT(H_TOT))
    counter_horizontal(
     .iClk(iClk), .iRst(iRst), .iEn(1'b1), .oQ(oCountH)
     );
    
      assign oHS = ((oCountH >= WIDTH + H_FP) && (oCountH < WIDTH + H_FP + H_PW))? 1'b0 : 1'b1;
     
        
    counter# (.LIMIT(V_TOT))
    counter_vertical(
     .iClk(iClk), .iRst(iRst), .iEn(oCountH == H_TOT - 1), .oQ(oCountV)
     );
     
     assign oVS = ((oCountV >= HEIGHT + V_FP) && (oCountV < HEIGHT + V_FP + V_PW))? 1'b0 : 1'b1;
  

endmodule
