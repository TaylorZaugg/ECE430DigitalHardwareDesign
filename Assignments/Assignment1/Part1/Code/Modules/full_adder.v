`timescale 1ns / 1ps

module full_adder(a, b, cin, cout, op);
    output cout, op;
    input a, b, cin;
    
    assign op = (cin ^ a ^ b);		// Output Using logic operators seems most simple
    assign cout = (a & b) | (a & cin) | (b & cin);	// Carry assignment

endmodule
