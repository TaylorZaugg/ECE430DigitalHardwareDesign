
/* A clock divider
** From Week 3 slides
** 
** This produces a symmetrical clock output dividing the input clock frequency
** by a factor of (2*(k+1))
*/


module clkdiv (
				clkin,	//clock input signal to be divided
				enable,	// enable clk divider when high
				k,		// clock freq divider
				clkout	// symmetric clock output
				);		// Fout = Fin/(2*(k+1))
parameter 	K_bit = 16;		//change this for component instantiation
input 		clkin, enable;
input		[K_bit-1:0] k;
output		reg clkout;

//declare an internal net as reg
reg [K_bit-1:0]		count;	//this will be assigned from an always block

//main body of hte module design
always @ (posedge clkin)
	if(enable == 1'b1)
		if(count == 0) begin
			clkout	<= 	~clkout	//toggle the clock output signal
			count	<=	k;		// then restore the count
						end
		else count 	<= count - 1'b1;
endmodule	//consider adding a rst signal