//////////////////////////////////////////////////////////////////////////////////
// Module Name: shiftRow
//
// Description: 
//  Combinatorial module that performs the ShiftRow step in mini-AES
//
// Operation Steps:
//  1. Row 0: No shift
//  2. Row 1: Shift by 1 byte
//  3. Row 2: Shift by 2 bytes
//  4. Row 3: Shift by 2 bytes
//
// In mini-AES, the state is represented as a 2x2 matrix of nibbles:
//  Input state:
//  [ b_0  b_1 ]
//  [ b_2  b_3 ]
//
// Output state:
//  [ b_0  b_1 ]
//  [ b_3  b_2 ]
//
// After the ShiftRow operation, the state becomes:
//  c_0 = b_0 and c_2 = b_2
//  c_1 = b_3 and c_3 = b_1
//
//  [c_0  c_1 ]
//  [c_2  c_3 ]
//
//////////////////////////////////////////////////////////////////////////////////

module shiftRow(
    input  [15:0] state_in,   // input
    output [15:0] state_out   // output
    );
    assign state_out = {state_in[15:12], // s0 stays put
                        state_in[3:0],   // s3 moves to row1,col0
                        state_in[7:4],   // s2 stays in row0,col1
                        state_in[11:8]}; // s1 moves to row1,col1
endmodule
