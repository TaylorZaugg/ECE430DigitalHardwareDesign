`timescale 1ns / 1ps

// Top module testbench varient for the full_adder_2bit
// Only difference is the inputs and outputs are set as the actual switches and
// LEDs rather than just a,b, and op.

module top_tb;

    // Inputs
    reg [3:0] sw;

    // Outputs
    wire [3:0] led;

    // Instantiate the top module
    top uut (
        .sw(sw),
        .led(led)
    );
// other declaration
    parameter period=50; 
    
    integer i;
    initial begin
        // Loop through all 16 switch combinations
        for(i = 0; i < 16; i = i + 1) begin
            sw = i;
            #period;
        end

        $finish;
    end

endmodule

