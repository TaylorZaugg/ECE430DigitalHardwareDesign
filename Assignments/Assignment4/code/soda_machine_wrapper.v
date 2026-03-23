`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/07/2025 11:11:56 AM
// Design Name: 
// Module Name: soda_machine_wrapper
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 

/*
PB0: Ative-low Reset
    Variable: nrst, n_rst
PB1: Accumulate soda price using values form SW2-SW0; each press adds the selected value
    Variable: 
PB2: Deposit coin value using SW2-SW0; each press transfers the value to the FSM
    Variable:
BP3: Confirm soda price and deliver to FSM 
    Variable: s
SW0: Represents 5c
SW1: Represents 10c
SW2: Represents 25c
SW3: Mode Selector: 1= Price Mode, = Coin Entry Mode
LEDs: Use freely for debugging.

OLED Display Behavior:
After reset the OLED will Display "Ready"
After setting soda price OLED will Display: "Cost $ xx.xx" 
After each coin deposit the OLED will Display: "xx Cents"
After soda is dispensed the OLED will Flash "DISPENSED" twice
*/


//////////////////////////////////////////////////////////////////////////////////


module soda_machine_wrapper(
  //OLED output pins
  output [3:0] ja_p, // PMOD Pins 1-4.
  output [3:0] ja_n, // PMOD Pins 7-10.
  
  //INPUTS
  input        sysclk,  //SYSTEMCLOCK
  
  input  [3:0] btn,     //PUSHBUTTONS
                        // btn[0]   Active-low Reset (use ~btn[0] for modules)
                        // btn[1]   Accumulate soda price   from SW2-SW0
                        // btn[2]   Deposite coin value     from SW2-SW0
                        // btn[3]   Confirm total soda price, send to FSM

  input  [3:0] sw,      //SWITCHES
                        // sw[0]    Represents 5c
                        // sw[1]    Represents 10c
                        // sw[2]    Represents 25c
                        // sw[3]    Mode selector: 1 = Price Mode, 0 = Coin Entry Mode
                        // 

  output [3:0] led      //LEDs          - unused
);

    wire oled_update;
    //Wires for converting button press to clock cycles
    //   btn[1], btn[2], btn[3]
    wire pb1_en, pb2_en, pb3_en;
    
    wire d_en;
    
    wire [7:0] w_soda_price, w_coin_value, w_soda_dollars, w_soda_cents,
            w_coin_dollars, w_coin_cents;
    
    
    sw_edge_to_pulse pb1_pulse( // btn[1] Accumulate soda price   from SW2-SW0
        .clk        (sysclk),
        .nrst       (~btn[0]),
        .sw_in      (btn[1]),
        .pulse_out  (pb1_en)
    );
    
    sw_edge_to_pulse pb2_pulse( // btn[2] Deposite coin value     from SW2-SW0
        .clk        (sysclk),
        .nrst       (~btn[0]),
        .sw_in      (btn[2]),
        .pulse_out  (pb2_en)
    );
    
    sw_edge_to_pulse pb3_pulse( // btn[3] Confirm total soda price, send to FSM
        .clk        (sysclk),
        .nrst       (~btn[0]),
        .sw_in      (btn[3]),
        .pulse_out  (pb3_en)
    ); 
    
    sw_edge_to_pulse d_pulse( // btn[3] Confirm total soda price, send to FSM
        .clk        (sysclk),
        .nrst       (~btn[0]),
        .sw_in      (d),
        .pulse_out  (d_en)
    ); 

    //////////////////////////////////////////////////////////////////////////////
    wire [7:0] tot_out;
    wire d;

    //OUTPUT REGS FOR soda_machine_wrapper_fsm
    wire wrapper_nrst;   //flag output from wrapper_fsm to FSM showing reset
    wire c_costf;        //Confirm coin cost flag
    wire c_coinf;        //Confirm coin deposite flag 
    wire df;             //Flag for DISPENSED from wrapper FSM
    wire w_total, w_ready;  //Flags for FSM to OLED Message hanlder
    //////////////////////////////////////////////////////////////////////////////
    
    // OLED DRIVER HANDLING with clock divider
    wire clock_out;
    wire [(12 * 8) - 1:0] characters;

    // SPI Signals:
    (* mark_debug = "false" *) wire cs;
    (* mark_debug = "false" *) wire mosi;
    (* mark_debug = "false" *) wire sck;
    
    // PMOD Signals:
    (* mark_debug = "false" *) wire dc;
    (* mark_debug = "false" *) wire res;
    (* mark_debug = "false" *) wire vccen;
    (* mark_debug = "false" *) wire pmoden;
    
    assign ja_p = {sck,    1'b0,  mosi, cs};
    assign ja_n = {pmoden, vccen, res,  dc};

    //Clock divider for OLED driver
    freq_divider_one_pulse #(.DIV_FACTOR(13)) clkdiv_inst ( // Div by 13 to almost 10MHz Clock.
        .sys_clk(sysclk),
        .nrst(~btn[0]),
        .pulse_out(clock_out)
    );
   
     // OLED Driver:
    oled_driver #(
        .CLOCK_FREQUENCY (9615385) // Must be slower than 12 MHz. 9.6MHZ from DIV_FACTOR(13)
        ) oled (
        
        // System Signals:
        .clock     (clock_out),
        .reset_n   (~btn[0]  ),
        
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
        
        .characters      (characters),  // From OLED Message handler
        .characters_valid(oled_update)  // From OLED Message handler
    );
    
//////////////////////////////////////////////////////////////////////////////////

    // Top module of Soda_machine internal modules
    soda_machine_top sodamach (
        .clk(sysclk),
        .nrst(~btn[0]),              // reset
        .c(pb2_en),                  // Coin flag from wrapper FSM
        
        .a(w_coin_value),            // 8bit value in for either coin or sodacost
        .s(w_soda_price),            // 8bit Price from data handler
        
        .d(d),                      // Output dispense flag
        .tot_out(tot_out)           // Unusded - for debugging
    );
    
    // Handles final coin/cost calculations
    soda_machine_wrapper_data data_inst(
        .clk         (sysclk),
        .nrst        (~btn[0]),         // reset
        .c           (pb2_en),          // Coin button
        .s           (pb1_en),          // Price accumulate button
        .s_conf      (pb3_en),          // Price confirm button
        .sw          (sw[3:0]),         // [mode, 25c, 10c, 5c] mode = 1 : price, mode = 0: coin
        
        .soda_price  (w_soda_price),    // Both need to go to soda_machine_top
        .coin_value  (w_coin_value),    
        
        .soda_dollars   (w_soda_dollars),   // For OLED Message handler
        .soda_cents     (w_soda_cents),     
        .coin_dollars   (w_coin_dollars),   
        .coin_cents     (w_coin_cents)      
    );  
    
    oled_message_handler oled_msg_handle (
        .clk(sysclk),
        .nrst(~btn[0]),                             // Reset, show READY
        .changeoledstate({d_en, pb2_en, pb3_en}),   // Dispense, Coin, Cost
        
        // Inputs from data handler
        .coin_dollars(w_coin_dollars),
        .coin_cents(w_coin_cents),
        .soda_dollars(w_soda_dollars),
        .soda_cents(w_soda_cents),
        
        // 96-bit output (12 ASCII characters)
        .oled_msg(characters),                      // Goes to OLED Driver
        
        .oled_update(oled_update)                   // Tells OLED Driver to update display
    );
    
    // FSM that controls soda_machine_top and OLED behavior
    soda_machine_wrapper_fsm sodamachinewrapperfsm(
    //INPUTS
    .clk        (sysclk),       // Input clock, sysclk should be fine
    .nrst       (~btn[0]),      // reset in
    .c          (pb2_en),       // coin confirm button
    .ccost      (pb3_en),       // Confirm Cost of Soda button
    .d_in       (d),            // Dispense ready flag
    
    //OUTPUTS OLED FLAGS + soda_machine_FSM Flags
    .nrst_out   (wrapper_nrst),     // Reset flag. Indicates reset button was pressed for message handler
                                    // Show "RESET" on OLED
                                    // DEFAULT IS 1, IT PULLS ITSELF LOW ON RESET GOING FROM 1 TO 0!!
                                    
    .c_cost     (c_costf),          // Confirm Cost Flag - Update Soda Cost - Separate from soda_fsm
    .c_coin     (c_coinf),          // Raise confirm coin flags, OLED show dispensed coin value
    .d          (df),               // Flash "DISPENSED" on OLED twice OLED flag? Could use flag from soda_machine_top
    .ready      (w_ready),          // OLED flag to show "READY"
    .total      (w_total),           //OLED flag to show total coin value
    .oled_update (fsm_oled_update)
    );

endmodule
