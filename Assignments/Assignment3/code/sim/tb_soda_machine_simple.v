`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/04/2025 08:16:44 PM
// Design Name: 
// Module Name: tb_soda_machine_simple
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

module tb_soda_machine_simple;

    reg clk;
    reg n_rst;
    reg c;
    reg [7:0] a;
    reg [7:0] s;
    wire d;
    wire [7:0] tot_out;

    // instantiate top module
    soda_machine_top uut (
        .clk(clk),
        .nrst(n_rst),
        .c(c),
        .a(a),
        .s(s),
        .d(d),
        .tot_out(tot_out)
    );

    // clock generation: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // initialize
        n_rst = 0;
        c = 0;
        a = 8'd0;
        s = 8'd15;      // soda cost = 15
        #20 n_rst = 1;  // release reset

        // first coin: 5
        #10 a = 8'd5; c = 1;
        #10 c = 0;      // pulse coin input

        // second coin: 10
        #20 a = 8'd10; c = 1;
        #10 c = 0;

        // wait to observe dispense
        #30;

        $stop;
    end

endmodule
