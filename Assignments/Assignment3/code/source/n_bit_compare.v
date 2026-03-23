`timescale 1ns / 1ps


/* n_bit_compare 
** The module compares two numbers A and B and generates three signals
** EQ if A = B
** GT if A > B
** LT if A < B
**
** Compares two unsigned integers.
** 2 inputs     A, B
** 3 outputs    EQ, GT, LT
** 
** Exactly 1 ouput must be 1, while other 2 must be 0
** 
** Iterative design through comparison cells. 1 cell for each nbit from inputs
** 
*/

module n_bit_compare #(parameter WIDTH = 32)(
    input  wire [WIDTH-1:0] A,
    input  wire [WIDTH-1:0] B,
    output wire EQ,
    output wire GT,
    output wire LT
);

    // Wires for chaining
    wire [WIDTH:0] eq_chain;
    wire [WIDTH:0] gt_chain;
    wire [WIDTH:0] lt_chain;

    // 'Default' case since should always have 1 output as a 1 and 2 as a 0
    assign eq_chain[0] = 1'b1;  // initial EQ = 1
    assign gt_chain[0] = 1'b0;  // initial GT = 0
    assign lt_chain[0] = 1'b0;  // initial LT = 0

    genvar i;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : cmp_cells
            comp_cell cmp_inst (
                .Ai      (A[WIDTH-1-i]),      // MSB-first
                .Bi      (B[WIDTH-1-i]),
                .EQ_in   (eq_chain[i]),
                .GT_in   (gt_chain[i]),
                .LT_in   (lt_chain[i]),
                .EQ_out  (eq_chain[i+1]),
                .GT_out  (gt_chain[i+1]),
                .LT_out  (lt_chain[i+1])
            );
        end
    endgenerate



    assign EQ = eq_chain[WIDTH];
    assign GT = gt_chain[WIDTH];
    assign LT = lt_chain[WIDTH];

endmodule
