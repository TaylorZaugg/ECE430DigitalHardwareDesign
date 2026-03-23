`timescale 1 ns/10 ps

module Comp_Mul_2bit(sw, btn, led);
    input [3:0] sw;
    input btn;
    output [3:0] led;
	
	wire [3:0] w_addr;	// address for the lookup roms
	wire [3:0] op_comp;	// output for comparator
	wire [3:0] op_mult;	// output for the multipler

	assign w_addr = sw;	
	
	// setup roms
	comp_rom c_rom(.ADDR(w_addr), .DATA(op_comp)); // arguments: (input)ADDR, (output)DATA

	mult_rom m_rom(.ADDR(w_addr), .DATA(op_mult));

	assign led = (btn) ? op_mult : op_comp;
	
endmodule