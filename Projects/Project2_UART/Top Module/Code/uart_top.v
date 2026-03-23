`timescale 1ns/1ps

//////////////////////////////////////////////////////////////////////////////////
// Module Name: uart_top
// 
// Description:
//   Top module for the Zybo board. Integrates the 
//   UART Controller, UART Transmitter, and UART Receiver into a complete system 
//   with hardware interface mappings. Provides manual register access via pushbuttons 
//   and switches, with LED status indicators and internal loopback testing.
//
// Hardware Interface:
//   Inputs:
//     clk       : 125 MHz system clock
//     btn[0]    : Active-high pushbutton for reset (mapped to active-low reset_n)
//     btn[1]    : Active-high pushbutton for system_valid pulse
//     btn[3:2]  : Address select (00=Status, 01=Config, 10=TX, 11=RX)
//     sw[3:0]   : Write data LSBs [3:0]
//     je_sw[3:0]: Write data MSBs [7:4] (PMOD JE extension)
//
//   Outputs:
//     led[0]    : system_ready (controller idle, ready for request)
//     led[1]    : tx_valid (transmitter has valid data to send)
//     led[2]    : config_valid (configuration being sent to receiver)
//     led[3]    : rx_ready OR rx_valid (receiver ready or has valid data)
//
// Register Map (via system_address):
//   0x00 - Status Register (read): {5'b0, rx_error[1:0], tx_ready}
//   0x01 - Config Register (write): {2'b0, parity[1:0], stop_bits, data_bits, baud_rate[1:0]}
//   0x10 - TX Register (write): 8-bit data to transmit
//   0x11 - RX Register (read): 8-bit data received
//
// Operation:
//   1. Use btn[3:2] to select register address
//   2. Use sw[3:0] and je_sw[3:0] to set 8-bit write data
//   3. Press btn[1] to issue system_valid pulse for read/write transaction
//   4. Monitor LED[3:0] for system state
//   5. TX output loops back internally to RX input (no external UART connection needed)
//
//////////////////////////////////////////////////////////////////////////////////
module uart_top (
    input  wire        clk,
    input  wire [3:0]  btn,
    input  wire [3:0]  sw,
    input  wire [3:0]  je_sw,
    output wire [3:0]  led
);

    // Active-low reset derived from PB0 (active-high button)
    wire reset_n = ~btn[0]; // reset button not debounced per requirements

    // Debounce/synchronize pushbuttons using sw_edge_to_pulse_2DFF
    wire pb1_pulse;
    wire pb2_sync;
    wire pb3_sync;

    // Debounce/synchronize pushbuttons
    // PB1 for system_valid
    sw_edge_to_pulse u_pb1_sync (
        .clk(clk),
        .nrst(reset_n),
        .level(btn[1]),
        .pulse(pb1_pulse)
    );

    // PB2 for address bit 0
    sw_edge_to_pulse u_pb2_sync (
        .clk(clk),
        .nrst(reset_n),
        .level(btn[2]),
        .pulse(pb2_sync)
    );

    // PB3 for address bit 1
    sw_edge_to_pulse u_pb3_sync (
        .clk(clk),
        .nrst(reset_n),
        .level(btn[3]),
        .pulse(pb3_sync)
    );

    // Address from debounced PB3:PB2
    wire [1:0] system_address = {pb3_sync, pb2_sync};

    // Write when addressing config(01) or transmit(10)
    wire system_write = (system_address == 2'b01) || (system_address == 2'b10);

    // System write data from switches (JE PMOD as MSBs, on-board switches as LSBs)
    wire [7:0] system_write_data = {je_sw, sw};

    // Constant read ready
    wire system_read_ready = 1'b1;

    // Internal UART wire for loopback
    wire uart_line;

    // Controller <-> TX/RX signals
    wire       system_ready;
    wire       system_read_valid;
    wire [7:0] system_read_data;

    // Transmitter signals
    wire       tx_ready;
    wire       tx_valid;
    wire [1:0] tx_baud_rate;
    wire       tx_data_bits;
    wire [7:0] tx_data;
    wire       tx_stop_bits;
    wire [1:0] tx_parity;

    // Receiver signals
    wire       config_valid;
    wire       config_ready;
    wire [1:0] config_baud_rate;
    wire       config_data_bits;
    wire       config_stop_bits;
    wire [1:0] config_parity;

    // Receiver read interface
    wire       rx_ready;
    wire       rx_valid;
    wire [7:0] rx_data;
    wire [1:0] rx_error;

    // UART Controller
    uart_controller u_ctrl (
        .clk(clk),
        .reset_n(reset_n),
        .system_ready(system_ready),
        .system_valid(pb1_pulse),
        .system_address(system_address),
        .system_write(system_write),
        .system_write_data(system_write_data),
        .system_read_ready(system_read_ready),
        .system_read_valid(system_read_valid),
        .system_read_data(system_read_data),
        .tx_ready(tx_ready),
        .tx_valid(tx_valid),
        .tx_baud_rate(tx_baud_rate),
        .tx_data_bits(tx_data_bits),
        .tx_data(tx_data),
        .tx_stop_bits(tx_stop_bits),
        .tx_parity(tx_parity),
        .config_valid(config_valid),
        .config_ready(config_ready),
        .config_baud_rate(config_baud_rate),
        .config_data_bits(config_data_bits),
        .config_stop_bits(config_stop_bits),
        .config_parity(config_parity),
        .rx_ready(rx_ready),
        .rx_valid(rx_valid),
        .rx_data(rx_data),
        .rx_error(rx_error)
    );

    // UART TX
    uart_tx_v3 u_tx (
        .clk(clk),
        .reset_n(reset_n),
        .tx_ready(tx_ready),
        .tx_valid(tx_valid),
        .tx_baud_rate(tx_baud_rate),
        .tx_data_bits(tx_data_bits),
        .tx_data(tx_data),
        .tx_stop_bits(tx_stop_bits),
        .tx_parity(tx_parity),
        .tx(uart_line),
        .state_debug(),      // unused
        .baud_tick_debug()   // unused
    );

    // UART RX (loopback from TX)
    uart_rx u_rx (
        .clk(clk),
        .reset(reset_n),
        .config_ready(config_ready),
        .config_valid(config_valid),
        .config_baud_rate(config_baud_rate),
        .config_data_bits(config_data_bits),
        .config_stop_bits(config_stop_bits),
        .config_parity(config_parity),
        .rx_ready(rx_ready),
        .rx_valid(rx_valid),
        .rx_data(rx_data),
        .rx_error(rx_error),
        .rx(uart_line)
    );

    // LED assignments for quick visibility
    assign led[0] = system_ready;
    assign led[1] = tx_valid;
    assign led[2] = config_valid;
    assign led[3] = rx_ready | rx_valid;

endmodule
