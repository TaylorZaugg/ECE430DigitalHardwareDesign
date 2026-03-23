`timescale 1ns / 1ps

/* Memory storage of truth table to act as the C module for BCD conversion
** Inputs a 4 bit number and outputs the algorithmic shift
*/

module c_rom(ADDR, DATA);
        input  [3:0] ADDR;  //a3a2a1a0
    output reg [3:0] DATA;  //s3s2s1s0

    always @(*) begin
    
        //truth table for the C module from the Double- Dabble Algorithm
        case (ADDR)
            4'b0000: DATA = 4'b0000;
            4'b0001: DATA = 4'b0001;
            4'b0010: DATA = 4'b0010;
            4'b0011: DATA = 4'b0011;
            4'b0100: DATA = 4'b0100;
            4'b0101: DATA = 4'b1000;
            4'b0110: DATA = 4'b1001;
            4'b0111: DATA = 4'b1010;
            4'b1000: DATA = 4'b1011;
            4'b1001: DATA = 4'b1100;
            4'b1010: DATA = 4'b1111;    //1111 treated as XXXX from truth table
            4'b1011: DATA = 4'b1111;
            4'b1100: DATA = 4'b1111;
            4'b1101: DATA = 4'b1111;
            4'b1110: DATA = 4'b1111; 
            4'b1111: DATA = 4'b1111;
            default: DATA = 4'b1111;
        endcase
    end
endmodule
