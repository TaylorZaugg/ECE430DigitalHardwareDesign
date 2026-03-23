`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Taylor Zaugg
// 
// Create Date: 11/07/2025 10:20:54 AM
// Design Name: 
// Module Name: soda_machine_wrapper_fsm
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// Module handles the finite state machine logic for the soda machine wrapper 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
// 
//////////////////////////////////////////////////////////////////////////////////

module soda_machine_wrapper_fsm(
    input  wire         clk,        // Input clock
    input  wire         nrst,       // active-low reset button
    input  wire         c,          // coin confirm button
    input  wire         ccost,      // Confirm Cost of Soda button
    input  wire         d_in,       // Dispense ready flag
    
    // OLED FLAGS + soda_machine_FSM Flags
    output reg          nrst_out,   // Reset flag
    output reg          c_cost,     // Confirm Cost Flag 
    output reg          c_coin,     // Raise confirm coin flag
    output reg          d,          // Dispense signal
    output reg          ready,      // Ready signal
    output reg          total,       // Show current coin totals
    
    output reg          oled_update //signal OLED to refresh
);
    
    reg [7:0] state;       // current state
    reg [7:0] next_state;  // next state

    // Define states (ONE-HOT ENCODING)
    localparam  INIT        = 8'b00000001,   // Initialize
                WAIT        = 8'b00000010,   // Wait
                CCOIN       = 8'b00000100,   // Confirm Coin
                TOT         = 8'b00001000,   // Show total (FIXED!)
                CCOST       = 8'b00010000,   // Confirm Cost
                DISP        = 8'b00100000,   // Dispense
                DISPCLEAR   = 8'b01000000,   // Clear DISP
                DISP2       = 8'b10000000;   // Show DISP again
                
    // State Register with asynchronous reset
    always @(posedge clk or negedge nrst) begin : STATE_REGISTER
        if (!nrst)
            state <= INIT;
        else
            state <= next_state;
    end

    // Next State Logic (COMBINATIONAL)
    always @(state or c or ccost or d_in) begin : Next_State_Logic
        next_state = state;  // Default: stay in current state
        
        case(state)
            INIT: begin
                next_state = WAIT;
            end
            
            WAIT: begin
                if (d_in)
                    next_state = DISP;
                else if (c)
                    next_state = CCOIN;
                else if (ccost)
                    next_state = CCOST;
                else
                    next_state = WAIT;
            end
            
            CCOIN: begin
                next_state = TOT;
            end  
                  
            TOT: begin
                next_state = WAIT;
            end
                  
            CCOST: begin
                next_state = WAIT;
            end    
                              
            DISP: begin
                next_state = DISPCLEAR; 
            end 
                  
            DISPCLEAR: begin
                next_state = DISP2;
            end
            
            DISP2: begin
                next_state = WAIT;
            end
                  
            default: begin
                next_state = INIT;
            end
        endcase
    end

    // OUTPUT LOGIC (MOORE - outputs depend only on state)
    always @(state) begin : Output_Logic
        // Default outputs (prevents latches)
        d        = 1'b0;
        c_coin   = 1'b0;
        c_cost   = 1'b0;
        nrst_out = 1'b0;    //Set reset
        ready    = 1'b0;
        total    = 1'b0;
        oled_update =1'b0; 
        
        case (state)
            INIT: begin
                nrst_out = 1'b0; // Set reset
                d        = 1'b0;
                c_coin   = 1'b0;
                c_cost   = 1'b0;
                ready    = 1'b0;
                total    = 1'b0;
                oled_update =1'b1;
            end
            
            WAIT: begin
                d        = 1'b0;
                c_coin   = 1'b0;
                c_cost   = 1'b0;
                nrst_out = 1'b1;
                ready    = 1'b1; //Show READY on OLED
                total    = 1'b0;
                oled_update =1'b1;
            end
            
            CCOIN: begin
                d        = 1'b0;
                c_coin   = 1'b1;    //Coin was dispensed, show single coins value on OLED
                c_cost   = 1'b0;
                nrst_out = 1'b1;    
                ready    = 1'b0;
                total    = 1'b0;
                oled_update =1'b1;
            end
            
            TOT: begin
                d        = 1'b0;
                c_coin   = 1'b0;
                c_cost   = 1'b0;
                nrst_out = 1'b1;
                ready    = 1'b0;
                total    = 1'b1;    //Show TOTAL coin value on OLED
                oled_update =1'b1;
            end
                
            CCOST: begin
                d        = 1'b0;
                c_coin   = 1'b0;
                c_cost   = 1'b1;    // Show confirmed COST on OLED
                nrst_out = 1'b1;
                ready    = 1'b0;
                total    = 1'b0;
                oled_update =1'b1;
            end
            
            DISP: begin
                d        = 1'b1;    //Show DISPENSE on OLED
                c_coin   = 1'b0;
                c_cost   = 1'b0;
                nrst_out = 1'b1;
                ready    = 1'b0;
                total    = 1'b0;
                oled_update =1'b1;
            end
            
            DISPCLEAR: begin
                d        = 1'b0;    // Clear DISPENSE on OLED
                c_coin   = 1'b0;
                c_cost   = 1'b0;
                nrst_out = 1'b1;
                ready    = 1'b0;
                total    = 1'b0;
                oled_update =1'b1;
            end
            
            DISP2: begin
                d        = 1'b1;    //Show DISPENSE on OLED
                c_coin   = 1'b0;
                c_cost   = 1'b0;
                nrst_out = 1'b1;
                ready    = 1'b0;
                total    = 1'b0;
                oled_update =1'b1;
            end
                
            default: begin
                d        = 1'b0;
                c_coin   = 1'b0;
                c_cost   = 1'b0;
                nrst_out = 1'b0;    //DEFAULT case set as reset
                ready    = 1'b0;
                total    = 1'b0;
                oled_update =1'b0;
            end
        endcase 
    end
    
endmodule