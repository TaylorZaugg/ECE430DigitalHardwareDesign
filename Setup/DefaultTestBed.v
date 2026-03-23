/* a timescale directive is used to specify that
The simulation time unit is 1 ns and
The simulation timestep is 10 ps */
‘timescale 1 ns/10 ps

// testbench module has no ports
module tb_design;

//signal declarations
	reg tb_in1 , tb_in2; // inputs are declared as reg
	wire tb_out; // outputs are declared as wire

// other declaration
	parameter period=50; /* a constant value of 50ns used
to space the inputs */

// instantiate the unit under test
	design uut (.in1(tb_in1),
	.in2(tb_in2,
	.out (tb_out)
	);

//in-line stimulus
	initial
/* initial block executes only once and
the statements within executes sequentially */
	begin
		// test vector 1
		tb_in1 = 2’b00;
		tb_in2 = 2’b00;
		# period /* wait for a fixed amount of time
					before changing inputs */
	// test vector 2
	tb_in1 = 2’b01;
	tb_in2 = 2’b00;
	# period
	// go through all combinations
	. . .
	
	// wait some time then stop the simulation
	# (period*5) $stop 	 /* you may use also use $finish
							but it will exit the
							simulation */
	end // of initial block
endmodule