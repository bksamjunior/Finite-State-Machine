`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/18/2026 09:55:19 AM
// Design Name: 
// Module Name: timer_based_LED_toggling
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments: Instantiated gol_logic inside along with the timer for how long a generation lasts -Burhan
//Also 
// 
//////////////////////////////////////////////////////////////////////////////////


module FSM_screen #(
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
    parameter N_Cell = $clog2(CELL_SIZE),
    // Initial position of square
    parameter init_row = 0,
    parameter init_col = 0
) (
    input  wire iClk, iRst,
    input  wire iPushUp, iPushDown, iPushLeft, iPushRight,iSwitch1,iSwitch0,
    output reg  oLEDUp, oLEDDown, oLEDLeft, oLEDRight,
    // Flattened 12 x 16 = 192-bit grid state (easy to pass to video_pattern in a Block Design)
    // Its like stacking each row in a chain ....[31:16][15:0]
    output reg [GRID_ROWS*GRID_COLS - 1 : 0] oGridState,
    output reg [GRID_ROWS*GRID_COLS -1 :0] oPrevGridState,
    output wire [N_Row-1:0] oSelectedRow,
    output wire [N_Col-1:0] oSelectedCol
);
   
   // 0. State definition
   localparam sInit        =3'b000;
   localparam sIdle        =3'b001;
   localparam S1           =3'b010;
   localparam S2           =3'b011;
   localparam S3           =3'b100;
   localparam S4           =3'b101;
   localparam sToggle      =3'b110;
   localparam sAlive        =3'b111;
   
   
   
   reg[2:0] rFSM_current,wFSM_next;
   reg iEn;
   wire oMaxReached; // How long it takes for the LED to blink
   wire oMoveTick; // How fast the values of the coordinates of the block changes when the button is pressed
   
   // 1. State register
   // -with synchronous reset
   always @(posedge iClk)
   begin
     if (iRst == 1)
        rFSM_current <= sInit;
     else
        rFSM_current <= wFSM_next;
    end
    
   // 2. Next state logic
   //  - only defines the value of wFSM_next
   //  - in function of inputs and rFSM_current
   always @(*)
   begin
   case (rFSM_current)
   
   sInit:   wFSM_next = sIdle;
   
   sIdle:   if (iPushUp == 1)
                wFSM_next = S1; // S1 = move up
            else if (iPushDown == 1)
                wFSM_next = S2;  // S2 = move down
            else if (iPushRight == 1)
                wFSM_next = S3;  // S3 = move right
            else if (iPushLeft == 1)
                wFSM_next = S4; // S4 = move left
            else if (iSwitch1 == 1)
                wFSM_next = sAlive; // cell is markered alive
            else 
                wFSM_next = sIdle;
   S1:
        if (iPushUp == 1)
            wFSM_next = S1;
        else
            wFSM_next = sToggle;
   S2:
        if (iPushDown == 1)
            wFSM_next = S2;
        else
            wFSM_next = sToggle;
   S3:
        if (iPushRight == 1)
            wFSM_next = S3;
        else
            wFSM_next = sToggle;
   S4:
       if (iPushLeft == 1)
            wFSM_next = S4;
        else
            wFSM_next = sToggle;
   sAlive:
       if (iSwitch1 == 0)
            wFSM_next = sIdle; // We most go back to the Idle state before we can access other states from the Alive State
      else 
            wFSM_next = sAlive;
             
   sToggle: wFSM_next =sIdle;
   default: wFSM_next = sInit;   
  endcase
 end 
 
   // 3. Output & Timer logic
  // In this case, we need a register to keep track of the toggling
  
  // 3.1 Define the register
    reg  [N_Col-1:0]        r_Col_current,r_Col_next;
    reg  [N_Row-1:0]        r_Row_current,r_Row_next;
    
    reg  rToggle_current, wToggle_next;
  
  always @(posedge iClk)
  begin
    rToggle_current <= wToggle_next;
    r_Col_current <= r_Col_next;
    r_Row_current <= r_Row_next;
  end
  
  // 3.3 Initiating timer
  counter #(.CLK_FREQ(25000000))
  counter_inst(
  .iClk(iClk),
  .iEn(iEn), 
  .iRst(iRst),
  .oMaxReached(oMaxReached)
  );
  
  counter #(.CLK_FREQ(25000000))
  move_counter_inst(
  .iClk(iClk),
  .iEn(iEn), 
  .iRst(iRst),
  .oMaxReached(oMoveTick)
  );
  wire [GRID_ROWS*GRID_COLS -1 : 0] wNextGrid;
  wire oGolTick;
  reg rSwitch1_prev;
  
  //instantiated gol_logic
  
  gol_logic #(
                .GRID_COLS(GRID_COLS),
                .GRID_ROWS(GRID_ROWS)
) gol_inst ( .iGridState(oGridState),
            .oNextGridState(wNextGrid)
            );
  counter #(
       .CLK_FREQ(25000000),
       .LIMIT(25000000)
   ) gol_timer_inst (
       .iClk(iClk),
       .iEn(iSwitch0),
       .iRst(iRst),
       .oMaxReached(oGolTick)
   );
            
  
  
    // 3.2 Define the value of wToggle_next
  //  - in function of rFSM_current
  //    * when sInit, we reset the register
  //    * when sToggle, we toggle the register
  //    * when others, we keep the value in the register
  always @(*)
  begin
  wToggle_next = rToggle_current;
      iEn          = 1'b0;
    if (rFSM_current == sInit)begin
      wToggle_next = 1'b0;
      end
    else if (rFSM_current == sToggle)begin
      wToggle_next = 1'b0;
      end
    else if (rFSM_current != sIdle)
    begin
     iEn = 1'b1;
     if (oMaxReached == 1'b1)begin
        wToggle_next = ~rToggle_current;
        end
     end
  end
  
  // Output logic for individual LEDs and position of the square based on current state
  always @(*) begin 
      // Default all LEDs OFF and block at the center
      oLEDUp    = 1'b0;
      oLEDDown  = 1'b0;
      oLEDRight = 1'b0;
      oLEDLeft  = 1'b0;
      r_Row_next = r_Row_current;
      r_Col_next = r_Col_current;
      
 // The value of the LED changes every seconds but that of the position changes every posedge of the clock
      case (rFSM_current)
         S1:     begin 
                  oLEDUp    = rToggle_current; 
                  if (oMoveTick == 1'b1) begin
                  if (r_Row_current < 1) r_Row_next = 0;
                  else r_Row_next = r_Row_current - 1;
                  end
                 end 
         S2:      begin
                  oLEDDown  = rToggle_current;
                    // Making sure the box can note go out of bounds vertically
                     if (oMoveTick == 1'b1) begin
                     if ((r_Row_current + 1) > GRID_ROWS-1) r_Row_next = GRID_ROWS - 1;
                     else r_Row_next = r_Row_current + 1;
                     end 
                  
                  end
         S3:      begin 
                  oLEDRight = rToggle_current;
                     // Making sure the box can note go out of bounds horizontally
                     if (oMoveTick == 1'b1) begin
                     if ((r_Col_current + 1) > GRID_COLS-1) r_Col_next = GRID_COLS - 1;
                     else r_Col_next = r_Col_current + 1;
                     end
                  end
                  
         S4:      begin
                  oLEDLeft  = rToggle_current;
                  if (oMoveTick == 1'b1) begin 
                  if (r_Col_current < 1) r_Col_next = 0;
                  else r_Col_next = r_Col_current - 1;
                  end
                  end
         sInit:   begin 
                  r_Col_next = init_col;
                  r_Row_next = init_row;
                  oLEDUp    = 1'b0;    
                  oLEDDown  = 1'b0;
                  oLEDRight = 1'b0;
                  oLEDLeft  = 1'b0;
                  end
               
         // For all other state current position is equally to what it was before it handle by register logiv at 3.1
         default: begin
                     oLEDUp    = 1'b0;    
                     oLEDDown  = 1'b0;
                     oLEDRight = 1'b0;
                     oLEDLeft  = 1'b0;
                  end
      endcase
   end
   
   
   
   always @(posedge iClk) begin
   //when reset is actice, wipes both the current and prev grids to 0 
       if (iRst) begin
           oGridState     <= {GRID_ROWS*GRID_COLS{1'b0}};
           oPrevGridState <= {GRID_ROWS*GRID_COLS{1'b0}};
           rSwitch1_prev  <= 1'b0;
           
           //on a normal, non-reset clock cycle, it saves the current state of iSwitch1 into rSwitch1_prev
       end else begin
           rSwitch1_prev <= iSwitch1;
           //this checks if the run mode is enabled
           if (iSwitch0 == 1'b1) begin
           //after run mode is available, checks oGolTick, which is just a 0.5sec timer
           //non blocking assignment used so both happen at the same time   
               if (oGolTick) begin
                   oPrevGridState <= oGridState;
                   oGridState     <= wNextGrid;
               end
           end else begin
               //starts edit mode and lets u turn indiviudal cells alive or dead
               if (iSwitch1 == 1'b1 && rSwitch1_prev == 1'b0) begin
                   oGridState[r_Row_current * GRID_COLS + r_Col_current] <= ~oGridState[r_Row_current * GRID_COLS + r_Col_current];
               end
               else 
               oGridState[r_Row_current * GRID_COLS + r_Col_current] <= oGridState[r_Row_current * GRID_COLS + r_Col_current];
           end
       end
   end
   //Wiring the current state to the output
   assign oSelectedRow = r_Row_current;
   assign oSelectedCol = r_Col_current;
endmodule
