`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// This is the 'top' of the ALU project. 
// Everthing is connected together here minus the actual hardware. 
// The hardware will be 'attached' via a wrapper module one layer up from here
// There are 3(4) Inputs, and 2 outputs.
//
//  Should be parameterized for greater bit sizes. Default parameter WIDTH = 32
//
// INPUTS:
// Input A                  - From Register 4 bits?
// Input B                  - From Register 4 bits?
// Input Function Select    - From SW2-SW0  (Set this as generic 3 bit input)
// Input Rotate Select      - From SW3      (Set this as generic 1 bit input)
//                                        These could also be tied as a 4 
//                                        bit generic input and then split later
//                                        (hence the 3(4) inputs above)
//
// OUTPUTS:
// Output R                 - Function Mux output, for LEDs
// Output Carry/Borrow/Sign - Single bit out for 5th LED. 
// 
// 
// Components needed          Parameters    Arguments
//  External Modules
// [+] Adder                - # WIDTH       (a, b, cin, op, Ov_sgn)
// [+] TwosComp             - # WIDTH       (inp, op)
// [+] Subtractor           - # WIDTH       (pos, neg, op, carry)
// [+] Comparator           - # WIDTH       (A, B, EQ, GT, LT)
//
//   Internal Logic
// [+] AND                  - # WIDTH       (A, B, op)
// [+] OR                   - # WIDTH       (A, B, op)
// [+] XOR                  - # WIDTH       (A, B, op)
// [+] ShiftLeft            - # WIDTH       (A, op)
// [+] ShiftRight           - # WIDTH       (A, op)
//
//   Internal Route Handling
// [+] Ov/Sgn Mux           -               (add_cout, sub_cout, Ov/Sgn)
//      mux2bit             - # WIDTH       (a, b, sel, y)
// [+] SL/SR Mux            - # WIDTH       (A, B, muxsel, op)
//      mux2bit             - # WIDTH       (a, b, sel, y)mux2bit
// [+] Function Mux         - # WIDTH       (A, op)
//
//
//////////////////////////////////////////////////////////////////////////////////


module alu #(parameter WIDTH = 32) (
    //inputs
    input   [WIDTH-1:0] A,          //Input A
    input   [WIDTH-1:0] B,          //Input B
    input   [2:0]       FS,         //Function select
    input               RS,         //Rotate select for register shift direction
    //outputs
    output [WIDTH-1:0]  R,          //Main output register
    output              carry_sgn   // Sign or Carry bit
    );
    
    
    // [+] Adder                - # WIDTH   (a, b, cin, op, Ov_sgn) ==========
    
    wire    [WIDTH-1:0] adder_out;
    wire    adder_carry;
    wire    adder_cin = 1'b0;      //unused, placeholder for adder cin argument
    n_bit_adder     #(.WIDTH(WIDTH)) adder (
                    .a          (A), 
                    .b          (B), 
                    .cin        (adder_cin), 
                    .op         (adder_out), 
                    .Ov_sgn     (adder_carry)
                    );
    //========================================================================
    
    // [+] TwosComp             - # WIDTH   (inp, op) ========================
    
    wire    [WIDTH-1:0] twoscomp_out;
    n_bit_twos_comp #(.WIDTH(WIDTH)) twoscomp (
                    .inp        (A),
                    .op         (twoscomp_out)
                    );
    //========================================================================
    
    // [+] Subtractor           - # WIDTH   (pos, neg, op, carry) ============
    
    wire    [WIDTH-1:0] sub_out;
    wire    sub_sign;
    n_bit_sub       #(.WIDTH(WIDTH)) subtractor (
                    .pos         (A), 
                    .neg         (B), 
                    .op          (sub_out), 
                    .carry       (sub_sign)
                    );    
    //========================================================================
    
    // [+] Comparator           - # WIDTH   (A, B, EQ, GT, LT) ===============
    
    wire    compare_eq;
    wire    compare_gt;
    wire    compare_lt;
    wire    [WIDTH-1:0] compare_out;
    n_bit_compare   #(.WIDTH(WIDTH)) comparator (
                    .A           (A), 
                    .B           (B), 
                    .EQ          (compare_eq), 
                    .GT          (compare_gt), 
                    .LT          (compare_lt)
                    );
    assign compare_out = { {(WIDTH-3){1'b0}}, compare_gt, compare_eq, compare_lt };
    
    //========================================================================
    
    // [+] AND               # WIDTH        (A, B, op) =======================
    wire    [WIDTH-1:0] and_op;
    assign  and_op = A & B;
    //========================================================================
    
    // [+] OR                # WIDTH        (A, B, op) =======================
    wire    [WIDTH-1:0] or_op;
    assign  or_op = A | B;
    //========================================================================
    
    // [+] XOR               # WIDTH        (A, B, op) =======================
    wire    [WIDTH-1:0] xor_op;
    assign  xor_op = A ^ B;
    //========================================================================
    
    //Unsure if shift operations should wrap around. Currently they do not
    // eg. Should Right shift 0001 -> 1000. 
    // Currently, Right shift 0001 -> 0000 
    // [+] ShiftLeft         # WIDTH        (A, op) ==========================
    wire    [WIDTH-1:0] lshift_op;
    assign lshift_op = {A[WIDTH-2:0], 1'b0};
    //========================================================================
    
    // [+] ShiftRight        # WIDTH        (A, op) ==========================
    wire    [WIDTH-1:0] rshift_op;
    assign rshift_op = {1'b0, A[WIDTH-1:1]};
    //========================================================================
    
    //Shift Operations
    
    // Carry/sign selection
    // [+] Ov/Sgn Mux                        (add_cout, sub_cout, Ov/Sgn)
    // mux2bit             - # WIDTH         (a, b, sel, y)
    mux2bit         #(.WIDTH(1)) Ov_Sgn(    //WIDTH = 1 for carry and sign values
                    .a          (adder_carry),
                    .b          (sub_sign),
                    .sel        (FS[0]),            // Select from Adder or Subtract function choice
                                                    //  000 add 
                                                    //  001 subtract
                    .y          (carry_sgn)         //
                    );
    //========================================================================
    
    // Shift direction select
    // [+] SL/SR Mux         # WIDTH         (A, B, muxsel, op)
    // mux2bit             - # WIDTH         (a, b, sel, y)
    wire    [WIDTH-1:0] SL_SR_op;                   //Mux output
    mux2bit         #(.WIDTH(WIDTH)) SL_SR (
                    .a          (lshift_op),        // RS = 0
                    .b          (rshift_op),        // RS = 1
                    .sel        (RS),               // 0 Left shift, 1 Right shift
                    .y          (SL_SR_op)          //
                    );
                    
    //========================================================================
    
    // [+] Function Mux      # WIDTH         (A, op)
    // mux8bit             - # WIDTH         (a, b, sel, y)
    mux8bit         #(.WIDTH(WIDTH)) function_sel (
                    .in0        (adder_out),               // 000 adder
                    .in1        (sub_out),                 // 001 sub
                    .in2        (compare_out),             // 010 comparator
                    .in3        (twoscomp_out),            // 011 2s complement
                    .in4        (and_op),                  // 100 AND
                    .in5        (or_op),                   // 101 OR
                    .in6        (xor_op),                  // 110 XOR
                    .in7        (SL_SR_op),                // 111 ShiftLeft/ShiftRight Mux
                    .sel        (FS),                      // Select
                    .y          (R)         //Choice of 8
                    );
    //========================================================================
    
endmodule
