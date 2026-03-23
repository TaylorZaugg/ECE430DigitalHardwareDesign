`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2025 12:52:25 PM
// Design Name: 
// Module Name: n_bit_adder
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
// 
//////////////////////////////////////////////////////////////////////////////////

/* This 2 bit adder utilizes two full_adder modules
**
*/

module n_bit_adder #(parameter WIDTH = 32) (a, b, cin, op, Ov_sgn);
    input [WIDTH-1:0] a,b;	//inputs
    input cin;				//carry input
    output [WIDTH-1:0] op;	//sum output
	output Ov_sgn;			// Overflow/sign flag
	
	wire [WIDTH:0] carry;	//carry out for generated full adders
    
    genvar i;	// index var. for the generate for loop
	
	generate	// generate for statemnt of adders
		for (i=0; i<WIDTH; i = i+1)
			begin: adder_gen_block		//module full_adder(a, b, cin, cout, op);
				full_adder FA 
					(.a(a[i]), .b(b[i]), .cin(carry[i]), 
					.cout(carry[i+1]), .op(op[i]));
			end
	endgenerate
	
	// Two continuous statements for carry input and output overflow
    
	assign carry[0] = cin;
	assign Ov_sgn = carry[WIDTH];

endmodule
