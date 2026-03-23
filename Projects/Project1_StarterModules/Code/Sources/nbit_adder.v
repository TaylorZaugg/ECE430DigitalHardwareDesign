`timescale 1ns / 1ps

/* This 2 bit adder utilizes two full_adder modules
** 
*/

module nbit_adder #(parameter WIDTH = 32) (a, b, cin, op, Ov_sgn);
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
	assign Ov_sgn = carry[WIDTH-1];

endmodule
