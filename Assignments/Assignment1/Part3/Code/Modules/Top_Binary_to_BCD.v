/* Top module for Binary_to_BCD Zybo board implementation
** Uses 8 switches, 4 onboard, 4 from Pmod JE header extension.
** 
** There was a Binary_to_BCD regular module, but it was just calling the
** BCD_8bit module I made and seemed not needed.
*/ 

module Top_Binary_to_BCD(sw, btn, led);

    input  [7:0] sw;    // Binary input switches (Pmod JE / board switches)
    input  [1:0] btn;   // Push button selection PB1:PB0
    output [3:0] led;   // LED output for selected BCD digit

    // Internal signals
    wire [9:0] bcd;     		// Full BCD output from converter
    wire [3:0] selected_digit;  // Selected BCD digit for LED output

    // Instantiate BCD converter
    BCD_8bit u_bcd (
        .bin(sw),
        .bcd(bcd)
    );

    // Instantiate 4-bit 2x4 mux for LED selection
    mux_4bit_2x4 u_mux (
        .sel(btn),
        .units(bcd[3:0]),   		// Units
        .tens(bcd[7:4]),   			// Tens
        .hunds({2'b00, bcd[9:8]}),  // Hundreds added two zeros to the 
									// beginning since it expects 4 bits
        .y(selected_digit)  		//output
    );

    // Connect selected digit to LEDs
    assign led = selected_digit;

endmodule
