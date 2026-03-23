`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: AES_Min_top
//
// Description:
//  Top-level wrapper that connects the AES controller with the external
//  key-expansion (KExp) and MixColumns (MixCol) blocks. Exposes the minimal
//  interface: clk, active-low reset, start, IV, plaintext, key, num_rounds,
//  and outputs ciphertext plus done.
//////////////////////////////////////////////////////////////////////////////////

module AES_Min_top(
    input  wire        clk,
    input  wire        reset_n,     // active-low reset
    input  wire        start,       // flag high to start encryption
    input  wire [15:0] iv_in,       // initialization vector
    input  wire [15:0] data_in,     // plaintext
    input  wire [15:0] key_in,      // encryption key
    input  wire [3:0]  num_rounds,  // number of rounds
    output wire [15:0] data_out     // ciphertext
);

    // Wires between controller and KExp
    wire [15:0] round_key;
    wire        round_key_valid;
    wire        kexp_start;
    wire [3:0]  kexp_round_sel;

    // Wires between controller and MixCol
    wire        mix_start;
    wire [15:0] mix_in;
    wire        mix_done;
    wire [15:0] mix_out;

    AES_Cntr u_cntr (
        .clk(clk),
        .reset_n(reset_n),
        .start(start),
        .iv_in(iv_in),
        .data_in(data_in),
        .key_in(key_in),
        .num_rounds(num_rounds),
        .round_key_in(round_key),
        .round_key_valid(round_key_valid),
        .kexp_start(kexp_start),
        .kexp_round_sel(kexp_round_sel),
        .mix_start(mix_start),
        .mix_in(mix_in),
        .mix_done(mix_done),
        .mix_out(mix_out),
        .data_out(data_out),
        .done()            // not needed in top module
    );

    KExp u_kexp (
        .clk(clk),
        .reset(reset_n),
        .start(kexp_start),
        .key_in(key_in),
        .round_sel(kexp_round_sel),
        .round_key(round_key),
        .done(round_key_valid)
    );

    MixCol u_mix (
        .clk(clk),
        .reset(reset_n),
        .start(mix_start),
        .in(mix_in),
        .out(mix_out),
        .done(mix_done)
    );

endmodule
