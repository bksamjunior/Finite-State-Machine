`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Burhan
// 
// Create Date: 12/13/2026 03:22:01 PM
// Design Name: 
// Module Name: gol_logic
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments: Edited the code, original code treated borders as a dead zone where cells would die after touching
// 
//////////////////////////////////////////////////////////////////////////////////


module gol_logic#(  
    parameter GRID_COLS = 16,
    parameter GRID_ROWS = 12
)(
    //Takes the grid into a list, every bit is a cell
    input wire [GRID_ROWS * GRID_COLS-1 : 0] iGridState,
    //outputs the next generation calculated grid
    output reg [GRID_ROWS * GRID_COLS-1 : 0] oNextGridState
 );
    //declares two loop counters, r for row and c for column
    integer r, c;
    //temporary variables that hold the coordinnates of rows and columns around the cell
    integer r_up, r_down, c_left, c_right;
    //4 bit temporary variable to keep track of the 8 neighbors of the cell
    reg [3:0] neighbors;
    reg current_alive;
    
    always@(*) begin
    //sets every bit of oNextGridState to 0 before the loops run, it ensures theres no latches
    oNextGridState = {GRID_ROWS*GRID_COLS{1'b0}};
        //goes through every row 
        for( r = 0; r < GRID_ROWS; r=r+1) begin
        //goes through every column in a row
            for (c=0; c< GRID_COLS; c=c+1) begin
            //checks the row above r, if its the top row, it goes to the bottom row and continues
                r_up = ( r==0) ? GRID_ROWS -1 : r-1;
            //same as the r_up except it goes to the top if cell is at the bototmmost row
                r_down = ( r==GRID_ROWS-1) ? 0 : r+1;
            //same as the rows except if its at left, it goes to the rightmost column
                c_left = (c==0) ? GRID_COLS -1 : c-1;
            //same thing but if its at right it goes left yap yap    
                c_right = ( c== GRID_COLS -1 ? 0 : c+1);
                
    //now we count the neighbors :3
    //row*GRID_COLS skips the previous rows and +c takes to the column, eg for a cell at (2,5), the bit index is 2*16 + 5 = 37 
    //it just adds all the bits which makes the arthmetic for the logic easier, 3 neighbors alive would mean neighbors= 1+0+1+0+0.... = 3      
                neighbors= iGridState[r_up * GRID_COLS + c_left]+
                           iGridState[r_up * GRID_COLS + c]+
                           iGridState[r_up * GRID_COLS + c_right]+
                           iGridState[r * GRID_COLS + c_left]+
                           iGridState[r * GRID_COLS + c_right]+
                           iGridState[r_down * GRID_COLS + c_left]+
                           iGridState[r_down* GRID_COLS + c]+
                           iGridState[r_down* GRID_COLS + c_right];
                 //this one just reads the cuurent state of the cell at ( r,c)          
                 current_alive= iGridState[r*GRID_COLS+c]; 
                 
                 //then we apply the rules for the logic
                 
                 
                 //this checks if the current cell is alive
                 if(current_alive) begin
                    // if 2 or 3 neighbors are alive, the current cell survives(1) otherwise dies(0)
                    if (neighbors == 4'd2 || neighbors == 4'd3)
                        oNextGridState[r*GRID_COLS + c] = 1'b1;
                    else
                        oNextGridState[r*GRID_COLS + c] = 1'b0;
                    end
                  else begin 
                    if( neighbors == 4'd3)
                        oNextGridState[r*GRID_COLS + c] = 1'b1;
                    else   
                        oNextGridState[r*GRID_COLS + c] = 1'b0;
                  end
            end      
        end            
    end                
                      
        
endmodule
