`timescale 1ns / 1ps

/* This 2 bit adder utilizes two full_adder modules
** 
*/

module full_adder_2bit #(parameter WIDTH = 4) (a, b, Sum, cout, cin);
    input [WIDTH-1:0] a,b; 
    input cin;
    output [WIDTH-1:0] op;
    output cout;
	wire [WIDTH:0] carry;
    
    genvar i;
	
	generate
		for (i=0; i<WIDTH; i = i+1)
			begin: adder_gen_block
				full_adder FA
					(a.[A[i]), .b(B[i]), .cin(carry[i]),
					 .cum(S
    
endmodule
