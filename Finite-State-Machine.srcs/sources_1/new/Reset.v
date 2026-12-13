`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 02:05:02 PM
// Design Name: 
// Module Name: Reset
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


module Reset(
    input  wire iPushLeft,
    input  wire iPushRight,
    output wire oRst
);
    assign oRst = (iPushLeft == 1'b1 && iPushRight == 1'b1) ? 1'b1 : 1'b0;
endmodule
