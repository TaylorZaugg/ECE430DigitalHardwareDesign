`timescale 1ns / 1ps

// It inverts all bits, and outputs result. 
// 
module n_bit_inverter #(parameter WIDTH = 32) (
    input  [WIDTH-1:0] inp,
    output [WIDTH-1:0] op
);
    assign op = ~inp; // bitwise inversion
endmodule

