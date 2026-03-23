`timescale 1ns / 1ps

//TODO add comments

module comp_cell (
    input  wire Ai,
    input  wire Bi,
    input  wire EQ_in,
    input  wire GT_in,
    input  wire LT_in,
    output wire EQ_out,
    output wire GT_out,
    output wire LT_out
);

//Bitwise operations for comparing single bit. Send output to next cell
    wire Ei = (~Ai & ~Bi) | (Ai & Bi);
    assign EQ_out = EQ_in & Ei;
    assign GT_out = GT_in | (EQ_in & (Ai & ~Bi));
    assign LT_out = LT_in | (EQ_in & (~Ai & Bi));
endmodule
