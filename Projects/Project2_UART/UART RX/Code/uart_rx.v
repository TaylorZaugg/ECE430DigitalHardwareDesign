`timescale 1ns/1ps

//////////////////////////////////////////////////////////////////////////////////
// Module Name: uart_rx
// 
// Description:
//   UART Receiver with configurable baud rate, data bits, parity, and stop bits.
//   Uses FSM with oversampled baud generator
//   
// Features:
//   - 4 baud rates: 9600, 19200, 57600, 115200
//   - 7 or 8 data bits
//   - Parity: None, Odd, or Even
//   - 1 or 2 stop bits
//   - Default 16x oversampling baud rate
//   - Error reporting: parity error and framing (stop bit) error
//
// Operation:
//   1. Wait in IDLE with config_ready asserted while accepting configuration updates
//   2. Start pulse transition to START state
//   3. In START: sample at center of start bit, verify rx_sync is low
//      - If confirmed transition to STATE_DATA
//      - If false start return to IDLE
//   4. In DATA: sample each bit and shift into data_buf
//      - For 7-bit mode: collect bits 0-6. For 8-bit mode, collect bits 0-7
//      - After last data bit transition to PARITY if enabled, or STOP
//   5. In PARITY sample parity bit, compare against expected value
//      - Set parity_err flag if mismatch and transition to STOP
//   6. In STOP sample stop bit(s), verify rx_sync is high
//      - Set stop_err flag if low
//      - For 2 stop bits sample second stop bit before completing
//      - Transition to COMPLETE after all stop bits sampled
//   7. In COMPLETE latch rx_data and rx_error[1:0]={stop_err, parity_err}
//      - Assert rx_valid and transition to IDLE
//   8. rx_valid held until rx_ready handshake occurs (independent of FSM state)
//
//////////////////////////////////////////////////////////////////////////////////
module uart_rx #(
    parameter CLK_FREQ   = 125_000_000,
    parameter OVERSAMPLE = 16
)(
    input  wire       clk,
    input  wire       reset,             // active-low synchronous reset
    // Controller configuration interface
    output reg        config_ready,
    input  wire       config_valid,
    input  wire [1:0] config_baud_rate,  // 00=9.6k, 01=19.2k, 10=57.6k, 11=115.2k
    input  wire       config_data_bits,  // 0=7 bits, 1=8 bits
    input  wire       config_stop_bits,  // 0=1 stop, 1=2 stop bits
    input  wire [1:0] config_parity,     // 00=none, 01=odd, 10=even
    // Controller read interface
    input  wire       rx_ready,
    output reg        rx_valid,
    output reg [7:0]  rx_data,
    output reg [1:0]  rx_error,          // {stop_err, parity_err}
    // UART interface
    input  wire       rx
);

    localparam [2:0] STATE_IDLE     = 3'd0;
    localparam [2:0] STATE_START    = 3'd1;
    localparam [2:0] STATE_DATA     = 3'd2;
    localparam [2:0] STATE_PARITY   = 3'd3;
    localparam [2:0] STATE_STOP     = 3'd4;
    localparam [2:0] STATE_COMPLETE = 3'd5;

    localparam integer SAMPLE_CNT_W = $clog2(OVERSAMPLE);
    localparam [SAMPLE_CNT_W-1:0] MID_SAMPLE  = (OVERSAMPLE/2) - 1; // center of start bit
    localparam [SAMPLE_CNT_W-1:0] FULL_SAMPLE = OVERSAMPLE - 1;     // center of subsequent bits

    reg [2:0] state;
    reg [SAMPLE_CNT_W-1:0] sample_count;
    reg [3:0] bit_idx;
    reg       stop_idx;

    reg [7:0] data_buf;
    reg       parity_err;
    reg       stop_err;

    reg [1:0] baud_sel_r;
    reg       data_bits_r;
    reg       stop_bits_r;
    reg [1:0] parity_r;

    reg rx_meta;
    reg rx_sync;
    wire start_pulse;
    wire baud_tick;

    // Baud generator provides oversampled
    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .OVERSAMPLE(OVERSAMPLE)
    ) baud_gen_inst (
        .sys_clk(clk),
        .nrst(reset),
        .baud_select(baud_sel_r),
        .baud_tick(baud_tick)
    );

    // Synchronize RX
    always @(posedge clk) begin
        if (!reset) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // Edge detector for start bit, falling edge on rx_sync
    edge_detector start_detector (
        .clk(clk),
        .rst_n(reset),
        .signal_in(~rx_sync),
        .pulse_out(start_pulse)
    );

    // Expected parity computed combinationally from sampled data
    wire [7:0] data_masked = data_bits_r ? data_buf : {1'b0, data_buf[6:0]};
    reg expected_parity_bit;
    always @(*) begin
        case (parity_r)
            2'b01: expected_parity_bit = ~^data_masked; // odd
            2'b10: expected_parity_bit =  ^data_masked; // even
            default: expected_parity_bit = 1'b0;
        endcase
    end

    always @(posedge clk) begin
        if (!reset) begin
            state         <= STATE_IDLE;
            sample_count  <= {SAMPLE_CNT_W{1'b0}};
            bit_idx       <= 4'd0;
            stop_idx      <= 1'b0;
            data_buf      <= 8'h00;
            parity_err    <= 1'b0;
            stop_err      <= 1'b0;
            rx_valid      <= 1'b0;
            rx_data       <= 8'h00;
            rx_error      <= 2'b00;
            baud_sel_r    <= 2'b00;
            data_bits_r   <= 1'b1;
            stop_bits_r   <= 1'b0;
            parity_r      <= 2'b00;
            config_ready  <= 1'b1;
        end else begin
            // Default hold configuration ready in IDLE, otherwise drop it
            config_ready <= (state == STATE_IDLE);

            // Clear valid on handshake independent of FSM state
            if (rx_valid && rx_ready) begin
                rx_valid <= 1'b0;
            end

            // Config path from IDLE
            if (state == STATE_IDLE && config_ready && config_valid && !start_pulse) begin
                baud_sel_r   <= config_baud_rate;
                data_bits_r  <= config_data_bits;
                stop_bits_r  <= config_stop_bits;
                parity_r     <= config_parity;
            end

            // Start bit detection path
            if (state == STATE_IDLE && start_pulse) begin
                config_ready <= 1'b0; // lock configuration during the frame
                state        <= STATE_START;
                sample_count <= {SAMPLE_CNT_W{1'b0}};
                bit_idx      <= 4'd0;
                stop_idx     <= 1'b0;
                data_buf     <= 8'h00;
                parity_err   <= 1'b0;
                stop_err     <= 1'b0;
                rx_error     <= 2'b00;
            end else if (baud_tick) begin
                case (state)
                    STATE_IDLE: begin
                        // remain idle until a falling edge kicks us out
                    end

                    STATE_START: begin
                        if (sample_count == MID_SAMPLE) begin
                            if (rx_sync == 1'b0) begin
                                state        <= STATE_DATA;
                                sample_count <= {SAMPLE_CNT_W{1'b0}};
                                bit_idx      <= 4'd0;
                            end else begin
                                state        <= STATE_IDLE; // false start
                                sample_count <= {SAMPLE_CNT_W{1'b0}};
                            end
                        end else begin
                            sample_count <= sample_count + 1'b1;
                        end
                    end

                    STATE_DATA: begin
                        if (sample_count == FULL_SAMPLE) begin
                            data_buf[bit_idx] <= rx_sync; // sample data bit
                            sample_count      <= {SAMPLE_CNT_W{1'b0}}; 
                            if ((data_bits_r && bit_idx == 4'd7) || (!data_bits_r && bit_idx == 4'd6)) begin
                                bit_idx <= 4'd0;
                                if (parity_r == 2'b00) begin
                                    state <= STATE_STOP; // no parity
                                end else begin
                                    state <= STATE_PARITY; // parity enabled
                                end
                            end else begin
                                bit_idx <= bit_idx + 1'b1; 
                            end
                        end else begin
                            sample_count <= sample_count + 1'b1; 
                        end
                    end

                    STATE_PARITY: begin
                        if (sample_count == FULL_SAMPLE) begin
                            parity_err   <= (rx_sync != expected_parity_bit); // check parity
                            sample_count <= {SAMPLE_CNT_W{1'b0}}; 
                            state        <= STATE_STOP; 
                        end else begin
                            sample_count <= sample_count + 1'b1; 
                        end
                    end

                    STATE_STOP: begin
                        if (sample_count == FULL_SAMPLE) begin
                            if (!rx_sync) begin 
                                stop_err <= 1'b1; // framing error
                            end
                            sample_count <= {SAMPLE_CNT_W{1'b0}};
                            if (stop_bits_r && !stop_idx) begin
                                stop_idx <= 1'b1; // wait for second stop bit
                            end else begin
                                stop_idx <= 1'b0;
                                state    <= STATE_COMPLETE; 
                            end
                        end else begin
                            sample_count <= sample_count + 1'b1;
                        end
                    end

                    STATE_COMPLETE: begin
                        rx_data  <= data_bits_r ? data_buf : {1'b0, data_buf[6:0]};  
                        rx_error <= {stop_err, parity_err};
                        rx_valid <= 1'b1;
                        state    <= STATE_IDLE;
                    end

                    default: begin
                        state <= STATE_IDLE;
                    end
                endcase
            end
        end
    end

endmodule
