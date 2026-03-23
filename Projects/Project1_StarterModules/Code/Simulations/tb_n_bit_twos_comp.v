`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2025 03:23:56 PM
// Design Name: 
// Module Name: tb_n_bit_twos_comp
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


module tb_n_bit_twos_comp;

// Signal declarations
reg [3:0] tb_in1;           // inputs
wire [3:0] tb_out;          // output


// Parameters
parameter period = 50;      // input spacing in ns
integer i;

// Instantiate the Unit Under Test (UUT)
// Proper parameter override syntax: #( .PARAM(VALUE) )
n_bit_twos_comp #(.WIDTH(4)) uut (
    .inp(tb_in1),
    .op(tb_out)
);

// Stimulus
initial begin

    // Test all combinations of 4-bit values
    for (i = 0; i < 9; i = i + 1) begin
        tb_in1 = i;
        #period;
    end

    #(period * 5);
    $stop; // or use $finish to end simulation
end

endmodule
