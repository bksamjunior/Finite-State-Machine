`timescale 1ns / 1ps

module counter #(
    parameter CLK_FREQ = 50000000, // Default 50 MHz system clock
    parameter LIMIT = CLK_FREQ,    // Number of cycles in 1 second
    parameter N = $clog2(LIMIT)    // Automatically calculates required bit-width
)(
    input  wire         iClk,
    input  wire         iRst,
    input  wire         iEn,
    output reg  [N-1:0] oQ,
    output reg          oMaxReached
);

    always @(posedge iClk) begin
        if (iRst) begin
            oQ          <= 0;
            oMaxReached <= 1'b0;
        end 
        else if (iEn) begin
            if (oQ == LIMIT - 1) begin
                oQ          <= 0;
                oMaxReached <= 1'b1; // Pulses high for one cycle when 1 second elapses
            end else begin
                oQ          <= oQ + 1;
                oMaxReached <= 1'b0;
            end
        end 
        else begin
            oMaxReached <= 1'b0;
        end
    end

endmodule
