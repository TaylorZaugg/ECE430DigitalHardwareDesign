`timescale 1 ns/10 ps

// Comparator ROM for the Comp_mult_2bit module
// data output { 0, lt, gt, eq}
// addr {b1,b0,a1,a0} is how it's referenced

module comp_rom(ADDR, DATA );
    input  [3:0] ADDR;
    output reg [3:0] DATA;  // 4-bit output for LEDs

    always @(*) begin
        case (ADDR)
            4'b0000: DATA = 4'b0001; // 0==0
            4'b0001: DATA = 4'b0010; // 0<1
            4'b0010: DATA = 4'b0010; // 0<2
            4'b0011: DATA = 4'b0010; // 0<3
            4'b0100: DATA = 4'b0100; // 1>0
            4'b0101: DATA = 4'b0001; // 1==1
            4'b0110: DATA = 4'b0010; // 1<2
            4'b0111: DATA = 4'b0010; // 1<3
            4'b1000: DATA = 4'b0100; // 2>0
            4'b1001: DATA = 4'b0100; // 2>1
            4'b1010: DATA = 4'b0001; // 2==2
            4'b1011: DATA = 4'b0010; // 2<3
            4'b1100: DATA = 4'b0100; // 3>0
            4'b1101: DATA = 4'b0100; // 3>1
            4'b1110: DATA = 4'b0100; // 3>2
            4'b1111: DATA = 4'b0001; // 3==3
            default: DATA = 4'b0000;
        endcase
    end
endmodule
