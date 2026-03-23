`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// The twos comp block takes in n bit input and outputs the 2s complement of it as an output
// It does this through an OR XOR block repeated pattern.
// 
// Input must be at least 2 bits.
//////////////////////////////////////////////////////////////////////////////////

module n_bit_twos_comp #(parameter WIDTH = 32) (
    input  [WIDTH-1:0] inp, //nbit input
    output [WIDTH-1:0] op   //nbit output
);
    wire [WIDTH-1:0] temp_out;  //storage for final output from generate, might not need

    // bit 0
    assign temp_out[0] = inp[0];

    // bit 1
    assign temp_out[1] = inp[0] ^ inp[1];

    // generate logic for bits 2..WIDTH
    genvar i;
    generate
        for (i = 2; i < WIDTH; i = i + 1) begin : twos_comp_gen
            wire temp1, temp2;
            assign temp2        = temp_out[i-1] | inp[i-1];
            assign temp1        = temp2 ^ inp[i];
            assign temp_out[i]  = temp1;    // Could probably just do "assign op[i] = temp1;" but I like having the main output
                                            // be all set at the same time idk.
        end
    endgenerate

    // assign final output
    assign op = temp_out;

endmodule
