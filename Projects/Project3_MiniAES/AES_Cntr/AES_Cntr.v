`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: AES_Cntr
//
// Description:
//   Controller for mini-AES. Performs initial AddRoundKey, then
//   rounds 1 to n-1: NibbleSub -> ShiftRow -> MixCol -> AddRoundKey. 
//   Then and final round: NibbleSub -> ShiftRow -> AddRoundKey.
//
//   MixCol and KExp are external modules
//
// Interface:
//   Inputs:
//     clk                : clock in
//     reset_n            : active-low reset
//     start              : assert to begin
//     iv_in   [15:0]     : initialization vector
//     data_in [15:0]     : plaintext
//     key_in  [15:0]     : secret key
//     num_rounds[3:0]    : total rounds to run
//     round_key_in[15:0] : round key from KExp
//     round_key_valid    : high when round_key_in is valid
//     mix_done           : high when MixCol output is ready
//     mix_out [15:0]     : MixCol output state
//   Outputs:
//     kexp_start         : request new round key
//     kexp_round_sel[3:0]: round index for KExp
//     mix_start          : start flag for MixCol
//     mix_in   [15:0]    : state input to MixCol
//     data_out [15:0]    : ciphertext output
//     done               : assert high for one cycle when encryption is complete
//////////////////////////////////////////////////////////////////////////////////

module AES_Cntr #(
    parameter NUM_ROUNDS_MAX = 4'd15
)(
    input  wire        clk,
    input  wire        reset_n,        // active-low reset
    input  wire        start,          // pulse high to start encryption
    input  wire [15:0] iv_in,          // initialization vector (XOR with plaintext)
    input  wire [15:0] data_in,        // plaintext
    input  wire [15:0] key_in,         // encryption key (forwarded to KExp)
    input  wire [3:0]  num_rounds,     // number of rounds

    // Round key interface
    input  wire [15:0] round_key_in,
    input  wire        round_key_valid,
    output reg         kexp_start,
    output reg  [3:0]  kexp_round_sel,

    // MixCol interface
    output reg         mix_start,
    output reg  [15:0] mix_in,
    input  wire        mix_done,
    input  wire [15:0] mix_out,

    // Result
    output reg  [15:0] data_out,
    output reg         done
);

    // States
    localparam IDLE      = 3'b000;
    localparam KEY_REQ   = 3'b001;
    localparam KEY_WAIT  = 3'b010;
    localparam INIT_ADD  = 3'b011;
    localparam ROUND_PRE = 3'b100;
    localparam MIX_WAIT  = 3'b101;
    localparam FINAL_ADD = 3'b110;
    localparam DONE      = 3'b111;

    reg [2:0] current_state, next_state;

    // Round counter (1-based after initial add)
    reg [3:0] round_idx;

    // Current 16-bit state
    reg [15:0] state_reg;

    // Latched round key
    reg [15:0] round_key;

    // Combinational NibbleSub + ShiftRow
    wire [3:0] sub_nib [0:3];
    NibbleSub u_sub0 (.nibble_in(state_reg[15:12]), .nibble_out(sub_nib[0]));
    NibbleSub u_sub1 (.nibble_in(state_reg[11: 8]), .nibble_out(sub_nib[1]));
    NibbleSub u_sub2 (.nibble_in(state_reg[ 7: 4]), .nibble_out(sub_nib[2]));
    NibbleSub u_sub3 (.nibble_in(state_reg[ 3: 0]), .nibble_out(sub_nib[3]));
    wire [15:0] sub_bytes = {sub_nib[0], sub_nib[1], sub_nib[2], sub_nib[3]};

    wire [15:0] shift_out;
    shiftRow u_shift (
        .state_in (sub_bytes),
        .state_out(shift_out)
    );

    // State register
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            current_state <= IDLE;
        end else begin
            current_state <= next_state;
        end
    end

    // Next state logic
    always @(*) begin
        next_state = current_state;
        case (current_state)
            IDLE: begin
                if (start)
                    next_state = KEY_REQ;
                else
                    next_state = IDLE;
            end

            KEY_REQ: begin
                next_state = KEY_WAIT;
            end

            KEY_WAIT: begin
                if (round_key_valid) begin
                    if (round_idx == 4'd0)
                        next_state = INIT_ADD;
                    else if (round_idx == num_rounds)
                        next_state = FINAL_ADD;
                    else
                        next_state = ROUND_PRE;
                end else begin
                    next_state = KEY_WAIT;
                end
            end

            INIT_ADD: begin
                next_state = KEY_REQ;
            end

            ROUND_PRE: begin
                next_state = MIX_WAIT;
            end

            MIX_WAIT: begin
                if (mix_done)
                    next_state = KEY_REQ;
                else
                    next_state = MIX_WAIT;
            end

            FINAL_ADD: begin
                next_state = DONE;
            end

            DONE: begin
                next_state = IDLE;
            end

            default: next_state = IDLE;
        endcase
    end

    // Datapath and control per state
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            round_idx        <= 4'd0;
            state_reg        <= 16'h0000;
            round_key        <= 16'h0000;
            data_out         <= 16'h0000;
            done             <= 1'b0;
            kexp_start       <= 1'b0;
            kexp_round_sel   <= 4'd0;
            mix_start        <= 1'b0;
            mix_in           <= 16'h0000;
        end else begin
            case (current_state)
                IDLE: begin
                    round_idx        <= 4'd0;
                    state_reg        <= 16'h0000;
                    round_key        <= 16'h0000;
                    data_out         <= 16'h0000;
                    done             <= 1'b0;
                    kexp_start       <= 1'b0;
                    kexp_round_sel   <= 4'd0;
                    mix_start        <= 1'b0;
                    mix_in           <= 16'h0000;
                end

                KEY_REQ: begin
                    round_idx        <= round_idx;
                    state_reg        <= state_reg;
                    round_key        <= round_key;
                    data_out         <= data_out;
                    done             <= 1'b0;
                    kexp_start       <= 1'b1;
                    kexp_round_sel   <= round_idx;
                    mix_start        <= 1'b0;
                    mix_in           <= mix_in;
                end

                KEY_WAIT: begin
                    round_idx        <= round_idx;
                    state_reg        <= state_reg;
                    round_key        <= round_key_valid ? round_key_in : round_key;
                    data_out         <= data_out;
                    done             <= 1'b0;
                    kexp_start       <= 1'b0;
                    kexp_round_sel   <= kexp_round_sel;
                    mix_start        <= 1'b0;
                    mix_in           <= mix_in;
                end

                INIT_ADD: begin
                    round_idx        <= round_idx + 1'b1;
                    state_reg        <= (data_in ^ iv_in) ^ round_key; // initial AddRoundKey
                    round_key        <= round_key;
                    data_out         <= data_out;
                    done             <= 1'b0;
                    kexp_start       <= 1'b0;
                    kexp_round_sel   <= kexp_round_sel;
                    mix_start        <= 1'b0;
                    mix_in           <= mix_in;
                end

                ROUND_PRE: begin
                    round_idx        <= round_idx;
                    state_reg        <= state_reg;
                    round_key        <= round_key;
                    data_out         <= data_out;
                    done             <= 1'b0;
                    kexp_start       <= 1'b0;
                    kexp_round_sel   <= kexp_round_sel;
                    mix_start        <= 1'b1;            // launch MixCol
                    mix_in           <= shift_out;       // NibbleSub+ShiftRow output
                end

                MIX_WAIT: begin
                    round_idx        <= mix_done ? (round_idx + 1'b1) : round_idx;
                    state_reg        <= mix_done ? (mix_out ^ round_key) : state_reg;
                    round_key        <= round_key;
                    data_out         <= data_out;
                    done             <= 1'b0;
                    kexp_start       <= 1'b0;
                    kexp_round_sel   <= kexp_round_sel;
                    mix_start        <= 1'b0;
                    mix_in           <= mix_in;
                end

                FINAL_ADD: begin
                    round_idx        <= round_idx;
                    state_reg        <= shift_out ^ round_key;
                    round_key        <= round_key;
                    data_out         <= shift_out ^ round_key;
                    done             <= 1'b0;
                    kexp_start       <= 1'b0;
                    kexp_round_sel   <= kexp_round_sel;
                    mix_start        <= 1'b0;
                    mix_in           <= mix_in;
                end

                DONE: begin
                    round_idx        <= round_idx;
                    state_reg        <= state_reg;
                    round_key        <= round_key;
                    data_out         <= data_out;
                    done             <= 1'b1;
                    kexp_start       <= 1'b0;
                    kexp_round_sel   <= kexp_round_sel;
                    mix_start        <= 1'b0;
                    mix_in           <= mix_in;
                end

                default: begin
                    round_idx        <= round_idx;
                    state_reg        <= state_reg;
                    round_key        <= round_key;
                    data_out         <= data_out;
                    done             <= 1'b0;
                    kexp_start       <= 1'b0;
                    kexp_round_sel   <= kexp_round_sel;
                    mix_start        <= 1'b0;
                    mix_in           <= mix_in;
                end
            endcase
        end
    end

endmodule
