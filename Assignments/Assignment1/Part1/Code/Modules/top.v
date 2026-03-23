`timescale 1ns / 1ps

/* This is the top module for the full_adder_2bit implementation for the zybo
** board. 
** Maps the switches to the inputs and the LEDs to the output. 
*/

module top (sw, led);
    input  [3:0] sw;     // switches
    output [2:0] led;    //leds

    // internal wires
    wire [1:0] w_a;
    wire [1:0] w_b;
    wire [1:0] w_op;
    wire       w_cout;
    wire       w_cin = 1'b0;    // Set the initial adder cin so it doesn't have a warning

    // assign switches to adder inputs
    assign w_a   = sw[1:0];   // A
    assign w_b   = sw[3:2];   // B

    // 2-bit adder
    full_adder_2bit u_adder (
        .a   (w_a),
        .b   (w_b),
        .op  (w_op),
        .cout(w_cout),
        .cin (w_cin)
    );

    // map results to LEDs
    assign led[0] = w_op[0];    // Least significant digit
    assign led[1] = w_op[1];    // Most significant digit
    assign led[2] = w_cout;     // Two bit adder carry

endmodule
