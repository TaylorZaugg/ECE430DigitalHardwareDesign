`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/10/2025 08:51:12 PM
// Design Name: 
// Module Name: oled_message_handler_simple
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
//  Takes in pulse from pushbuttons to determine what to update the OLED to
//  Originally was more involved, but ran into timing issues trying to delay
//  to show specific states. 
//  Likewise, this currently doesn't flash DISPENSE twice
//////////////////////////////////////////////////////////////////////////////////

module oled_message_handler (
    input   wire        clk,
    input   wire        nrst,               // Show READY
    input   wire [2:0]  changeoledstate,    // [Dispense, Coin, Cost]
    
    // Inputs from data
    input   wire [7:0]  coin_dollars,
    input   wire [7:0]  coin_cents,
    input   wire [7:0]  soda_dollars,
    input   wire [7:0]  soda_cents,
    
    // Output to OLED driver (12 ASCII characters)
    output reg  [95:0] oled_msg,
    output reg         oled_update //tells oled driver to refresh
);
    
    // Easier for me to read with each character segmented like this
    reg [7:0]   msg_char_0;
    reg [7:0]   msg_char_1;
    reg [7:0]   msg_char_2;
    reg [7:0]   msg_char_3;
    reg [7:0]   msg_char_4;
    reg [7:0]   msg_char_5;
    reg [7:0]   msg_char_6;
    reg [7:0]   msg_char_7;
    reg [7:0]   msg_char_8;
    reg [7:0]   msg_char_9;
    reg [7:0]   msg_char_10;
    reg [7:0]   msg_char_11;

    // ASCII constants
    localparam [7:0] SPACE  = 8'd32;  
    localparam [7:0] DOLLAR = 8'd36;  
    localparam [7:0] DOT    = 8'd46;  
    localparam [7:0] ZERO   = 8'd48;  

    // Binary to BCD converters
    wire [9:0] coin_bcd;
    wire [9:0] soda_bcd;

    BCD_8bit u_coin_bcd (
        .bin(coin_cents),
        .bcd(coin_bcd)
    );

    BCD_8bit u_soda_bcd (
        .bin(soda_cents),
        .bcd(soda_bcd)
    );

    // Extract tens and ones from BCD outputs
    wire [3:0] coin_cent_ones  = coin_bcd[3:0];
    wire [3:0] coin_cent_tens  = coin_bcd[7:4];
    
    wire [3:0] soda_cent_ones  = soda_bcd[3:0];
    wire [3:0] soda_cent_tens  = soda_bcd[7:4];
    
    // Message generation
    always @(posedge clk or negedge nrst) begin
        if (!nrst) begin            //RESET state
            msg_char_0  <= SPACE;
            msg_char_1  <= SPACE;
            msg_char_2  <= SPACE;
            msg_char_3  <= 8'd82;  // R
            msg_char_4  <= 8'd69;  // E
            msg_char_5  <= 8'd65;  // A
            msg_char_6  <= 8'd68;  // D
            msg_char_7  <= 8'd89;  // Y
            msg_char_8  <= SPACE;
            msg_char_9  <= SPACE;
            msg_char_10 <= SPACE;
            msg_char_11 <= SPACE;
            
            oled_update <= 1;
        end 
        
        else begin
            if (changeoledstate[2]) begin   //d from soda_machine_top, dispense state
                // "DISPENSING.."
                msg_char_0  <= 8'd68; // D
                msg_char_1  <= 8'd73; // I
                msg_char_2  <= 8'd83; // S
                msg_char_3  <= 8'd80; // P
                msg_char_4  <= 8'd69; // E
                msg_char_5  <= 8'd78; // N
                msg_char_6  <= 8'd83; // S
                msg_char_7  <= 8'd73; // I
                msg_char_8  <= 8'd78; // N
                msg_char_9  <= 8'd71; // G
                msg_char_10 <= DOT;
                msg_char_11 <= DOT;
                oled_update <= 1;
                // Wait 1 sec   TODO
                
//                msg_char_0  <= SPACE;
//                msg_char_1  <= SPACE;
//                msg_char_2  <= SPACE;
//                msg_char_3  <= SPACE; 
//                msg_char_4  <= SPACE; 
//                msg_char_5  <= SPACE;  
//                msg_char_6  <= SPACE; 
//                msg_char_7  <= SPACE; 
//                msg_char_8  <= SPACE;
//                msg_char_9  <= SPACE;
//                msg_char_10 <= SPACE;
//                msg_char_11 <= SPACE;
//                oled_update = 1;
//                // Wait 1 second TODO
                
//                // "DISPENSING.."
//                msg_char_0  <= 8'd68; // D
//                msg_char_1  <= 8'd73; // I
//                msg_char_2  <= 8'd83; // S
//                msg_char_3  <= 8'd80; // P
//                msg_char_4  <= 8'd69; // E
//                msg_char_5  <= 8'd78; // N
//                msg_char_6  <= 8'd83; // S
//                msg_char_7  <= 8'd73; // I
//                msg_char_8  <= 8'd78; // N
//                msg_char_9  <= 8'd71; // G
//                msg_char_10 <= DOT;
//                msg_char_11 <= DOT;
//                oled_update = 1;
            end 
            
            else if (changeoledstate[0]) begin
                // "COST $x.xx "
                msg_char_0  <= 8'd67;  // C
                msg_char_1  <= 8'd79;  // O
                msg_char_2  <= 8'd83;  // S
                msg_char_3  <= 8'd84;  // T
                msg_char_4  <= SPACE;
                msg_char_5  <= DOLLAR;
                msg_char_6  <= ZERO + soda_dollars; 
                msg_char_7  <= DOT;
                msg_char_8  <= ZERO + soda_cent_tens;
                msg_char_9  <= ZERO + soda_cent_ones;
                msg_char_10 <= SPACE;
                msg_char_11 <= SPACE;
                
                oled_update <= 1;
            end 
            
            else if (changeoledstate[1]) begin
                // "xx CENTS   "
                msg_char_0  <= ZERO + coin_cent_tens;
                msg_char_1  <= ZERO + coin_cent_ones;
                msg_char_2  <= SPACE;
                msg_char_3  <= 8'd67;  // C
                msg_char_4  <= 8'd69;  // E
                msg_char_5  <= 8'd78;  // N
                msg_char_6  <= 8'd84;  // T
                msg_char_7  <= 8'd83;  // S
                msg_char_8  <= SPACE;
                msg_char_9  <= SPACE;
                msg_char_10 <= SPACE;
                msg_char_11 <= SPACE;
                
                oled_update <= 1;
                
                // Wait 1 second
                
                
                // "TOTAL $x.xx"
                msg_char_0  <= 8'd84;  // T
                msg_char_1  <= 8'd79;  // O
                msg_char_2  <= 8'd84;  // T
                msg_char_3  <= 8'd65;  // A
                msg_char_4  <= 8'd76;  // L
                msg_char_5  <= SPACE;
                msg_char_6  <= DOLLAR;
                msg_char_7  <= ZERO + coin_dollars;
                msg_char_8  <= DOT;
                msg_char_9  <= ZERO + coin_cent_tens;
                msg_char_10 <= ZERO + coin_cent_ones;
                msg_char_11 <= SPACE;
                
                oled_update <= 1;
                
            end 
        end
    end
    
    // Separate sequential assignment for message packing
always @(posedge clk or negedge nrst) begin
    if (!nrst)
        oled_msg <= {12{SPACE}};
    else
        oled_msg <= {msg_char_0,msg_char_1,msg_char_2,msg_char_3,msg_char_4,msg_char_5,
                     msg_char_6,msg_char_7,msg_char_8,msg_char_9,msg_char_10,msg_char_11};
end 
    
    
endmodule
