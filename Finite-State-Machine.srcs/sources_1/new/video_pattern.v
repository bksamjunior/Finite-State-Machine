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
    input wire [GRID_ROWS*GRID_COLS - 1 : 0] iPrevGridState,
    input wire [N_Row-1:0] iSelectedRow,
    input wire [N_Col-1:0] iSelectedCol, // coordinate of the current selected cell by the cursor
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
    
    //checks if the current pixel is on the outer border for our current  40x40 pixel cell
    wire is_border = (local_x == 0 || local_x == CELL_SIZE-1 || local_y == 0 || local_y == CELL_SIZE-1);
    //checks if the VGA beam is inside the cell and if the pixel is within 4 pixels of the cells right left top bottom edge
    wire is_cursor = (col == iSelectedCol && row == iSelectedRow) &&
                     (local_x < 4 || local_x >= CELL_SIZE-4 || local_y < 4 || local_y >= CELL_SIZE-4);
    //checks if czll is alive(1) or dead(0) from the 1D index
    wire is_alive  = iGridState[row * GRID_COLS + col];
    //does the same thing as above bur for previous generation
    wire was_alive = iPrevGridState[row * GRID_COLS + col];

    always @(posedge iClk) begin
        if (is_border) begin
            // fraws the pixel grid lines in gray and marks the cell active area sa 0 sicne we are on a border
            oRed <= 8'h50; oGreen <= 8'h50; oBlue <= 8'h50;
            Cell_Active_Area <= 1'b0;
            //draws the cursor box in bright blue
        end else if (is_cursor) begin
            oRed <= 8'h00; oGreen <= 8'h00; oBlue <= 8'hFF;
            Cell_Active_Area <= 1'b1;
        end else if (is_alive) begin
            // Alive cell is green
            oRed <= 8'h00; oGreen <= 8'hFF; oBlue <= 8'h00;
            Cell_Active_Area <= 1'b1;
        end else if (was_alive) begin
            // A cell that just died is red( changed from 1 to 0)
            oRed <= 8'hFF; oGreen <= 8'h00; oBlue <= 8'h00;
            Cell_Active_Area <= 1'b1;
        end else begin
            // a cell that is dead and was dead previous generation remains grey
            oRed <= 8'h24; oGreen <= 8'h24; oBlue <= 8'h24;
            Cell_Active_Area <= 1'b1;
        end
    end
    
    assign oActive = (iCountH < WIDTH && iCountV < HEIGHT) ? 1'b1 : 1'b0;

endmodule
