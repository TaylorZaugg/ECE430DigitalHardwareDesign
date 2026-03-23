`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: shiftRow_tb
// Description:
//  Demonstrates shiftRow behavior by applying a few example 2x2 nibble matrices
//  and printing inputs/outputs in matrix form.
//////////////////////////////////////////////////////////////////////////////////

module shiftRow_tb;
    reg  [15:0] state_in;
    wire [15:0] state_out;
    parameter integer period = 50;

    shiftRow uut (
        .state_in (state_in),
        .state_out(state_out)
    );

    task show_state;
        input [15:0] s;
    begin
        $display("  [ %h  %h ]", s[15:12], s[7:4]);
        $display("  [ %h  %h ]", s[11:8],  s[3:0]);
    end
    endtask

    initial begin
        $display("shiftRow tests");


        //Test 1
        // Input matrix:
        //   [ 0  2 ]
        //   [ 1  3 ]
        // Expected output:
        //   [ 0  2 ]
        //   [ 3  1 ]
        state_in = 16'h0123; 
        #period;
        $display("Input state:");
        show_state(state_in);
        $display("Output state:");
        show_state(state_out);
        $display("");
        //Test 2
        // Input matrix:
        //   [ A  C ]
        //   [ B  D ]
        // Expected output:
        //   [ A  C ]
        //   [ D  B ]   
        state_in = 16'hABCD;
        #period;
        $display("Input state:");
        show_state(state_in);
        $display("Output state:");
        show_state(state_out);
        $display("");
        //Test 3
        // Input matrix:
        //   [ F  F ]
        //   [ 0  0 ]
        // Expected output:
        //   [ F  F ]
        //   [ 0  0 ]
        state_in = 16'hF0F0;
        #period;
        $display("Input state:");
        show_state(state_in);
        $display("Output state:");
        show_state(state_out);
        $display("");

        $finish;
    end
endmodule
