`timescale 1ns/1ps
/* Testbench for ALU
** Verifies all 8 function select operations.
** Includes basic tests + critical edge/boundary tests.
*/

module tb_alu;

    parameter WIDTH  = 4;
    parameter PERIOD = 50;

    // DUT signals
    reg  [WIDTH-1:0] tb_A;
    reg  [WIDTH-1:0] tb_B;
    reg  [2:0]       tb_FS;
    reg              tb_RS;
    wire [WIDTH-1:0] tb_R;
    wire             tb_carry_sgn;

    // Instantiate DUT
    alu #(.WIDTH(WIDTH)) uut (
        .A(tb_A),
        .B(tb_B),
        .FS(tb_FS),
        .RS(tb_RS),
        .R(tb_R),
        .carry_sgn(tb_carry_sgn)
    );
    
//
// Task: run_case
// Purpose: Apply a pair of test vectors to the ALU for a specific function select (FS) 
//          and optional shift direction (RS), then display the results. 
// Inputs:
//    fs_val - 3-bit function select value (0-7) to choose ALU operation
//    A1, B1 - First pair of 4-bit inputs to test
//    A2, B2 - Second pair of 4-bit inputs to test
//    RS     - 1-bit rotate/shift select for shift operations
// Behavior:
//    1. Maps FS to a string for display.
//    2. Assigns the inputs and RS to the DUT.
//    3. Waits one PERIOD and displays the results for the first input pair.
//    4. Applies the second input pair, waits one PERIOD, and displays the results.
//
task run_case(input [2:0] fs_val, input [3:0] A1, B1, A2, B2, input RS);
    reg [63:0] op_name;
    begin
        case(fs_val)
            3'b000: op_name = "ADD";
            3'b001: op_name = "SUB";
            3'b010: op_name = "COMP";
            3'b011: op_name = "2COMP";
            3'b100: op_name = "AND";
            3'b101: op_name = "OR";
            3'b110: op_name = "XOR";
            3'b111: op_name = "SHIFT";
            default: op_name = "UNK";
        endcase

        tb_FS = fs_val;
        tb_RS = RS;

        tb_A = A1; tb_B = B1; #PERIOD;
        $display("FS=%03b (%s) | RS=%b | A=%04b B=%04b | R=%04b | carry/s=%b", tb_FS, op_name, tb_RS, tb_A, tb_B, tb_R, tb_carry_sgn);

        tb_A = A2; tb_B = B2; #PERIOD;
        $display("FS=%03b (%s) | RS=%b | A=%04b B=%04b | R=%04b | carry/s=%b", tb_FS, op_name, tb_RS, tb_A, tb_B, tb_R, tb_carry_sgn);

    end
endtask

    initial begin
        $display("---- Starting ALU functional verification ----");
        
        //==========================
        // BASIC TEST CASES
        //==========================
        // Arithmetic
      //run_case(3'b FS, 4'b A1 ,  4'b B1, 4'A2   , 4'b B2,  RS) -- Run case usage 
        
        run_case(3'b000, 4'b0011, 4'b0101, 4'b1010, 4'b1111, 1'b0); // ADD              Expected: 1000, 1_1001
        run_case(3'b001, 4'b1001, 4'b0011, 4'b1111, 4'b0000, 1'b0); // SUB				Expected: 0110, 1111
        run_case(3'b010, 4'b0101, 4'b0101, 4'b0011, 4'b0111, 1'b0); // COMP				Expected: 0010, 0001 	
																		//Comparator output format: 0, GT, EQ, LT
																		
        run_case(3'b011, 4'b0001, 4'b0000, 4'b0101, 4'b0000, 1'b0); // 2s complement	Expected: 1111, 1011
        run_case(3'b100, 4'b1010, 4'b0101, 4'b1111, 4'b1111, 1'b0); // AND				Expected: 0000, 1111
        run_case(3'b101, 4'b1010, 4'b0101, 4'b1111, 4'b1111, 1'b0); // OR				Expected: 1111, 1111
        run_case(3'b110, 4'b1010, 4'b0101, 4'b1111, 4'b1111, 1'b0); // XOR				Expected: 1111, 0000
        run_case(3'b111, 4'b1000, 4'b0000, 4'b0010, 4'b0000, 1'b0); // Shift left		Expected: 0000, 0100
        run_case(3'b111, 4'b1000, 4'b0000, 4'b0010, 4'b0000, 1'b1); // Shift right		Expected: 0100, 0001

        $display("---- ALU functional test cases completed ----");
        //==========================
        // CRITICAL EDGE CASES
        //==========================
        // Arithmetic Overflow
         $display("---- Starting ALU critical test cases ----");
        // Arithmetic overflow / underflow
        run_case(3'b000, 4'b1111, 4'b0001, 4'b1000, 4'b1000, 1'b0); // ADD overflow				Expected: 1_0000, 1_000
        run_case(3'b001, 4'b0000, 4'b0001, 4'b1000, 4'b0001, 1'b0); // SUB underflow			Expected: 1_0001, 0111
        
        // Comparator boundaries
        run_case(3'b010, 4'b0000, 4'b0000, 4'b1111, 4'b1111, 1'b0); // equality at 0 and 15		Expected: 0010, 0010
        run_case(3'b010, 4'b0001, 4'b0010, 4'b1110, 4'b1101, 1'b0); // A<B, A>B edge			Expected: 0001, 0100
        
        // Two's complement edge
        run_case(3'b011, 4'b0000, 4'b0000, 4'b1000, 4'b0000, 1'b0); // zero, MSB set			Expected: 0001, 1110
        
        // Logic extremes
        run_case(3'b100, 4'b1111, 4'b0000, 4'b0000, 4'b1111, 1'b0); // AND edge					Expected: 0000, 0000
        run_case(3'b101, 4'b1111, 4'b0000, 4'b0000, 4'b1111, 1'b0); // OR edge					Expected: 1111, 1111
        run_case(3'b110, 4'b1111, 4'b1111, 4'b0000, 4'b0000, 1'b0); // XOR edge					Expected: 0000, 0000
        
        // Shift edge: MSB/LSB propagation
        run_case(3'b111, 4'b1000, 4'b0000, 4'b0001, 4'b0000, 1'b0); // shift left edge			Expected: 0000, 0010
        run_case(3'b111, 4'b1000, 4'b0000, 4'b0001, 4'b0000, 1'b1); // shift right edge			Expected: 0100, 0000


        $display("---- ALU critical test cases completed ----");
        $stop;
    end

endmodule
