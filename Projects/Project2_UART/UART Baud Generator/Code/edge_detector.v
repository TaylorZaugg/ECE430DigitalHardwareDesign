`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
//
// Module Name: edge_detector
//
// Description: Rising edge detector - converts a signal to a one-cycle pulse
//
//////////////////////////////////////////////////////////////////////////////////

module edge_detector (
    input wire clk,
    input wire rst_n,
    input wire signal_in,
    output reg pulse_out
);

    reg signal_dly;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            signal_dly <= 1'b0;
            pulse_out  <= 1'b0;
        end else begin
            pulse_out  <= signal_in & ~signal_dly;  // Detect rising edge
            signal_dly <= signal_in;
        end
    end

endmodule

