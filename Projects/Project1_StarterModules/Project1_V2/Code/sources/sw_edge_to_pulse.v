`timescale 1ns / 1ps
/* ** sw_edge_to_pulse (3 DFF version) **
   Converts a level-based pushbutton input into a one-clock-cycle pulse.
   Synchronizes asynchronous input through three flip-flops.
   Generates a pulse when a rising edge is detected.
   
   Inputs:
     clk   - clock (use clk_25khz from divider)
     nrst  - active-low async reset
     sw_in - raw pushbutton or switch signal

   Output:
     pulse_out - one-cycle pulse on rising edge of sw_in
*/
module sw_edge_to_pulse(
    input  wire clk,
    input  wire nrst,
    input  wire sw_in,
    output reg  pulse_out
);

    reg sync0, sync1, sync2;

    always @(negedge clk or negedge nrst) begin
        if (!nrst) begin
            sync0     <= 1'b0;
            sync1     <= 1'b0;
            sync2     <= 1'b0;
            pulse_out <= 1'b0;
        end else begin
            sync0 <= sw_in;          // First FF samples async input
            sync1 <= sync0;          // Second FF
            sync2 <= sync1;          // Third FF
            pulse_out <= sync1 ^ sync2; // Pulse when sync1 != sync2 (rising edge detection)
        end
    end

endmodule
