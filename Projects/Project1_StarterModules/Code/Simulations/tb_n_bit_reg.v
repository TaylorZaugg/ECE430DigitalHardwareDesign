`timescale 1ns/1ps

/* Testbench for n_bit_reg
** Includes clock simulation hooks and methods from week 5 slides
*/

module tb_n_bit_reg;

parameter WIDTH = 8;
parameter period = 50;

// Signals
reg tb_clk;
reg tb_n_rst;                 // active-low asynchronous reset
reg tb_en;                    // clock enable
reg [WIDTH-1:0] tb_inp;       // data input
wire [WIDTH-1:0] tb_out;      // data output

// Instantiate n_bit_reg
n_bit_reg #(.WIDTH(WIDTH)) uut (
    .clk    (tb_clk),
    .n_rst  (tb_n_rst),
    .en     (tb_en),
    .inp    (tb_inp),
    .out    (tb_out)
);

//----------------------------
// Clock generation
initial begin
    tb_clk = 1'b0;
    forever #(period/2) tb_clk = ~tb_clk;
end

//----------------------------
// Reset pulsing at startup
initial begin
    tb_n_rst = 1'b1;           // inactive
    # (period/4);              // misalign with clock edge
    tb_n_rst = 1'b0;           // activate reset
    # period;
    tb_n_rst = 1'b1;           // deactivate reset
end

//----------------------------
// Stimulus generation
initial begin
    // Initialize inputs
    tb_en  = 1'b0;
    tb_inp = {WIDTH{1'b0}};
    
    // Wait for reset to finish
    @(negedge tb_n_rst);
    @(posedge tb_clk);
    
    // Example: load data with clock enable
    tb_en  = 1'b1;
    tb_inp = 8'hAA;
    @(negedge tb_clk);
    @(posedge tb_clk);
    
    tb_inp = 8'h55;
    repeat (3) @(posedge tb_clk);
    
    tb_en = 1'b0;             // disable loading
    tb_inp = 8'hFF;
    repeat (2) @(posedge tb_clk); // output should not change

    //------------------------
    // Test asynchronous reset during operation
    $display("\n--- Testing asynchronous reset during operation ---");
    tb_en  = 1'b1;
    tb_inp = 8'hF0;
    @(posedge tb_clk);
    tb_n_rst = 1'b0;           // trigger async reset mid-operation
    # (period/2);
    tb_n_rst = 1'b1;           // release reset
    @(posedge tb_clk);
    tb_inp = 8'h0F;
    @(posedge tb_clk);

    //------------------------
    // Display results
    $display("Time     tb_en   tb_inp   tb_out");
    $monitor("%0t   %b     %h      %h", $time, tb_en, tb_inp, tb_out);

    # (10*period);
    $stop;
end

endmodule
