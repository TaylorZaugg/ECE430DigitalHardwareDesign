`timescale 1 ns/10 ps

/* test bench for Two 2-bit comparator/multiplier using ROM
** Note: FOR FUTURE REFERENCE ALWAYS CHECK VIVADOS DEFAULT SIMULATION TIME
**		 1000ns IS NOT ENOUGH IN MANY CASES
*/
module tb_Comp_Mul_2bit;

	//signal declarations
	//reg for changing inputs, wire for outputs
		reg [3:0] tb_addr;
		reg tb_btn;
		wire [3:0] tb_out;
		
		integer i;
		
		parameter period = 50;
		
		//sw, btn, leds
		Comp_Mul_2bit uut(.sw(tb_addr), .btn(tb_btn), .led(tb_out));
		
		initial
		
		begin
			tb_btn = 1; //mult case
			i = 0; // ensure i is reset to 0
			for (i = 0; i <16; i = i+1) // for loop with btn = 1 through all 16 addr combinations
				begin
				tb_addr = i;
				#period;
				end
		
			tb_btn = 0;	// comp case
			i = 0; // ensure i starts at 0
			for (i = 0; i <16; i = i + 1) // for loop with btn = 0 through all 16 addr combinations
				begin
				tb_addr = i;
				#period;
				end
			
			# (period *5) $stop;
		end
		
	endmodule