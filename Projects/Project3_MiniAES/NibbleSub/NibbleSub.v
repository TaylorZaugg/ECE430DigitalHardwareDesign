//////////////////////////////////////////////////////////////////////////////////
// Module Name: NibbleSub
//
// Description:
//   Combinational S-box for mini-AES; maps a 4-bit value to its substituted nibble.
//
// Interface:
//   Inputs:
//     nibble_in  [3:0] : nibble to substitute
//   Outputs:
//     nibble_out [3:0] : substituted nibble 
//
//////////////////////////////////////////////////////////////////////////////////

module NibbleSub(
    input  [3:0] nibble_in,
    output reg [3:0] nibble_out
    );

    always @(*) begin
        case (nibble_in)
            4'h0: nibble_out = 4'he;    // 0 to 14
            4'h1: nibble_out = 4'h4;    // 1 to 4
            4'h2: nibble_out = 4'hd;    // 2 to 13
            4'h3: nibble_out = 4'h1;    // 3 to 1
            4'h4: nibble_out = 4'h2;    // 4 to 2
            4'h5: nibble_out = 4'hf;    // 5 to 15
            4'h6: nibble_out = 4'hb;    // 6 to 11
            4'h7: nibble_out = 4'h8;    // 7 to 8
            4'h8: nibble_out = 4'h3;    // 8 to 3
            4'h9: nibble_out = 4'ha;    // 9 to 10
            4'hA: nibble_out = 4'h6;    // 10 to 6
            4'hB: nibble_out = 4'hc;    // 11 to 12
            4'hC: nibble_out = 4'h5;    // 12 to 5
            4'hD: nibble_out = 4'h9;    // 13 to 9
            4'hE: nibble_out = 4'h0;    // 14 to 0
            4'hF: nibble_out = 4'h7;    // 15 to 7
            default: nibble_out = 4'h0; // Default case
        endcase
    end
endmodule
