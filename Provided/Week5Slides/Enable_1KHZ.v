 
 /* Slow Clock Enable Generation Example
 ** From Week 5 Slides
 **
 */
 
 module Enable_1KHZ(clock_1kHz_enable, clock_50Mhz, n_rst);
 output reg clock_1kHz_enable;
 input	clock_50Mhz, n_rst;
 reg {15:0]	counter;
 parameter	[15:0] DIVISOR = 16'd4999;
 always@ (posedge clock_50Mhz, negedge n_rst)
	if(!n_rst) begin
			counter				<= 0;
			clock_1kHz_enable	<= 1'b0; end
	else if (counter == DIVISOR) begin
			counter 			<= 0;
			clock_1kHz_enable 	<= 1'b1; end
	else begin
			clock_1kHz_enable 	<= 1'b0;
			counter 			<= counter + 1; end
endmodule