`timescale 1ns / 1ps

module n_bit_reg #(parameter WIDTH = 32)(
    input  wire              clk,       // Clock
    input  wire              n_rst,     // Active-low asynchronous reset
    input  wire              en,        // Clock enable
    input  wire [WIDTH-1:0]  inp,       // Data input
    output reg  [WIDTH-1:0]  out        // Data output
);

    always @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            out <= {WIDTH{1'b0}};   // Reset register to 0
        end else if (en) begin
            out <= inp;             // Load data when CE is high
        end
    end

endmodule

