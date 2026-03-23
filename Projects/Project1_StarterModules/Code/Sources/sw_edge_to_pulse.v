`timescale 1ns / 1ps
/*
** sw_edge_to_pulse
** Converts a level-based pushbutton input into a one-clock-cycle pulse.
** Works on negative edge of clock for synchronous alignment with other logic.
**
** Inputs:
**   clk   - clock (use clk_25khz from divider)
**   nrst  - active-low async reset
**   sw_in - raw pushbutton or switch signal
**
** Output:
**   pulse_out - one-cycle pulse on rising edge of sw_in
*/
module sw_edge_to_pulse(
    input  wire clk,
    input  wire nrst,
    input  wire sw_in,
    output reg  pulse_out
);
    reg sw_dly;

    always @(negedge clk or negedge nrst) begin
        if (!nrst) begin
            sw_dly    <= 1'b0;
            pulse_out <= 1'b0;
        end else begin
            pulse_out <= sw_in & ~sw_dly; // detect rising edge
            sw_dly    <= sw_in;
        end
    end
endmodule
