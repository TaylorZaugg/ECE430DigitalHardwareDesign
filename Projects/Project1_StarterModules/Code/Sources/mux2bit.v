`timescale 1ns / 1ps

module mux2bit #(parameter WIDTH = 32) (
    input  wire [WIDTH-1:0] a,   // input 0
    input  wire [WIDTH-1:0] b,   // input 1
    input  wire             sel, // select signal
    output wire [WIDTH-1:0] y   // output
);
    assign y = sel ? b : a;      // N-bit 2-to-1 MUX
endmodule
