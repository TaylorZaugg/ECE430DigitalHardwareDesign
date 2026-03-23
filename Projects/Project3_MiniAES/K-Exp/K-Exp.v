`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: K-Exp
//
// Description: 
//  Key Expansion module to generate a round key specified by a 4-bit input i. 
//  The module should expand an input key (16-bit) to a (16-bit) round key for 
//  any identified round.
//
//  Subkeys (round keys) Are derived form the original 16-bit key to ad non-linearity
//  (confusion) to the encruption process
//
//  For n rounds you need n+1 round keys: k0, k1, ..., kn
//     Initial Key
//      The inital key is k_0 and is divided into four nibbles
//      k0 = {w0, w1, w2, w3} where each w is 4 bits
//
//     Other keys depend on the previous one
//
//     + = XOR operation for the following table
//     rcon(1) = 0001
//     rcon(2) = 0010
//     |--------------------------------------------|
//     |    Round   |      Round Key Values         |
//     |------------|-------------------------------|
//     |      0     |   w0 = k0, w1 = k1, w2 = k2,  |
//     |            |   w3 = k3                     |
//     |------------|-------------------------------|
//     |      1     | w4 = w0 + NibbleSub(w3)+rcon1 |
//     |            | w5 = w1 + w4                  |
//     |            | w6 = w2 + w5                  |
//     |            | w7 = w3 + w6                  |
//     |------------|-------------------------------|
//     |      2     | w8 = w4 + NibbleSub(w7)+rcon2 |
//     |            | w9 = w5 + w8                  |   
//     |            | w10= w6 + w9                  |
//     |            | w11= w7 + w10                 |
//     |------------|-------------------------------|
//
//     16-bit secret key, K denoted as 4 nibbles, where K = (k0, k1, k2, k3)
//     and likewise:
//     K0 = (w0, w1, w2, w3)
//     K1 = (w4, w5, w6, w7)
//     K2 = (w8, w9, w10, w11)
//
//     rcon(x) where x is the round index starting at 1 since 0 is just the original key
//
// Interface:
//   Inputs:
//     clk            : clock in
//     reset          : active-low reset
//     start          : asserted high to begin K-Exp
//     key_in[15:0]   : base key (k0)
//     round_sel[3:0] : desired round index
//   Outputs:
//     round_key[15:0]: generated round key for round_sel
//     done           : high for one cycle when round_key is valid
//
//////////////////////////////////////////////////////////////////////////////////

module KExp(
    input  wire        clk,
    input  wire        reset,     // async active-low reset
    input  wire        start,     // start signal
    input  wire [15:0] key_in,    // 16-bit input key (k0)
    input  wire [3:0]  round_sel, // number of rounds
    output reg  [15:0] round_key, // output round key
    output reg         done       // high for 1 cycle when round_key calcation is done
);

    // States
    localparam IDLE    = 2'b00; // waiting for start
    localparam START   = 2'b01; // load initial key
    localparam COMPUTE = 2'b10; // compute round key
    localparam DONE    = 2'b11; // round key ready

    // State registers
    reg [1:0] current_state, next_state;

    // Current key and round counter
    reg [15:0] cur_key;
    reg [3:0]  cur_round;

    // Split current key into nibbles
    wire [3:0] cur0 = cur_key[15:12];
    wire [3:0] cur1 = cur_key[11: 8];
    wire [3:0] cur2 = cur_key[ 7: 4];
    wire [3:0] cur3 = cur_key[ 3: 0];

    // rcon register
    reg  [3:0] rcon;

    // NibbleSub module instance
    wire [3:0] sub_word; // output of NibbleSub
    NibbleSub u_sub (
        .nibble_in (cur3),
        .nibble_out(sub_word)
    );

    // Next key computation
    wire [3:0] nxt0 = cur0 ^ sub_word ^ rcon;
    wire [3:0] nxt1 = cur1 ^ nxt0;
    wire [3:0] nxt2 = cur2 ^ nxt1;
    wire [3:0] nxt3 = cur3 ^ nxt2;
    wire [15:0] next_key = {nxt0, nxt1, nxt2, nxt3};

    // State register
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            current_state <= IDLE;
        end else begin
            current_state <= next_state;
        end
    end

    // State transisions
    always @(*) begin
        next_state = current_state;
        case (current_state)
            IDLE: begin
                if (start) begin
                    next_state = START;
                end
                else begin
                    next_state = IDLE;
                end
            end

            START: begin
                if (round_sel == 4'd0)
                    next_state = DONE;
                else
                    next_state = COMPUTE;
            end

            COMPUTE: begin
                if (cur_round == (round_sel - 1'b1)) begin
                    next_state = DONE;
                end else begin
                    next_state = COMPUTE;
                end
            end

            DONE: begin
                next_state = IDLE;
            end

            default: next_state = IDLE;
        endcase
    end

    // output and internal registers update
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            cur_key   <= 16'h0000;
            cur_round <= 4'd0;
            rcon      <= 4'h1;
            round_key <= 16'h0000;
            done      <= 1'b0;
        end else begin
            case (current_state)
                IDLE: begin
                    cur_key   <= cur_key;
                    cur_round <= cur_round;
                    rcon      <= rcon;
                    round_key <= round_key;
                    done      <= 1'b0;
                end

                START: begin
                    cur_key   <= key_in;
                    cur_round <= 4'd0;
                    rcon      <= 4'h1; // reset rcon to 1 at start
                    round_key <= key_in;
                    done      <= 1'b0;
                end

                COMPUTE: begin
                    cur_key   <= next_key;
                    cur_round <= cur_round + 1'b1; // increment round
                    rcon      <= rcon + 1'b1; // increment rcon
                    round_key <= next_key;
                    done      <= 1'b0;
                end

                DONE: begin
                    cur_key   <= cur_key;
                    cur_round <= cur_round;
                    rcon      <= rcon;
                    round_key <= round_key;
                    done      <= 1'b1;
                end

                default: begin 
                    cur_key   <= cur_key;
                    cur_round <= cur_round;
                    rcon      <= rcon;
                    round_key <= round_key;
                    done      <= 1'b0;
                end
            endcase
        end
    end

endmodule
