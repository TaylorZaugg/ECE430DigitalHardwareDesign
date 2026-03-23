`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: NibbleSub_tb
// Description:
//  Simple test for the NibbleSub module
//////////////////////////////////////////////////////////////////////////////////

module NibbleSub_tb;
    reg  [3:0] in;
    wire [3:0] out;

    NibbleSub uut (
        .nibble_in (in),
        .nibble_out(out)
    );

    initial begin
        $display("NibbleSub tests");
        in = 4'h0; #1 $display("in=%h -> out=%h (in[3:0]=%b -> out[3:0]=%b)", in, out, in, out); // expect 1110
        in = 4'h1; #1 $display("in=%h -> out=%h (in[3:0]=%b -> out[3:0]=%b)", in, out, in, out); // expect 0011
        in = 4'hA; #1 $display("in=%h -> out=%h (in[3:0]=%b -> out[3:0]=%b)", in, out, in, out); // expect 1001
        in = 4'hF; #1 $display("in=%h -> out=%h (in[3:0]=%b -> out[3:0]=%b)", in, out, in, out); // expect 0101
        $finish;
    end
endmodule
