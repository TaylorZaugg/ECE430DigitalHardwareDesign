`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/04/2025 09:48:41 PM
// Design Name: 
// Module Name: tb_soda_machine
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

module tb_soda_machine;

    // -------------------------------------------------------------------------
    // Parameters / constants
    // -------------------------------------------------------------------------
    parameter   CLK_PERIOD = 10,      // 10 ns clock period
                NICKEL     = 8'd5,
                DIME       = 8'd10,
                QUARTER    = 8'd25;

    // -------------------------------------------------------------------------
    // Signals
    // -------------------------------------------------------------------------
    reg clk;
    reg n_rst;
    reg c;
    reg [7:0] a;
    reg [7:0] s;
    wire d;
    wire [7:0] tot_out;

    // -------------------------------------------------------------------------
    // Instantiate top module
    // -------------------------------------------------------------------------
    soda_machine_top uut (
        .clk(clk),
        .nrst(n_rst),
        .c(c),
        .a(a),
        .s(s),
        .d(d),
        .tot_out(tot_out)
    );

    // -------------------------------------------------------------------------
    // Clock generation
    // -------------------------------------------------------------------------
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // -------------------------------------------------------------------------
    // Reset generation
    // -------------------------------------------------------------------------
    initial begin
        n_rst = 1;       // start not-active
        #(CLK_PERIOD/4); // offset from clock edge
        n_rst = 0;       // assert reset
        #(CLK_PERIOD);   // hold for 1 clock
        n_rst = 1;       // deactivate reset
    end

    // -------------------------------------------------------------------------
    // Stimulus
    // -------------------------------------------------------------------------
    initial begin
        // Initialize
        c = 0;
        a = 8'd0;
        s = 8'd150;      // soda cost $1.50

        // Wait for reset deassertion
        #(2*CLK_PERIOD);

        // -----------------------------
        // Scenario 1: Add 4 quarters, 5 dimes, 3 nickels, enter $1.65
        // -----------------------------
        repeat (4) begin
            a = QUARTER;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end

        repeat (5) begin
            a = DIME;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end

        repeat (3) begin
            a = NICKEL;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end

        // wait for some time
        #(5*CLK_PERIOD);

        // -----------------------------
        // Scenario 2: Reset system, change soda cost to $2.00, enter $2.50
        // -----------------------------
        begin
            n_rst = 1;       // start not-active
            #(CLK_PERIOD/4); // offset from clock edge
            n_rst = 0;       // assert reset
            #(CLK_PERIOD);   // hold for 1 clock
            n_rst = 1;       // deactivate reset
         end
        s = 8'd200;       // new soda price $2.00

        #(CLK_PERIOD);
            
        // New coin sequence to enter $2.50: 7 quarters, 5 dimes, 5 nickels
        repeat (3) begin    // 3 quarters
            a = QUARTER;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end
        
        repeat (5) begin    // 5 dimes
            a = DIME;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end
        
        repeat (3) begin    // 3 Nickels
            a = NICKEL;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end
        
        repeat (3) begin    // 3 quarters
            a = QUARTER;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end
        
        repeat (3) begin    // 2 Nickels
            a = NICKEL;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end

        repeat (1) begin    // 1 quarters
            a = QUARTER;
            c = 1;
            #(CLK_PERIOD);
            c = 0;
            #(CLK_PERIOD);
        end

        // stop simulation after observing
        #(10*CLK_PERIOD);
        $stop;
    end

endmodule
