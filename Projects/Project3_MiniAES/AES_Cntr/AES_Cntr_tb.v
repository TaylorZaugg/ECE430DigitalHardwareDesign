`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: AES_Cntr_tb
//
// Description:
//  Connects an AES_Cntr to a KExp and MixCol module
//  The KExp and MixCol modules have been prevalidated to this point and are being
//  used in the module to limit amount of module the simulation needs to mimic.
//  
//  Tests are validated using hte provied A-AES Verification Utility.
//  Very similar to the simuation used for the top module for the video.
//////////////////////////////////////////////////////////////////////////////////

module AES_Cntr_tb;
    reg         clk;
    reg         reset_n;    // active-low reset
    reg         start;
    reg  [15:0] iv_in;
    reg  [15:0] data_in;
    reg  [15:0] key_in;
    reg  [3:0]  num_rounds;
    wire [15:0] data_out;
    wire        done;

    parameter period = 50;

    // Connecting controller to KExp and MixCol
    wire [15:0] round_key;
    wire        round_key_valid;
    wire        kexp_start;
    wire [3:0]  kexp_round_sel;

    //
    wire        mix_start;
    wire [15:0] mix_in;
    wire        mix_done;
    wire [15:0] mix_out;

    // Instantiate uut
    AES_Cntr uut (
        .clk(clk),
        .reset_n(reset_n),
        .start(start),
        .iv_in(iv_in),
        .data_in(data_in),
        .key_in(key_in),
        .num_rounds(num_rounds),
        .round_key_in(round_key),
        .round_key_valid(round_key_valid),
        .kexp_start(kexp_start),
        .kexp_round_sel(kexp_round_sel),
        .mix_start(mix_start),
        .mix_in(mix_in),
        .mix_done(mix_done),
        .mix_out(mix_out),
        .data_out(data_out),
        .done(done)
    );

    // KExp connected to the controller
    KExp u_kexp (
        .clk(clk),
        .reset(reset_n),
        .start(kexp_start),
        .key_in(key_in),
        .round_sel(kexp_round_sel),
        .round_key(round_key),
        .done(round_key_valid)
    );

    //MixCol connected to controller
    MixCol u_mix (
        .clk(clk),
        .reset(reset_n),
        .start(mix_start),
        .in(mix_in),
        .out(mix_out),
        .done(mix_done)
    );

    // Clock gen
    initial clk = 1'b0;
    always #(period/2) clk = ~clk;

    // Apply reset to controller
    task apply_reset;
    begin
        start   <= 1'b0;
        reset_n <= 1'b0;
        repeat (2) @(posedge clk);
        reset_n <= 1'b1;
        @(posedge clk);
    end
    endtask

    // Main test tak.
    // usage/format is: (iv, plaintext, key, num_rounds)
    task run_case;
        input [15:0] iv;
        input [15:0] pt;
        input [15:0] key;
        input [3:0]  rounds;
    begin
        apply_reset;
        iv_in      <= iv;
        data_in    <= pt;
        key_in     <= key;
        num_rounds <= rounds;
        @(posedge clk);
        start      <= 1'b1;
        @(posedge clk);
        start <= 1'b0;

        // Wait for done
        @(posedge done);
        $display("iv=%h pt=%h key=%h rounds=%0d -> ct=%h", iv, pt, key, rounds, data_out);
        @(negedge done);
    end
    endtask

    initial begin
        start      = 1'b0;
        iv_in      = 16'h0000;
        data_in    = 16'h0000;
        key_in     = 16'h0000;
        num_rounds = 4'd2;
        reset_n    = 1'b1; // will be pulsed low in apply_reset

        $display("Starting AES_Cntr integration tests");
        // Format: iv, plaintext, key, num_rounds
        run_case(16'h0000, 16'h0000, 16'h0000, 4'd2); // Expected: e1e1
        run_case(16'h0000, 16'h3A94, 16'h3A94, 4'd2); // Expected: aaa6
        run_case(16'h0000, 16'hFFFF, 16'hFFFF, 4'd2); // Expected: 857a
        run_case(16'h0000, 16'h1234, 16'h5678, 4'd2); // Expected: 910s
        
        run_case(16'h0000, 16'he429, 16'hBEEF, 4'd12); // Expected: 6ff7
        run_case(16'h0000, 16'h1234, 16'h5678, 4'd12); // Expected: 7d05
        run_case(16'h0000, 16'he429, 16'hEAFF, 4'd12); // Expected: 2900


        $display("AES_Cntr tests completed");
        $finish;
    end
endmodule
