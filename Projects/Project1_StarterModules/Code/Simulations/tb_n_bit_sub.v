`timescale 1ns / 1ps


module tb_n_bit_sub;

// Signal declarations
reg [3:0] tb_in1, tb_in2;   // inputs
wire [3:0] tb_out;          // output
wire tb_sign;             // overflow/sign flag (c_out)


n_bit_sub #(.WIDTH(4)) uut(
    .pos    (tb_in1),
    .neg    (tb_in2),
    .op     (tb_out),
    .carry  (tb_sign)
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
