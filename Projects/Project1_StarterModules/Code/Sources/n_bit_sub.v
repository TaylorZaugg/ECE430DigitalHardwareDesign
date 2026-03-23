`timescale 1ns / 1ps

/* Takes in 2 N bit inputs and subtracts them.
** the arithmetic uses 2s complement logic
** For desired output of the ALU for LED readability by user
** The adder sum output is sent to a mux and a twos comp
** The twos complement is to convert from a twos complement back to 
** regular binary for readability on LEDs
** The Carry out from the adder represents the sign value and is used
** as the mux select
*/ 

module n_bit_sub #(parameter WIDTH = 32)(
        input [WIDTH-1:0] pos,
        input [WIDTH-1:0] neg,
        output [WIDTH-1:0] op,
        output carry
    );
    
    // Wires
    wire [WIDTH-1:0] w_pos = pos;
    wire [WIDTH-1:0] w_neg = neg;
    wire [WIDTH-1:0] inv_out;
    wire [WIDTH-1:0] twos_out;
    wire [WIDTH-1:0] adder_out;
    wire             adder_carry;
    wire             inv_carry;     //inverted carry from adder for MUX select and sign out
    
    // Inverts neg input
    n_bit_inverter #(.WIDTH(WIDTH)) inv (
        .inp (w_neg),
        .op  (inv_out)
    );
    
    // uses n_bit_adder with +1 Carry to perform 'subtraction'
    n_bit_adder #(.WIDTH(WIDTH)) adder (
        .a      (w_pos),     // Positive input
        .b      (inv_out),   // Inverted negative input
        .cin    (1'b1),      // Add 1 for two's complement subtraction
        .op     (adder_out), // Output sum
        .Ov_sgn (adder_carry) // Carry/overflow
    );
    
    assign inv_carry = ~adder_carry;
    
    // sends sum output to n_bit_twos_comp
    n_bit_twos_comp #(.WIDTH(WIDTH)) twoscomp (
        .inp (adder_out),
        .op  (twos_out)
    );

    // sends sum output to mux to 0 (Positive)
    // send inverted carry out to MUX select and Sgn
    // n_bit_twos_comp sends output to mux 1 (Negative)
    mux2bit #(.WIDTH(WIDTH)) mux(
        .a      (adder_out),     // input 0
        .b      (twos_out),      // input 1
        .sel    (inv_carry),     // select signal
        .y      (op)             // output
    );
    
    assign carry = inv_carry;   //Send out which sign value it is. Note that it is negative when this is 1
    
endmodule
