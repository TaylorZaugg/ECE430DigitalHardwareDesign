`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: uart_tx
// 
// Description:
//   UART Transmitter with configurable baud rate, data bits, parity, and stop bits.
//   
// Features:
//   - 4 baud rates: 9600, 19200, 57600, 115200
//   - 7 or 8 data bits
//   - Parity: None, Odd, or Even
//   - 1 or 2 stop bits
//
// Operation:
//   1. Wait in IDLE with tx_ready asserted
//   2. On handshake (tx_ready & tx_valid) capture configuration and data
//   3. Synchronize to next baud_tick pulse
//   4. Send START bit (tx = 0) for one baud period
//   5. Send DATA bits for configured number of bits 7 or 8
//   6. Send PARITY bit if enabled
//   7. Send STOP bits (tx = 1) for configured number of bits, either 1 or 2 baud periods
//   8. Return to IDLE
//
//////////////////////////////////////////////////////////////////////////////////
module uart_tx_v3 #(
    parameter CLK_FREQ = 125_000_000    // Default system clock frequency in Hz for zybo
)(
    input  wire       clk,
    input  wire       reset_n,
    // Controller write interface
    output wire       tx_ready,
    input  wire       tx_valid,
    input  wire [1:0] tx_baud_rate,   // 00=9600, 01=19200, 10=57600, 11=115200
    input  wire       tx_data_bits,   // 0=7 bits, 1=8 bits
    input  wire [7:0] tx_data,
    input  wire       tx_stop_bits,   // 0=1 stop, 1=2 stop bits
    input  wire [1:0] tx_parity,      // 00=none, 01=odd, 10=even
    // UART output
    output reg        tx,
    // Debug
    output wire [2:0] state_debug,
    output wire       baud_tick_debug
);
    //States
    localparam IDLE       = 3'd0;
    localparam SYNC       = 3'd1;
    localparam START_BIT  = 3'd2;
    localparam DATA_BITS  = 3'd3;
    localparam PARITY_BIT = 3'd4;
    localparam STOP_BITS  = 3'd5;

    reg [2:0] state;
    reg [3:0] bit_idx;
    reg       stop_idx;

    reg [1:0] baud_sel_r;
    reg       data_bits_r;
    reg [7:0] shift_reg;
    reg       stop_bits_r;
    reg [1:0] parity_r;
    reg       parity_bit_r;

    wire baud_tick;

    // Baud generator
    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .OVERSAMPLE(1)
    ) baud_gen_inst (
        .sys_clk(clk),
        .nrst(reset_n),
        .baud_select(baud_sel_r),
        .baud_tick(baud_tick)
    );

    assign baud_tick_debug = baud_tick;
    assign tx_ready = (state == IDLE);
    assign state_debug = state;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state       <= IDLE;    //Default reset state is IDLE with configs cleared
            bit_idx     <= 0;
            stop_idx    <= 1'b0;
            baud_sel_r  <= 2'b00;
            data_bits_r <= 1'b1;
            shift_reg   <= 8'h00;
            stop_bits_r <= 1'b0;
            parity_r    <= 2'b00;
            parity_bit_r<= 1'b0;
            tx          <= 1'b1;
        end else begin
            if (state == IDLE && tx_valid && tx_ready) begin
                // Capture config and data on handshake
                baud_sel_r   <= tx_baud_rate;
                data_bits_r  <= tx_data_bits;
                shift_reg    <= tx_data_bits ? tx_data : {1'b0, tx_data[6:0]};
                stop_bits_r  <= tx_stop_bits;
                parity_r     <= tx_parity;
                // Precompute parity from captured payload
                case (tx_parity)
                    2'b01: parity_bit_r <= ~^(tx_data_bits ? tx_data : {1'b0, tx_data[6:0]}); // odd
                    2'b10: parity_bit_r <=  ^(tx_data_bits ? tx_data : {1'b0, tx_data[6:0]}); // even
                    default: parity_bit_r <= 1'b0;
                endcase
                bit_idx      <= 0;
                stop_idx     <= 1'b0;
                state        <= SYNC;
                tx           <= 1'b1;
            end else if (baud_tick) begin
                case (state)
                    IDLE: begin         //IDLE state
                        tx    <= 1'b1;
                        state <= IDLE;
                    end
                    SYNC: begin     //SYNC state
                        tx    <= 1'b1;
                        state <= START_BIT;
                    end
                    START_BIT: begin       //START state
                        tx    <= 1'b0;
                        bit_idx <= 0;
                        state <= DATA_BITS;
                    end
                    DATA_BITS: begin    //DATA state
                        tx <= shift_reg[0];
                        if ((data_bits_r && bit_idx == 4'd7) || (!data_bits_r && bit_idx == 4'd6)) begin
                            bit_idx <= 0;
                            if (parity_r == 2'b00) begin
                                state <= STOP_BITS;
                            end else begin
                                state <= PARITY_BIT;
                            end
                        end else begin
                            bit_idx   <= bit_idx + 1'b1;
                            shift_reg <= {1'b0, shift_reg[7:1]};
                        end
                    end
                    PARITY_BIT: begin   //PARITY state
                        tx    <= parity_bit_r;
                        state <= STOP_BITS;
                    end
                    STOP_BITS: begin    //STOP state
                        tx <= 1'b1;
                        if (stop_bits_r && stop_idx == 1'b0) begin
                            stop_idx <= 1'b1;
                        end else begin
                            stop_idx <= 1'b0;
                            state    <= IDLE;
                        end
                    end
                    default: begin
                        state <= IDLE;
                        tx    <= 1'b1;
                    end
                endcase
            end
        end
    end

endmodule
