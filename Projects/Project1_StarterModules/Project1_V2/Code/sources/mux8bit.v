`timescale 1ns / 1ps

// 8-to-1 MUX, parameterized width
module mux8bit #(parameter WIDTH = 8) (
    input  wire [WIDTH-1:0] in0,
    input  wire [WIDTH-1:0] in1,
    input  wire [WIDTH-1:0] in2,
    input  wire [WIDTH-1:0] in3,
    input  wire [WIDTH-1:0] in4,
    input  wire [WIDTH-1:0] in5,
    input  wire [WIDTH-1:0] in6,
    input  wire [WIDTH-1:0] in7,
    input  wire [2:0]       sel,  // 3-bit select
    output wire [WIDTH-1:0] y
);
    assign y = (sel == 3'b000) ? in0 :
               (sel == 3'b001) ? in1 :
               (sel == 3'b010) ? in2 :
               (sel == 3'b011) ? in3 :
               (sel == 3'b100) ? in4 :
               (sel == 3'b101) ? in5 :
               (sel == 3'b110) ? in6 :
                                 in7;
endmodule
