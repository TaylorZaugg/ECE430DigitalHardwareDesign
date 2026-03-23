`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: PolyMult_tb
//
// Description:
//  Drives PolyMult with a set of known GF(2^4) products (x^4 + x + 1 modulus)
//  and checks the result/done.
//
// Results for each test are manually placed from the provided PolyMult multiplication table.
//////////////////////////////////////////////////////////////////////////////////

module PolyMult_tb;
    reg         clk;
    reg         reset;       // active-low reset
    reg         load; 
    reg  [3:0]  multiplier;
    reg  [3:0]  multiplicand;
    wire [3:0]  product;
    wire        done;

    parameter period = 50; 

    PolyMult uut (
        .clk(clk),
        .reset(reset),
        .load(load),
        .multiplier(multiplier),
        .multiplicand(multiplicand),
        .product(product),
        .done(done)
    );

    // Clock gen
    initial clk = 1'b0;
    always #(period/2) clk = ~clk;

    // Task to run a single multiply and check result
    task run_case;
        input [3:0] mult;
        input [3:0] mcd;
        input [3:0] expected;
    
    begin
        // Input init
        @(negedge clk);
        multiplier   <= mult;
        multiplicand <= mcd;
        load         <= 1'b1;

        // Pulse load for one clock cycle
        @(negedge clk); 
        load         <= 1'b0;

        // Wait for done
        while (done !== 1'b1) begin
            @(negedge clk);
        end

        // Check result and some log outputs
        if (product !== expected) begin
            $display("[FAIL]: %h * %h = %h (expected %h)", mult, mcd, product, expected);
        end else begin
            $display("[PASS]: %h * %h = %h", mult, mcd, product);
        end
    end
    endtask

    // Tests
    initial begin
        // Init signals
        load         = 1'b0;
        multiplier   = 4'h0;
        multiplicand = 4'h0;

        // Reset
        reset = 1'b0;
        repeat (2) @(negedge clk);
        reset = 1'b1;
        @(negedge clk);

        //Test vectors
        //Format: run_case(multiplier, multiplicand, expected_product)
        run_case(4'h0, 4'h0, 4'h0); // 0 * 0 = 0
        run_case(4'h1, 4'hF, 4'hF); // 1 * F = F

        run_case(4'h2, 4'h8, 4'h3); // 2 * 8 = 3
        run_case(4'h2, 4'hF, 4'hD); // 2 * F = D

        run_case(4'h3, 4'hF, 4'h2); // 3 * F = 2
        run_case(4'h5, 4'h7, 4'h8); // 5 * 7 = 8

        run_case(4'h9, 4'h7, 4'hA); // 9 * 7 = A
        run_case(4'h7, 4'ha, 4'h3); // 7 * A = 3

        run_case(4'hF, 4'hF, 4'hA); // F * F = A
        run_case(4'hC, 4'hC, 4'hF); // C * C = F


        $display("All tests finished");
        $finish;
    end
endmodule
