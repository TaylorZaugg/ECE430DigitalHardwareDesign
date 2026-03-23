`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: K-Exp_tb
// Description:
//  Drives K-Exp FSM with various round selections. 
//  Pulses start, waits for done, and send key_in, round_sel, and round_key to log.
//  All the expected outputs in the comments are from the A-AES Verification Utility
//  provided.
//////////////////////////////////////////////////////////////////////////////////

module KExp_tb;
    reg         clk;
    reg         reset;      // active-low
    reg         start;
    reg  [15:0] key_in;
    reg  [3:0]  round_sel;
    wire [15:0] round_key;
    wire        done;
    parameter period = 50; // clock period in ns

    KExp uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .key_in(key_in),
        .round_sel(round_sel),
        .round_key(round_key),
        .done(done)
    );

    // clock gen
    initial clk = 1'b0;
    always #(period/2) clk = ~clk;

    task run_case;
        input [15:0] key;
        input [3:0]  sel;
    begin
        // If done is currently high, wait for it to clear
        if (done === 1'b1) begin
            @(negedge done);
        end
        @(posedge clk);
        key_in    <= key;
        round_sel <= sel;
        start     <= 1'b1;

        @(posedge clk);
        start <= 1'b0;

        // Wait for done pulse
        @(posedge done);
        $display("key=%h round_sel=%0d -> round_key=%h", key, sel, round_key);
        @(negedge done); // ensure done deasserts
    end
    endtask

    initial begin
        start     = 1'b0;
        key_in    = 16'h0000;
        round_sel = 4'd0;
        reset     = 1'b0;

        repeat (2) @(negedge clk);
        reset = 1'b1;
        @(negedge clk);

        $display("Starting K-Exp FSM tests");

        // All expected outputs 
        // Sample vectors across different rounds
        run_case(16'h3A94, 4'd0); // Expected: 0x3a94
        run_case(16'h3A94, 4'd1); // Expected: 0x0a37
        run_case(16'h3A94, 4'd2); // Expected: 0xa034
        run_case(16'h3A94, 4'd3); // Expected: 0xbb8c
        run_case(16'h3A94, 4'd4); // Expected: 0xa195
        run_case(16'h3A94, 4'd5); // Expected: 0x018d

        // More tests
//        run_case(16'hFFFF, 4'd0); // Expected: 0xffff
//        run_case(16'hFFFF, 4'd3); // Expected: 0x9f09

//        run_case(16'h1234, 4'd0); // Expected: 0x1234
//        run_case(16'h1234, 4'd2); // Expected: 0x88bc
//        run_case(16'h1234, 4'd4); // Expected: 0xe854

        $display("K-Exp FSM tests completed");
        $finish;
    end
endmodule
