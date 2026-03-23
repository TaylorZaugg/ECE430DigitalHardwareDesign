`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Taylor Zaugg
// 
// Create Date: 11/09/2025 09:18:50 PM
// Design Name: 
// Module Name: soda_machine_wrapper_data
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
//      Tracks coin update totals
//      Tracks Cost accumulation
//      Converts to dollars and cents for OLED message handler
//      
//////////////////////////////////////////////////////////////////////////////////

module soda_machine_wrapper_data (
    input   wire        clk,
    input   wire        nrst,
    input   wire        c,              // coin flag        - from button
    input   wire        s,              // cost update flag - from button
    input   wire        s_conf,         // cost final flag  - from fsm
    
    input   wire [3:0]  sw,             // SW[2:0] for coin/cost input, sw3 for cost or coin
    
    output  reg  [7:0]  soda_price,     // final price to FSM
    output  reg  [7:0]  coin_value,     // current coin to FSM
    
    output  reg  [7:0]  soda_dollars,
    output  reg  [7:0]  soda_cents,
    output  reg  [7:0]  coin_dollars,
    output  reg  [7:0]  coin_cents
);

    // Constants
    localparam [7:0] DOLLAR = 8'd100;
    
    // Internal registers
    reg [7:0] coin_total;      // accumulated coins
    reg [7:0] cost_total;      // accumulated cost
    
    // Decode switches to coin/cost value
    reg [7:0] sw_value;
    always @(*) begin
        case (sw)
            3'b001: sw_value = 8'd5;    // 5 cents
            3'b010: sw_value = 8'd10;   // 10 cents
            3'b100: sw_value = 8'd25;   // 25 cents
            default: sw_value = 8'd0;
        endcase
    end
    
    // ===== ADDERS =====
    // Coin adder: coin_total + sw_value
    wire [7:0] coin_adder_out;
    wire coin_adder_ov;
    n_bit_adder #(.WIDTH(8)) coin_adder (
        .a(coin_total),
        .b(sw_value),
        .cin(1'b0),
        .op(coin_adder_out),
        .Ov_sgn(coin_adder_ov)
    );
    
    // Cost adder: cost_total + sw_value
    wire [7:0] cost_adder_out;
    wire cost_adder_ov;
    n_bit_adder #(.WIDTH(8)) cost_adder (
        .a(cost_total),
        .b(sw_value),
        .cin(1'b0),
        .op(cost_adder_out),
        .Ov_sgn(cost_adder_ov)
    );
    
    // ===== SUBTRACTORS (for dollar/cent conversion) =====
    // Coin subtractor: coin_total - 100
    wire [7:0] coin_minus_dollar;
    wire coin_sub_carry;
    n_bit_sub #(.WIDTH(8)) coin_subtractor (
        .pos(coin_total),
        .neg(DOLLAR),
        .op(coin_minus_dollar),
        .carry(coin_sub_carry)
    );
    
    // Cost subtractor: cost_total - 100
    wire [7:0] cost_minus_dollar;
    wire cost_sub_carry;
    n_bit_sub #(.WIDTH(8)) cost_subtractor (
        .pos(cost_total),
        .neg(DOLLAR),
        .op(cost_minus_dollar),
        .carry(cost_sub_carry)
    );
    
    // ===== COMPARATORS (compare with $1.00) =====
    // Coin comparator: coin_total vs 100
    wire coin_eq, coin_gt, coin_lt;
    wire coin_ge;
    n_bit_compare #(.WIDTH(8)) coin_comp (
        .A(coin_total),
        .B(DOLLAR),
        .EQ(coin_eq),
        .GT(coin_gt),
        .LT(coin_lt)
    );
    assign coin_ge = coin_gt | coin_eq;  // Greater than or equal
    
    // Cost comparator: cost_total vs 100
    wire cost_eq, cost_gt, cost_lt;
    wire cost_ge;
    n_bit_compare #(.WIDTH(8)) cost_comp (
        .A(cost_total),
        .B(DOLLAR),
        .EQ(cost_eq),
        .GT(cost_gt),
        .LT(cost_lt)
    );
    assign cost_ge = cost_gt | cost_eq;
    
    // ===== MAIN LOGIC =====
    always @(posedge clk or negedge nrst) begin
        if (!nrst) begin
            coin_total <= 8'd0;
            cost_total <= 8'd0;
            coin_value <= 8'd0;
            soda_price <= 8'd0;
        end
        //else if(!sw[3])   // Coin Mode
        //begin
            // Coin flag: add coin
        else if (c) begin
            coin_total <= coin_adder_out;
            coin_value <= sw_value;
        end
        //end 
            // Cost update flag: add to cost
        else if (s) begin
            cost_total <= cost_adder_out;
        end
        
        // Cost final flag: output and clear
        else if (s_conf) begin
            soda_price <= cost_total;
            cost_total <= 8'd0;
        end
    end
    
    // ===== DOLLAR/CENT CONVERSION =====
    // Convert coin_total to dollars and cents
    always @(*) begin
        if (coin_ge) begin
            coin_dollars = 8'd1;
            coin_cents = coin_minus_dollar;
        end
        else begin
            coin_dollars = 8'd0;
            coin_cents = coin_total;
        end
    end
    
    // Convert cost_total to dollars and cents
    always @(*) begin
        if (cost_ge) begin
            soda_dollars = 8'd1;
            soda_cents = cost_minus_dollar;
        end
        else begin
            soda_dollars = 8'd0;
            soda_cents = cost_total;
        end
    end

endmodule
