`timescale 1ns / 1ps

/* Testbench module for the BCD_8bit module
** There are two tests, one was a more edgecase test phase when things were getting
** odd results. The second loop iterates through all combinations
** 
** tb_bcd [9:0] waveform shows each conversion output from tb_bin[7:0] input.
** 
** Note: Make sure that the Vivado simulation settings doesn't stop the
**		 1000ns mark and cause you to think that something is very wrong with
** 		 one of the modules. I set it to 30000ns, but the $stop flag should end
**		 end it early anyway, if I understand it properly.
*/ 

module tb_BCD_8bit();

    reg  [7:0] tb_bin;   // 8-bit binary input
    wire [9:0] tb_bcd;   // 10-bit BCD output

    parameter period = 50;

    // Instantiate DUT
    BCD_8bit uut (
        .bin(tb_bin),
        .bcd(tb_bcd)
    );

    integer i;

    // Stimulus process
    initial begin
        // edge case tests
        tb_bin = 8'd0;    #period;   // Min value
        tb_bin = 8'd9;    #period;   // Single digit boundary
        tb_bin = 8'd10;   #period;   // First two-digit
        tb_bin = 8'd15;   #period;   // Mid teens
        tb_bin = 8'd99;   #period;   // Max two-digit
        tb_bin = 8'd100;  #period;   // First three-digit
        tb_bin = 8'd127;  #period;   // Mid-range
        tb_bin = 8'd200;  #period;   // Larger three-digit
        tb_bin = 8'd255;  #period;   // Max value

        #period;

        // sweep all input values
        for (i = 0; i < 256; i = i + 1) begin
            tb_bin = i;
            #period;
        end

        $stop;
    end

endmodule

