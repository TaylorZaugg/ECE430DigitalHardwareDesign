`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// 
// Engineer: Nader Rafla
// 
// Create Date: 10/08/2025 10:28:17 AM
// Design Name: Frequency divider with one-pulse output
// Module Name: Freq_Div_One_Pulse
// 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
/* a simple Verilog module that implements a frequency divider which produces
   one pulse after counting a specified number of input clock cycles. 
   This is useful for generating slower clocks or timed pulses based on a division factor.*/
/* This design used a `parameter` for the division factor to make module 
   more efficient and synthesizable for fixed division ratios */
//////////////////////////////////////////////////////////////////////////////////


module freq_divider_one_pulse #(
        parameter DIV_FACTOR = 100_000_000  // Default division factor (adjust as needed)
                                )
                                (
        input wire sys_clk,         // Input clock
        input wire nrst,         // Active-low synchronous reset
        output reg pulse_out    // One-cycle pulse output
                                );

    reg [$clog2(DIV_FACTOR)-1:0] counter; // $clog2(10) = 4 since
    // $clog2 is a system function that returns the ceiling of the base-2 logarithm of a given value. 
    // It's commonly used to determine how many bits are needed to represent a number.
    // it gives the smallest integer k such that 2**k >= N 
    // $clog2(10) = 4 since 2**4 = 16 is the smallest power of 2 greater than or eqyal to 10

    always @(negedge sys_clk or negedge nrst) begin
        if (!nrst) begin
            counter   <= 0;
            pulse_out <= 0;
        end else begin
            if (counter == DIV_FACTOR - 1) begin
                counter   <= 0;
                pulse_out <= 1;  // Generate one pulse
            end else begin
                counter   <= counter + 1;
                pulse_out <= 0;
            end
        end
    end

endmodule
