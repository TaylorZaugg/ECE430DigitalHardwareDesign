`timescale 1ns / 1ps


/* Inputs 8 bits, performs binary to BCD conversion via lookup tables.
** it used 7 c_rom modules, so there will be 7 different lookup tables implemented on the board
** I'm sure there would be a way to have each C module reference 1 lookuptable, but all things considered 
** it's not that much space.
**
** INPUTS: 
**  bin   -   8 bit binary number
** OUTPUTS:
**  op  -   10 bit output of the BCD conversion
**          format as follows:  P9 to P8 is hundreds, P7 to P4 is tens, and P3 to P0 units
**                       op =  {P9, P8, P7, P6, P5, P4, P3, P2, P1, P0}
*/
module BCD_8bit(bin, bcd);
    input wire [7:0] bin;
    output [9:0] bcd;

    wire [3:0] c1_out, c2_out, c3_out, c4_out, c5_out, c6_out, c7_out;

    // 7 C modules
    c_rom C1 (.ADDR({1'b0, bin[7:5]}), .DATA(c1_out));

    c_rom C2 (.ADDR({c1_out[2:0], bin[4]}), .DATA(c2_out));

    c_rom C3 (.ADDR({c2_out[2:0], bin[3]}), .DATA(c3_out));

    c_rom C4 (.ADDR({c3_out[2:0], bin[2]}), .DATA(c4_out));

    c_rom C5 (.ADDR({c4_out[2:0], bin[1]}), .DATA(c5_out));

    c_rom C6 (.ADDR({1'b0, c1_out[3], c2_out[3], c3_out[3]}), .DATA(c6_out));

    c_rom C7 (.ADDR({c6_out[2:0], c4_out[3]}), .DATA(c7_out));

    // Outputs
    assign bcd[9:0] = { c6_out[3],  // p9
                        c7_out[3],  // p8
                        c7_out[2],  // p7
                        c7_out[1],  // p6
                        c7_out[0],  // p5
                        c5_out[3],  // p4
                        c5_out[2],  // p3
                        c5_out[1],  // p2
                        c5_out[0],  // p1
                        bin[0]};    //p0

    
endmodule
