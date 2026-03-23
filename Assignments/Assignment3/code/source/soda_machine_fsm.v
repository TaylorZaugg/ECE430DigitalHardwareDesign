`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Taylor Zaugg
// 
// Create Date: 11/04/2025 07:18:26 PM
// Design Name: 
// Module Name: soda_machine_fsm
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 	MOORE based FSM for the soda_machine design.
//	It has 4 states: INIT, WAIT, ADD, and Disp
//	INIT:
//		This is the default state that gets ran on reset.
//		it sends flags to the datapath to reset any coin and cost values to 0.
//	WAIT:
//		The wait state is where nothing happens. It just keeps all values steady
//		until the state changes from user input
//	ADD:
//		This state happens when a coin value is dispensed into the soda_machine. 
//		It processes adding the coin to the total before returning to the WAIT state
//	DISP:
//		When the total value of coins inserted is equal to or greater than the soda cost
//		then the FSM will move to the DISP state where it will raise a dispense flag and 
//		reset the soda_machine.
//
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// This module should contain the FSM design in three procedural blocks: 
//
// fsm_register
// next_state_logic
// output_logic

//////////////////////////////////////////////////////////////////////////////////

//High level

// Delcare locar register tot

// Init state: set d = 0, tot = 0

// Wait state: wait for coin
//      if see coin, go to Add state

// Add state: update total value
//      tot = tot + a
//              remember a is present coin's value
//      go to Wait state

// in Wait state -> Set tot >= s, go to Disp state

//in Disp state - Set D = 1 (dispense soda)
//      return to Init state

module soda_machine_fsm (
    input  wire       clk,
    input  wire       nrst,      // active-low reset
    input  wire       c,          // coin detected 
    input  wire       tot_lt_s,   // from datapath: tot < s, essentially comparator output. Total less than cost
                                  // so should be 1 until total is equal to or greater than cost
    output reg        d,          // dispense
    output reg        tot_ld,     // total load, flags datapath to use adder and calculate new tot
    output reg        tot_clr     // total clear, flags to reset total to 0 in datapath
);
    
reg [3:0] state;       // current state
reg [3:0] next_state;  // next state
// Define states
parameter       INIT = 4'b0001,
                WAIT = 4'b0010,
                ADD  = 4'b0100,
                DISP = 4'b1000;
                
// State Register clock with asynchronous reset
always @(posedge clk or negedge nrst) 
begin: STATE_REGISTER
    if (!nrst)      //low active reset
        state <= INIT;
    else
        state <= next_state;
end

// MAIN STATE MACHINE LOGIC

always@ (state, c, tot_lt_s)            // a_in and b_in are inputs
    begin: Next_State_Logic
    next_state = state;                 // cover initial assignment, hopefully removes a latch I had
    
        case(state)
            INIT: next_state = WAIT;
            
            WAIT: begin
                if(!tot_lt_s)           //if total is not less than cost, then proceed to dispense state
                    next_state = DISP;              // Note: This takes priority over incoming coins    
                else if(c)              //If coin deposited, move to ADD state
                    next_state = ADD;    
                else                    //Default, back to wait state
                    next_state = WAIT;
                  end
                  
            ADD: begin                  // In add state, add coin to total, set next state back to WAIT
                next_state = WAIT;  
                  end
            
            DISP: begin                 //Coins match or exceed the cost. Flag dispense d and reset system to INIT
                next_state = INIT;
                  end
            
            default: next_state = INIT; // default, go to init state
        endcase
end

// OUTPUT LOGIC

always@ (state)
begin
    case    (state)
        INIT: begin // Clear total and reset d flag
            tot_ld  = 1'b0;     // Don't add
            tot_clr = 1'b1;     // Flag total clear
            d       = 1'b0;     // Don't dispense
        end
        WAIT: begin
            // idle, wait for coin or tot>=s
            tot_ld  = 1'b0;     // Don't add
            tot_clr = 1'b0;     // Don't clear
            d       = 1'b0;     // Don't Dispense
        end
        ADD: begin
            // load tot with tot + a
            tot_ld  = 1'b1;     // Flag load total
            tot_clr = 1'b0;     // Don't clear
            d       = 1'b0;     // Don't dispense
        end
        DISP: begin
            tot_ld  = 1'b0;     // Dont calculate coins
            tot_clr = 1'b1;     // Clear here? Or just in INIT?
            d       = 1'b1;     // Flag disperse
        end
        default: begin  //Safe state, make sure nothing changes, same as wait
            tot_ld  = 1'b0;     // Don't add
            tot_clr = 1'b0;     // Don't clear
            d       = 1'b0;     // Don't dispense
        end
   endcase 
end

endmodule
