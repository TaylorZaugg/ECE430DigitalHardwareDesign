`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: baud_generator
//
// Description:
//   Generates baud rate timing enables for UART TX/RX modules.
//   Produces single-clock pulses aligned to sys_clk on rising edges of
//   per-rate square-wave dividers. Pulses are synchronized in this clock domain.
//
// Parameters:
//   CLK_FREQ    - System clock frequency in Hz (default 125 MHz for Zybo Z7)
//   OVERSAMPLE  - Oversampling factor (default 16)
//   DUTY_CYCLES - old parameter, not used anymore
//
// The baud_tick output will pulse at (BAUD_RATE * OVERSAMPLE) Hz.
//
//////////////////////////////////////////////////////////////////////////////////

module baud_gen #(
    parameter CLK_FREQ    = 125_000_000,  // 125 MHz system clock
    parameter OVERSAMPLE  = 16,           // Oversampling factor
    parameter DUTY_CYCLES = 4             // Old parameter, not used anymore
)(
    input  wire       sys_clk,
    input  wire       nrst,
    input  wire [1:0] baud_select,        // 00=9600, 01=19200, 10=57600, 11=115200
    output wire       baud_tick           // One-clock pulse at selected baud*OVERSAMPLE
);

    // Calculate division factors for each baud rate with rounding to nearest
    localparam integer DIV_9600   = (CLK_FREQ + (9600   * OVERSAMPLE)/2) / (9600   * OVERSAMPLE);
    localparam integer DIV_19200  = (CLK_FREQ + (19200  * OVERSAMPLE)/2) / (19200  * OVERSAMPLE);
    localparam integer DIV_57600  = (CLK_FREQ + (57600  * OVERSAMPLE)/2) / (57600  * OVERSAMPLE);
    localparam integer DIV_115200 = (CLK_FREQ + (115200 * OVERSAMPLE)/2) / (115200 * OVERSAMPLE);

    // Square-wave outputs from each frequency divider
    wire enable_9600;
    wire enable_19200;
    wire enable_57600;
    wire enable_115200;

    // Rising-edge pulses from each divider (1 sys_clk wide)
    wire tick_9600;
    wire tick_19200;
    wire tick_57600;
    wire tick_115200;

    // Registered baud select
    reg [1:0] baud_select_reg;
    always @(posedge sys_clk or negedge nrst) begin
        if (!nrst)
            baud_select_reg <= 2'b00;
        else
            baud_select_reg <= baud_select;
    end

    // Frequency dividers for each baud rate
    freq_divider_with_enable #(
        .DIV_FACTOR(DIV_9600)
    ) div_9600 (
        .sys_clk(sys_clk),
        .nrst(nrst),
        .enable_out(enable_9600)
    );

    freq_divider_with_enable #(
        .DIV_FACTOR(DIV_19200)
    ) div_19200 (
        .sys_clk(sys_clk),
        .nrst(nrst),
        .enable_out(enable_19200)
    );

    freq_divider_with_enable #(
        .DIV_FACTOR(DIV_57600)
    ) div_57600 (
        .sys_clk(sys_clk),
        .nrst(nrst),
        .enable_out(enable_57600)
    );

    freq_divider_with_enable #(
        .DIV_FACTOR(DIV_115200)
    ) div_115200 (
        .sys_clk(sys_clk),
        .nrst(nrst),
        .enable_out(enable_115200)
    );

    // Edge detectors to create 1-clock pulses on rising edges of square waves
    edge_detector ed_9600   (.clk(sys_clk), .rst_n(nrst), .signal_in(enable_9600),   .pulse_out(tick_9600));
    edge_detector ed_19200  (.clk(sys_clk), .rst_n(nrst), .signal_in(enable_19200),  .pulse_out(tick_19200));
    edge_detector ed_57600  (.clk(sys_clk), .rst_n(nrst), .signal_in(enable_57600),  .pulse_out(tick_57600));
    edge_detector ed_115200 (.clk(sys_clk), .rst_n(nrst), .signal_in(enable_115200), .pulse_out(tick_115200));

    // Mux and register the output for a clean tick
    reg baud_tick_reg;
    reg baud_tick_mux;
    always @(*) begin
        case (baud_select_reg)
            2'b00:   baud_tick_mux = tick_9600;
            2'b01:   baud_tick_mux = tick_19200;
            2'b10:   baud_tick_mux = tick_57600;
            2'b11:   baud_tick_mux = tick_115200;
            default: baud_tick_mux = 1'b0;
        endcase
    end

    always @(posedge sys_clk or negedge nrst) begin
        if (!nrst)
            baud_tick_reg <= 1'b0;
        else
            baud_tick_reg <= baud_tick_mux;
    end

    assign baud_tick = baud_tick_reg;

endmodule
