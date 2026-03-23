`timescale 1ns / 1ps


module tb_n_bit_compare;


// Signal declarations
reg [3:0] tb_in1, tb_in2;   // inputs
                            
//outputs
wire w_EQ;                 // equal to out
wire w_GT;                 // greaterthan out
wire w_LT;                 // less than out

n_bit_compare #(.WIDTH(4)) comparator (
    .A      (tb_in1), //input 1
    .B      (tb_in2), //input 2
    .EQ     (w_EQ), // Equal output
    .GT     (w_GT), // Greater than output
    .LT     (w_LT)  // less than output
);


parameter period = 50;
integer i;

initial begin
    tb_in1  = 0;
    tb_in2  = 0;
    
    // Test all combinations of 4-bit values
    for (i = 0; i < 256; i = i + 1) begin
        {tb_in1, tb_in2} = i;  // pack into single counter
        #period;
    end

    #(period * 5);
    $stop; // or use $finish to end simulation
end



endmodule
