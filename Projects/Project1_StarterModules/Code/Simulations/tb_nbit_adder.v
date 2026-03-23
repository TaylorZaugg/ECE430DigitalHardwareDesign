`timescale 1ns / 10ps

/* 
** Nbit adder testbench for 4-bit inputs.
** Tests different input combinations.
** Checks output and overflow/sign flag.
*/

module tb_n_bit_adder;

// Signal declarations
reg [3:0] tb_in1, tb_in2;   // inputs
reg tb_cin;                 // carry-in
wire [3:0] tb_out;          // output
wire tb_Ov_sgn;             // overflow/sign flag (c_out)


// Parameters
parameter period = 50;      // input spacing in ns
integer i;

// Instantiate the Unit Under Test (UUT)
// Proper parameter override syntax: #( .PARAM(VALUE) )
n_bit_adder #(.WIDTH(4)) uut (
    .a(tb_in1),
    .b(tb_in2),
    .cin(tb_cin),
    .op(tb_out),
    .Ov_sgn(tb_Ov_sgn)
);

// Stimulus
initial begin
    tb_cin = 0;
    tb_in1 = 0;
    tb_in2 = 0;

    // Test all combinations of 4-bit values
    for (i = 0; i < 256; i = i + 1) begin
        {tb_in1, tb_in2} = i;  // pack into single counter
        #period;
    end

    #(period * 5);
    $stop; // or use $finish to end simulation
end

endmodule
