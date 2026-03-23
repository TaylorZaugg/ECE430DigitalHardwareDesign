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
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// This module is a clocked module htat contains the supporting components needed for hte FSM operation
// as shown in the block diagram
// 

//////////////////////////////////////////////////////////////////////////////////

//Need tot register

//Need 8-bit comparator t ocompare s and tot

//need 8-bit adder to perform tot = tot + a

//Connect everything

//create control input/output

module soda_machine_datapath (
    
    // inputs
    input  wire        clk,
    input  wire        nrst,       // active-low reset
    input  wire [7:0]  s,          // soda cost
    input  wire [7:0]  a,          // coin value
    input  wire        tot_ld,     // load total flag
    input  wire        tot_clr,    // clear total flag
    
    // outputs
    output wire        tot_lt_s,   // tot < s flag. Flagged as 1 until total > cost.
    
    output wire [7:0]  tot_out     // debug
);
    wire [7:0] tot_current;
    wire [7:0] adder_out;
    wire       adder_ov;    // unused

    assign tot_out = tot_current;

    // instantiate your adder
    n_bit_adder #(.WIDTH(8)) adder_inst (
        .a(tot_current),
        .b(a),
        .cin(1'b0),
        .op(adder_out),
        .Ov_sgn(adder_ov)   //  unused
    );

    // select next input to tot register
    wire tot_en;
    wire [7:0] tot_next_inp;
    assign tot_en = tot_ld | tot_clr;
    assign tot_next_inp = (tot_clr) ? 8'd0 : adder_out;

    // tot register
    // register to keep track of total coin value
    n_bit_reg #(.WIDTH(8)) tot_reg (
        .clk(clk),
        .n_rst(nrst),
        .en(tot_en),
        .inp(tot_next_inp),
        .out(tot_current)
    );

    // comparator
    // Will output 1 to tot_lt_s while total is lessthan cost.
    wire EQ, GT, LT;
    n_bit_compare #(.WIDTH(8)) comp_inst (
        .A(tot_current),
        .B(s),
        .EQ(EQ),
        .GT(GT),
        .LT(LT)
    );
    assign tot_lt_s = (s == 8'd0) ? 1'b1 : LT; //if cost is 0, dont send dispense signal

endmodule