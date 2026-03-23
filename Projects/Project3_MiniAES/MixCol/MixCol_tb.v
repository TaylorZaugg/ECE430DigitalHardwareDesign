`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: MixCol_tb
// Description:
//   Drives MixCol with sample 16-bit states, waits for done, and logs in/out pairs.
//////////////////////////////////////////////////////////////////////////////////

module MixCol_tb;
    reg         clk;
    reg         reset;   // active-low rese
    reg         start;
    reg  [15:0] in;
    wire [15:0] out;
    wire        done;

    parameter period = 50;

    MixCol uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .in(in),
        .out(out),
        .done(done)
    );

    // Clock gen
    initial clk = 1'b0;
    always #(period/2) clk = ~clk;

    // main task to run tests
    // usage format is run_case(<input>);
    // The task will output to the log with the output
    // of the mixed columns
    task run_case;
        input [15:0] din;
    begin
        @(negedge clk);
        in    <= din;
        start <= 1'b1;

        @(negedge clk);
        start <= 1'b0;

        // Wait for done pulse from MixCol
        @(posedge done);

        $display("in=%h out=%h", din, out);
    end
    endtask

    initial begin
        // Init
        start = 1'b0;
        in    = 16'h0000;
        reset = 1'b0;

        repeat (2) @(negedge clk);
        reset = 1'b1;
        @(negedge clk);

        // Test cases
        $display("Starting MixCol tests:");

        run_case(16'h0000); // expected: 0000
        run_case(16'h1001); // expected: 3223
        run_case(16'h9A5C); // expected: fc4d
        run_case(16'hABCD); // expected: 89ef
        run_case(16'hFFFF); // expected: FFFF
        run_case(16'h1F1F); // expected: e0e0

        $display("All tests completed");
        $finish;
    end
endmodule
