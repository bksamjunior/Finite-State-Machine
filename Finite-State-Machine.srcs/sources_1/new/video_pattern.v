`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.10.2026 10:19:28
// Design Name: 
// Module Name: video_pattern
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


/* Ideas[For Burhan to apply]

We could use a register and an FSM here to monitor the transition of state from alive to death -> cell turn red (if cell was previous green, then it turn Red
if cells was previously red and the next update it is still dead, then it turn gray.
if cells value in the two dimensional array that keeps records of who is alive or dead is 1 then the cell is green otherwise the cell is red or grey.
*/
    
module video_pattern #(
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
    parameter V_bits = $clog2(V_TOT - 1),
   
    // 2. Logical Conway's Game of Life Grid Parameters
    parameter GRID_COLS    = 16,
    parameter GRID_ROWS    = 12,
    parameter CELL_SIZE    = 40, // 640 / 16 = 40 px wide, 480 / 12 = 40 px tall
    parameter BORDER_WIDTH = 1,  // 1 px grid border inside each cell
    
    parameter N_Col = $clog2(GRID_COLS),
    parameter N_Row = $clog2(GRID_ROWS),
    parameter N_Cell = $clog2(CELL_SIZE)
 ) 
 (
    output reg [7:0] oRed,
    output reg [7:0] oGreen,
    output reg [7:0] oBlue,
    input  wire       iClk, 
    input  wire       iRst,
    input  wire [H_bits-1 : 0] iCountH,
    input  wire [V_bits-1 : 0] iCountV,
    input wire [GRID_ROWS*GRID_COLS - 1 : 0] iGridState,   // if cell value is 1, the cell is alive. if 0, cell is dead
    output wire [N_Row-1:0] iSelectedRow,
    output wire [N_Col-1:0] iSelectedCol, // coordinate of the current selected cell by the cursor
    output wire       oActive
);
   
   // This is 1 when we are in an area where color can change and 0 when we are in the border
    reg Cell_Active_Area;
    
    // (col,row)
    wire[N_Col-1:0] col = iCountH/CELL_SIZE; // this is a number between 0 - 15
    wire[N_Row-1:0] row = iCountV/CELL_SIZE; //this is a number between 0 - 12
    
    // pixels inside a cell
    wire[N_Cell-1: 0] local_x = iCountH%CELL_SIZE; // this will be a number from 0 - 39
    wire[N_Cell-1:0] local_y = iCountV%CELL_SIZE; // this will be a number from 0 - 39
    
    
    
    always @(posedge iClk) 
    begin
    if (local_x == 0|| local_x == CELL_SIZE-1 ||local_y == 0||local_y == CELL_SIZE-1)
    begin 
    oRed <= 8'h50;
    oGreen <= 8'h50;
    oBlue <= 8'h50;
    Cell_Active_Area <= 1'b0; 
    end         // Lighter dark gray
    
    else if (iGridState[row * GRID_COLS + col] == 1) // Marking cell alive
    begin
    oRed <= 8'h00; 
    oGreen <= 8'hFF; 
    oBlue <= 8'h00;
    Cell_Active_Area <= 1'b1; 
    end              // Green
    
    else if (col == iSelectedCol && row == iSelectedRow) // Showing cell is selected
    begin
    oRed <= 8'h00; 
    oGreen <= 8'h00; 
    oBlue <= 8'hFF;
    Cell_Active_Area <= 1'b1; 
    end //Blue
    
    
    else
    begin 
    oRed <= 8'h24; 
    oGreen <= 8'h24; 
    oBlue <= 8'h24; 
    Cell_Active_Area <= 1'b1; 
    end         // dark gray
    
    end
    
    assign oActive = (iCountH < WIDTH && iCountV < HEIGHT) ? 1'b1 : 1'b0;

endmodule
