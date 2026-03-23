/*  Mux Module that selects 1-4 outputs based on sel where sel is 2 bit input
**  Name convension made for the Binary to BCD modules, can easily be adjusted 
**  for a more generic version later. Was useful for making sure everything 
**  was setup
*/

module mux_4bit_2x4(units, tens, hunds, sel, y);

    input  [3:0] units;
    input  [3:0] tens;
    input  [3:0] hunds;
    input  [1:0] sel;
    output reg [3:0] y; //output

    always @(*) begin
        case (sel)
            2'b00: y = units;
            2'b01: y = tens;
            2'b10: y = hunds;
            2'b11: y = 4'b0000;
            default: y = 4'b0000;
        endcase
    end
endmodule
