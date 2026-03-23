`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Nader Rafla
// 
// Create Date: 10/08/2025 10:47:38 AM
// Design Name: 
// Module Name: tb_freq_divider_one_pulse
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
/* testbench for the frequency divider module we just built using a `parameter`
   This testbench simulates the divider and verifies that it produces 
   a single-cycle pulse at the correct interval. */
//////////////////////////////////////////////////////////////////////////////////


module tb_freq_divider_one_pulse();
    
     // Parameters
    parameter period = 5;  // Small value for fast simulation

    // Testbench signals
    reg tb_clk;
    reg tb_nrst;
    wire tb_pulse_out;

    // Instantiate the DUT (Device Under Test)
    freq_divider_one_pulse #(10) uut ( // set a small value for the div factor for fast simulation
        .sys_clk(tb_clk),
        .nrst(tb_nrst),
        .pulse_out(tb_pulse_out)
    );

    // Clock generation: 10ns period = 100MHz
    initial tb_clk = 0;
    always #(period/2) tb_clk = ~tb_clk;

    // Simulation control
    initial begin
        $display("Starting testbench...");
        // pulse reset

        tb_nrst = 1; // not active
        #(period/4)
        tb_nrst = 0; // active
        #(period);
        tb_nrst = 1;

        // Run simulation long enough to observe multiple pulses
        #(20*period);

        $finish;
    end

    // Monitor output
    initial begin
        $monitor("Time: %0t | tb_rst: %b | tb_pulse_out: %b", $time, tb_nrst, tb_pulse_out);
    end

endmodule
