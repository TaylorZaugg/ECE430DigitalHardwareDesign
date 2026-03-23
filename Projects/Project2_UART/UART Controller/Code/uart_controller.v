`timescale 1ns/1ps

//////////////////////////////////////////////////////////////////////////////////
// Module: uart_controller
// 
// Description:
//   UART Controller that manages register access and handshakes between the system
//   interface and the UART transmitter/receiver modules. Implements a Moore FSM
//   for register read/write operations.
//   
// Features:
//   - Register interface for status, configuration, transmit, and receive data
//   - Configuration write support of baud rate, data bits, parity, stop bits
//   - Transmit data write interface with ready/valid handshake
//   - Receive data read interface with error status reporting
//   - Separate configuration and data paths for TX and RX modules
//
// Register Map:
//   0x00 - Status Register (read-only): {5'b0, rx_error[1:0], tx_ready}
//   0x01 - Config Register (read/write): {2'b0, parity[1:0], stop_bits, data_bits, baud_rate[1:0]}
//   0x10 - TX Register (write-only): transmit data[7:0]
//   0x11 - RX Register (read-only): receive data[7:0]
//
// Operation:
//   1. Wait in IDLE with system_ready asserted
//   2. On system_valid with system_write capture write data and address
//      - Config write transition to WRITE_CONFIG and assert config_valid
//      - TX write: transition to WRITE_TX and assert tx_valid
//   3. On system_valid with !system_write capture read address
//      - Status/Config/TX reads load read data and transition to READ_RESP
//      - RX read: transition to READ_RX_WAIT and assert rx_ready
//   4. In READ_RX_WAIT: wait for rx_valid, then capture rx_data and rx_error
//   5. In READ_RESP: assert system_read_valid until system_read_ready
//   6. In WRITE_CONFIG: assert config_valid until config_ready
//   7. In WRITE_TX: assert tx_valid until tx_ready
//   8. Return to IDLE after each handshake completion
//
//////////////////////////////////////////////////////////////////////////////////
module uart_controller (
    input  wire       clk, 
    input  wire       reset_n,           // synchronous active-low reset
    // System interface
    output wire       system_ready,
    input  wire       system_valid,
    input  wire [1:0] system_address,
    input  wire       system_write,      // 0=read, 1=write
    input  wire [7:0] system_write_data,
    input  wire       system_read_ready,
    output wire       system_read_valid,
    output wire [7:0] system_read_data,
    // Transmitter write interface
    input  wire       tx_ready,
    output wire       tx_valid,
    output wire [1:0] tx_baud_rate,
    output wire       tx_data_bits,
    output wire [7:0] tx_data,
    output wire       tx_stop_bits,
    output wire [1:0] tx_parity,
    // Receiver configuration interface
    output wire       config_valid,
    input  wire       config_ready,
    output wire [1:0] config_baud_rate,
    output wire       config_data_bits,
    output wire       config_stop_bits,
    output wire [1:0] config_parity,
    // Receiver read interface
    output wire       rx_ready,
    input  wire       rx_valid,
    input  wire [7:0] rx_data,
    input  wire [1:0] rx_error
);

    // FSM States
    localparam [2:0] IDLE         = 3'd0;
    localparam [2:0] READ_RESP    = 3'd1;
    localparam [2:0] READ_RX_WAIT = 3'd2;
    localparam [2:0] WRITE_CONFIG = 3'd3;
    localparam [2:0] WRITE_TX     = 3'd4;

    reg [2:0] state, next_state;

    // Config registers
    reg [1:0] cfg_baud_rate, next_cfg_baud_rate;
    reg       cfg_data_bits, next_cfg_data_bits;
    reg       cfg_stop_bits, next_cfg_stop_bits;
    reg [1:0] cfg_parity, next_cfg_parity;

    // Status register field (rx_error)
    reg [1:0] status_rx_error, next_status_rx_error;

    // Data registers
    reg [7:0] tx_data_reg, next_tx_data_reg;
    reg [7:0] rd_data_reg, next_rd_data_reg;

    // Next-state and register update logic
    always @(*) begin
        // Defaults
        next_state           = state;
        next_cfg_baud_rate   = cfg_baud_rate;
        next_cfg_data_bits   = cfg_data_bits;
        next_cfg_stop_bits   = cfg_stop_bits;
        next_cfg_parity      = cfg_parity;
        next_status_rx_error = status_rx_error;
        next_tx_data_reg     = tx_data_reg;
        next_rd_data_reg     = rd_data_reg;

        case (state)
            IDLE: begin
                if (system_valid) begin
                    if (system_write) begin
                        // Writes
                        case (system_address)
                            2'b01: begin // config write
                                next_cfg_baud_rate = system_write_data[1:0];
                                next_cfg_data_bits = system_write_data[2];
                                next_cfg_stop_bits = system_write_data[3];
                                next_cfg_parity    = system_write_data[5:4];
                                next_state         = WRITE_CONFIG;
                            end
                            2'b10: begin // transmit write
                                next_tx_data_reg = system_write_data;
                                next_state       = WRITE_TX;
                            end
                            default: begin
                                next_state = IDLE; // ignore other writes
                            end
                        endcase
                    end else begin
                        // Reads
                        case (system_address)
                            2'b00: begin // status
                                next_rd_data_reg = {5'b0, status_rx_error, tx_ready};
                                next_state       = READ_RESP;
                            end
                            2'b01: begin // config
                                next_rd_data_reg = {2'b00, cfg_parity, cfg_stop_bits, cfg_data_bits, cfg_baud_rate};
                                next_state       = READ_RESP;
                            end
                            2'b10: begin // transmit (read as zero)
                                next_rd_data_reg = 8'h00;
                                next_state       = READ_RESP;
                            end
                            2'b11: begin // receive (request data)
                                next_state = READ_RX_WAIT;
                            end
                            default: begin
                                next_rd_data_reg = 8'h00;
                                next_state       = READ_RESP;
                            end
                        endcase
                    end
                end
            end

            READ_RESP: begin // wait for system_read_ready
                if (system_read_ready) begin
                    next_state = IDLE;
                end
            end

            READ_RX_WAIT: begin // wait for rx_valid
                if (rx_valid) begin
                    next_rd_data_reg     = rx_data;     
                    next_status_rx_error = rx_error;
                    next_state           = READ_RESP;
                end
            end

            WRITE_CONFIG: begin // wait for config_ready
                if (config_ready) begin
                    next_state = IDLE;
                end
            end

            WRITE_TX: begin // wait for tx_ready
                if (tx_ready) begin
                    next_state = IDLE;
                end
            end

            default: begin // safety fallback default
                next_state = IDLE;
            end
        endcase
    end

    // Sequential registers
    always @(posedge clk) begin 
        if (!reset_n) begin     // reset all registers
            state             <= IDLE;
            cfg_baud_rate     <= 2'b00;
            cfg_data_bits     <= 1'b1;
            cfg_stop_bits     <= 1'b0;
            cfg_parity        <= 2'b00;
            status_rx_error   <= 2'b00;
            tx_data_reg       <= 8'h00;
            rd_data_reg       <= 8'h00;
        end else begin  // update to next state/register values
            state             <= next_state;
            cfg_baud_rate     <= next_cfg_baud_rate;
            cfg_data_bits     <= next_cfg_data_bits;
            cfg_stop_bits     <= next_cfg_stop_bits;
            cfg_parity        <= next_cfg_parity;
            status_rx_error   <= next_status_rx_error;
            tx_data_reg       <= next_tx_data_reg;
            rd_data_reg       <= next_rd_data_reg;
        end
    end

    // FSM outputs from current state/registers
    assign system_ready      = (state == IDLE);
    assign system_read_valid = (state == READ_RESP);
    assign system_read_data  = rd_data_reg;

    assign config_valid      = (state == WRITE_CONFIG);
    assign config_baud_rate  = cfg_baud_rate;
    assign config_data_bits  = cfg_data_bits;
    assign config_stop_bits  = cfg_stop_bits;
    assign config_parity     = cfg_parity;

    assign tx_valid      = (state == WRITE_TX);
    assign tx_baud_rate  = cfg_baud_rate;
    assign tx_data_bits  = cfg_data_bits;
    assign tx_data       = tx_data_reg;
    assign tx_stop_bits  = cfg_stop_bits;
    assign tx_parity     = cfg_parity;

    assign rx_ready = (state == READ_RX_WAIT);

endmodule
