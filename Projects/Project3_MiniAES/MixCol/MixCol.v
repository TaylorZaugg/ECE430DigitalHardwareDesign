`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: MixCol
// Description:
//  Applies the 2x2 MixColumns matrix [[3 2],[2 3]] to a 16-bit state composed of
//  two 8-bit columns (nibbles packed as {c0_top, c0_bot, c1_top, c1_bot}).
//  Each PolyMult computes 2*x; 3*x is derived as (2*x) ^ x.
//
// Interface:
//   Inputs:
//     clk        : clock in
//     reset      : active-low reset
//     start      : pulse to start MixColumns computation
//     in  [15:0] : 16 bit input, gets split like so = {c0_top, c0_bot, c1_top, c1_bot}
//   Outputs:
//     out [15:0] : output after MixColumns finished
//     done       : high for one cycle when output is valid
//
// Operation:
//  For each column [a b]^T:
//   c0_top_out = 3*a ^ 2*b
//   c0_bot_out = 2*a ^ 3*b
//  The output state is repacked in the same nibble order as input.
//
//  Note the CONST_2 (0x2) is used to create the static multiplicand for all PolyMult instances.
//  this value represents the matrix [[3 2],[2 3]] in GF(2^4) with modulus x^4 + x + 1.
//
//////////////////////////////////////////////////////////////////////////////////

module MixCol(
    input  wire        clk,
    input  wire        reset,   // async active-low
    input  wire        start,   // pulse high to start PolyMult FSMs
    input  wire [15:0] in,      // state_in: {c0_top, c0_bot, c1_top, c1_bot}
    output reg  [15:0] out,     // state_out after MixColumns
    output reg         done     // asserted when 'out' is valid
);

    // GF(2^4) constant 2 used in MixColumns matrix [[3 2], [2 3]]
    localparam [3:0] CONST_2 = 4'h2;

    // Split input into nibbles (column-major)
    wire [3:0] c0_top = in[15:12];
    wire [3:0] c0_bot = in[11: 8];
    wire [3:0] c1_top = in[ 7: 4];
    wire [3:0] c1_bot = in[ 3: 0];

    // Products from PolyMult and done flags
    wire [3:0] t2_c0_top, t2_c0_bot, t2_c1_top, t2_c1_bot;
    wire       d2_c0_top, d2_c0_bot, d2_c1_top, d2_c1_bot;

    // 2 * c0_top
    PolyMult PM_2_c0_top (
        .clk(clk),
        .reset(reset),
        .load(start),
        .multiplier(c0_top),
        .multiplicand(CONST_2),
        .product(t2_c0_top),
        .done(d2_c0_top)
    );

    // 2 * c0_bot
    PolyMult PM_2_c0_bot (
        .clk(clk),
        .reset(reset),
        .load(start),
        .multiplier(c0_bot),
        .multiplicand(CONST_2),
        .product(t2_c0_bot),
        .done(d2_c0_bot)
    );

    // 2 * c1_top
    PolyMult PM_2_c1_top (
        .clk(clk),
        .reset(reset),
        .load(start),
        .multiplier(c1_top),
        .multiplicand(CONST_2),
        .product(t2_c1_top),
        .done(d2_c1_top)
    );

    // 2 * c1_bot
    PolyMult PM_2_c1_bot (
        .clk(clk),
        .reset(reset),
        .load(start),
        .multiplier(c1_bot),
        .multiplicand(CONST_2),
        .product(t2_c1_bot),
        .done(d2_c1_bot)
    );

    // Direct 3*x = 2*x ^ x
    wire [3:0] t3_c0_top = t2_c0_top ^ c0_top;
    wire [3:0] t3_c0_bot = t2_c0_bot ^ c0_bot;
    wire [3:0] t3_c1_top = t2_c1_top ^ c1_top;
    wire [3:0] t3_c1_bot = t2_c1_bot ^ c1_bot;

    // MixColumns outputs per column
    wire [3:0] c0_top_out = t3_c0_top ^ t2_c0_bot; // 3*c0_top ^ 2*c0_bot
    wire [3:0] c0_bot_out = t2_c0_top ^ t3_c0_bot; // 2*c0_top ^ 3*c0_bot
    wire [3:0] c1_top_out = t3_c1_top ^ t2_c1_bot; // 3*c1_top ^ 2*c1_bot
    wire [3:0] c1_bot_out = t2_c1_top ^ t3_c1_bot; // 2*c1_top ^ 3*c1_bot

    // done signal from all polymults
    wire all_done = d2_c0_top & d2_c0_bot & d2_c1_top & d2_c1_bot;

    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            out  <= 16'h0000;
            done <= 1'b0;
        end else begin
            done <= 1'b0; // default

            if (all_done) begin
                // Shuffle the order of nibbles for proper output
                out  <= {c0_top_out, c0_bot_out, c1_top_out, c1_bot_out};
                done <= 1'b1;
            end
        end
    end

endmodule
