`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Taylor Zaugg
// 
// Create Date: 11/04/2025 07:18:26 PM
// Design Name: 
// Module Name: soda_machine_fsm
// Project Name: 
// Target Devices: 
// Tool Versions: 
//
// This module is the top module of the design that contains instantiations for the other modules 
// and connection between them
//
//////////////////////////////////////////////////////////////////////////////////

// -----------------------------------------------------------------------------
// Top: wire FSM and datapath
// -----------------------------------------------------------------------------
module soda_machine_top (
    input  wire       clk,      // clock input
    input  wire       nrst,     // active-low reset
    
    input  wire       c,        // coin detected flag
    
    input  wire [7:0] a,        // coin value
    input  wire [7:0] s,        // soda cost
    
    output wire       d,        // dispense flag
    output wire [7:0] tot_out   // expose total for debug
);
    wire tot_ld, tot_clr;
    wire tot_lt_s;
    wire fsm_d;
    
    // FSM instantiation
    soda_machine_fsm fsm (
        //Inputs
        .clk(clk),
        .nrst(nrst),
        .c(c),
        //Outputs
        .tot_lt_s(tot_lt_s),
        .d(fsm_d),       
        .tot_ld(tot_ld),
        .tot_clr(tot_clr)
    );

    assign d = fsm_d;

    // Datapath instantiation
    soda_machine_datapath dp (
        //Inputs
        .clk(clk),
        .nrst(nrst),
        .s(s),
        .a(a),
        .tot_ld(tot_ld),
        .tot_clr(tot_clr),
        .tot_lt_s(tot_lt_s),
        //Outputs
        .tot_out(tot_out)
    );

endmodule
