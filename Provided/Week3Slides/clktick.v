
/* A flexible timer
** From Week 3 slides
**
** Instead of couting events useful to have something measure time
** This is a useful timer component that uses a clock reference and produces a
** lasting pulse for one cycle every N+1 clock cycles 
**
** if "enable" is low(disabled) then the clkin pulses will be ignored
**
** "count" in as internal n-bit down-counter as shown(slides image)
** The counter value reduces from N to 0. Therefore, there are N+1 between each
** output tick pulse 
** 
*/

module clktick(
				clkin,	//clock input to the design
				enable,	//enable clk dividing
				N,		// clock division factor is N+1 
				tick	// pulse-out goes high for one cycle
				);
				
parameter 	N_bit = 16;
input 		clkin, enable;
input		[N_bit-1:0] N;
output		reg tick;

// declare an intermediate net as reg
reg [N_bit-1:0] count;	//will be assigned from a procedural block

//main body of hte module
always @ (posedge clkin)
	if (enable)
		if (count == 0) 	begin	// it can be -> if(!count)
			tick 	<= 1'b1;
			count 	<= N; 
							end
		else begin
			tick 	<= 1'b0;
			count 	<= count -1'b1;
			end
			
endmodule //consider adding a rst signal