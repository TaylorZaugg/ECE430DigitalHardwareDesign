// Description:
// This is a basic design to test the OLED and write a custom message to the display.
// To complete this design, you will need to:
// - Replace the frequency divider with your own implementation.
// - Use the provided constraint file (the signal names should match for both versions of the Zybo board).
// - Use ASCII or a string to display your own message.


//Comments from updated Taylor Zaugg for assignment 4 reference

module oled_driver_synthesis_wrapper(
  output [3:0] ja_p, // PMOD Pins 1-4.
  output [3:0] ja_n, // PMOD Pins 7-10.
  input        clock,		//Max freq. is 12Mhz - Need to slow down system clock. (WOuld prob work on 10Mhz)
  input  [3:0] btn,		//Will prob need change for our design
  input  [3:0] sw,
  output [3:0] led
);

  wire clock_out;
  wire [(12 * 8) - 1:0] characters;

  // SPI Signals:
  (* mark_debug = "true" *) wire cs;
  (* mark_debug = "true" *) wire mosi;
  (* mark_debug = "true" *) wire sck;

  // PMOD Signals:
  (* mark_debug = "true" *) wire dc;
  (* mark_debug = "true" *) wire res;
  (* mark_debug = "true" *) wire vccen;
  (* mark_debug = "true" *) wire pmoden;

  assign ja_p = {sck,    1'b0,  mosi, cs};
  assign ja_n = {pmoden, vccen, res,  dc};

  // Replace this with your own frequency divider.
  frequency_divider #(
    .CLOCK_FREQ  (125000000),
    .OUTPUT_FREQ (  5000000)
  ) fd0 (
    .clock     (clock    ),
    .reset_n   (~btn[0]  ),
    .clock_out (clock_out)
  );

  // OLED Driver:
  oled_driver #(
    .CLOCK_FREQUENCY (5000000) // Must be slower than 12 MHz.
  ) oled (

    // System Signals:
    .clock     (clock_out),
    .reset_n   (~btn[1]  ),		//Note low active reset, need edge to pulse module here

    // SPI:
    .cs  (cs  ), // PMOD Pin 1.
    .mosi(mosi), // PMOD Pin 2.
    .sck (sck ), // PMOD Pin 4.

    // OLED Signals:
    .dc       (dc    ), // PMOD Pin 7.
    .res      (res   ), // PMOD Pin 8.
    .vccen    (vccen ), // PMOD Pin 9.
    .pmoden   (pmoden), // PMOD Pin 10.

    // Done Signals:
    .init_done      (led[0]),
    .characters_done(led[1]),

    .characters      (characters),		//Character set going to use for design. 12 characters in ASCII. Needs to be 8 bit, convert to BCD. Create module binary to BCD (OR reuse old one)
    .characters_valid(btn[2])

  );

  // Assign the character array to some test values.
  assign characters = (sw[0]) ?
    // Message: *DISPENSED*									// KEY: Message needs to be 12 characters else it would shift things around?
    // A few characters have been replaced with spaces. Fill these in to correct the message.
    "*DISPENSED* " // Make sure to leave spaces on the end, otherwise your message will be shifted to the right.
    :
    // Message: COST: $X.00
    // Where X is the input value on SW[3:1].
    // Zero is 0x30 in ASCII. The switch value is added to the value of zero to display the value on the switches.
    // This will only work if BCD is used, since ':' comes after 0 through 9 in ASCII.
    // Consult the ASCII table for more tricks like this.
    {"COST: $", ("0" + sw[3:1]), ".00 "};

endmodule
