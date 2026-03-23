`timescale 1ns/1ps

// testbench for uart_rx
// tests configuration changes, UART traffic generation, controller read handshake,
// and error detection (parity and stop bit).

module uart_rx_tb;

    localparam CLK_FREQ   = 125_000_000;
    localparam OVERSAMPLE = 16;
    localparam CLK_HALF   = 4; // 125 MHz => 8 ns period

    reg clk = 1'b0;
    always #CLK_HALF clk = ~clk;

    // uut signals
    reg        reset = 1'b0; // active-low synchronous
    reg        config_valid = 1'b0;
    reg [1:0]  config_baud_rate = 2'b11; // default 115200
    reg        config_data_bits = 1'b1;  // default 8 bits
    reg        config_stop_bits = 1'b0;  // default 1 stop
    reg [1:0]  config_parity    = 2'b00; // default none
    wire       config_ready;

    // Monitor baud pulses for waveform visibility
    wire       baud_tick_debug;      // oversampled (OVERSAMPLE)
    wire       baud_tick_1x_debug;   // 1x bit-rate tick (undersampled view)

    reg        rx_ready = 1'b0;
    wire       rx_valid;
    wire [7:0] rx_data;
    wire [1:0] rx_error;
    reg        rx = 1'b1; // UART line idles high

    // Captured results for scoreboard
    reg [7:0] last_rx_data;
    reg [1:0] last_rx_err;

    uart_rx #(
        .CLK_FREQ(CLK_FREQ),
        .OVERSAMPLE(OVERSAMPLE)
    ) uut (
        .clk(clk),
        .reset(reset),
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
        .rx(rx)
    );

    // Baud monitor
    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .OVERSAMPLE(OVERSAMPLE)
    ) baud_mon (
        .sys_clk(clk),
        .nrst(reset),
        .baud_select(config_baud_rate),
        .baud_tick(baud_tick_debug)
    );

    // Bit-rate (1x) baud monitor to easily spot frame boundaries
    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .OVERSAMPLE(1)
    ) baud_mon_1x (
        .sys_clk(clk),
        .nrst(reset),
        .baud_select(config_baud_rate),
        .baud_tick(baud_tick_1x_debug)
    );

    //  Calculate baud division cycles for current config
    function integer baud_div_cycles;
        input [1:0] sel;
        begin
            case (sel)
                2'b00: baud_div_cycles = CLK_FREQ / (9600   * OVERSAMPLE);  // 814
                2'b01: baud_div_cycles = CLK_FREQ / (19200  * OVERSAMPLE);  // 407
                2'b10: baud_div_cycles = CLK_FREQ / (57600  * OVERSAMPLE);  // 136
                default: baud_div_cycles = CLK_FREQ / (115200 * OVERSAMPLE); // 68
            endcase
        end
    endfunction

    // Expected parity bit for a payload
    function automatic parity_bit_calc;
        input [7:0] data;
        input       data_bits_sel;
        input [1:0] parity_sel;
        reg [7:0] masked;
        begin
            masked = data_bits_sel ? data : {1'b0, data[6:0]};
            case (parity_sel)
                2'b01: parity_bit_calc = ~^masked; // odd
                2'b10: parity_bit_calc =  ^masked; // even
                default: parity_bit_calc = 1'b0;
            endcase
        end
    endfunction

    // Apply configuration when the uut is ready
    task apply_config;
        input [1:0] baud;
        input       data_bits_sel;
        input       stop_bits_sel;
        input [1:0] parity_sel;
        begin
            config_baud_rate <= baud;
            config_data_bits <= data_bits_sel;
            config_stop_bits <= stop_bits_sel;
            config_parity    <= parity_sel;
            config_valid     <= 1'b1;
            @(posedge clk);
            while (!config_ready) @(posedge clk);
            config_valid <= 1'b0;
            @(posedge clk);
            $display("[%0t] CONFIG  baud_sel=%b (%0d bits, %0d stop, parity=%b)",
                     $time, baud, data_bits_sel ? 8 : 7, stop_bits_sel ? 2 : 1, parity_sel);
        end
    endtask

    // UART traffic generator
    task send_uart_frame;
        input [7:0] payload;
        input       data_bits_sel;
        input [1:0] parity_sel;
        input       stop_bits_sel;
        input       force_parity_err;
        input       force_stop_err;
        integer bit_clocks;
        integer i;
        reg parity_bit;
        integer data_len;
        begin
            bit_clocks = baud_div_cycles(config_baud_rate) * OVERSAMPLE;
            data_len   = data_bits_sel ? 8 : 7;
            parity_bit = parity_bit_calc(payload, data_bits_sel, parity_sel);
            if (parity_sel != 2'b00 && force_parity_err)
                parity_bit = ~parity_bit;

            // Idle period before frame
            rx <= 1'b1;
            repeat (bit_clocks) @(posedge clk);

            // Start bit
            rx <= 1'b0;
            repeat (bit_clocks) @(posedge clk);

            // Data bits LSB-first 
            for (i = 0; i < data_len; i = i + 1) begin
                rx <= payload[i];
                repeat (bit_clocks) @(posedge clk);
            end

            // Parity (if enabled)
            if (parity_sel != 2'b00) begin
                rx <= parity_bit;
                repeat (bit_clocks) @(posedge clk);
            end

            // Stop bits (1 or 2), with optional error injection
            rx <= force_stop_err ? 1'b0 : 1'b1;
            repeat (bit_clocks) @(posedge clk);
            if (stop_bits_sel) begin
                rx <= force_stop_err ? 1'b0 : 1'b1;
                repeat (bit_clocks) @(posedge clk);
            end

            // Return to idle
            rx <= 1'b1;
            repeat (bit_clocks) @(posedge clk);
        end
    endtask

    // Controller read interface helper wait for rx_valid then handshake once
    task wait_and_consume;
        begin
            wait (rx_valid);
            last_rx_data = rx_data;
            last_rx_err  = rx_error; 
            $display("[%0t] RX     data=0x%02h err=%b", $time, rx_data, rx_error);
            rx_ready <= 1'b1;
            @(posedge clk);
            rx_ready <= 1'b0;
        end
    endtask

    // Test sequence
    initial begin
        $display("==== uart_rx_tb: starting comprehensive tests ===="); 

        // Hold reset low briefly
        reset <= 1'b0;
        repeat (5) @(posedge clk);
        reset <= 1'b1;
        repeat (10) @(posedge clk);

        // Test 1: 9600, 8N1, expect clean receive
        apply_config(2'b00, 1'b1, 1'b0, 2'b00);
        send_uart_frame(8'hA5, 1'b1, 2'b00, 1'b0, 1'b0, 1'b0); // hA5 = 10100101
        wait_and_consume();
        if (last_rx_data !== 8'hA5 || last_rx_err !== 2'b00)
            $display("TEST1 FAIL");
        else
            $display("TEST1 PASS");

        // Test 2: 19.2k, 7E1, verify 7-bit data path
        apply_config(2'b01, 1'b0, 1'b0, 2'b10); // even parity 
        send_uart_frame(8'h55, 1'b0, 2'b10, 1'b0, 1'b0, 1'b0); // h55 = 01010101
        wait_and_consume();
        if (last_rx_data !== 8'h55 || last_rx_err !== 2'b00)
            $display("TEST2 FAIL");
        else
            $display("TEST2 PASS");

        // Test 3: 57.6k, 8O2, verify parity/stop path
        apply_config(2'b10, 1'b1, 1'b1, 2'b01); // odd parity, 2 stop
        send_uart_frame(8'h3C, 1'b1, 2'b01, 1'b1, 1'b0, 1'b0); // h3C = 00111100
        wait_and_consume();
        if (last_rx_data !== 8'h3C || last_rx_err !== 2'b00)
            $display("TEST3 FAIL");
        else
            $display("TEST3 PASS");

        // Test 4: 115.2k, 8N2, throughput at highest baud
        apply_config(2'b11, 1'b1, 1'b1, 2'b00);
        send_uart_frame(8'hFF, 1'b1, 2'b00, 1'b1, 1'b0, 1'b0); // hFF = 11111111
        wait_and_consume();
        if (last_rx_data !== 8'hFF || last_rx_err !== 2'b00)
            $display("TEST4 FAIL");
        else
            $display("TEST4 PASS");

        // Test 5: Parity error injection (expect parity_err=1)
        apply_config(2'b11, 1'b1, 1'b0, 2'b10); // even parity
        send_uart_frame(8'h0F, 1'b1, 2'b10, 1'b0, 1'b1, 1'b0); // force bad parity  
                                                                // h0F = 00001111
        wait_and_consume();
        if (last_rx_err !== 2'b01)
            $display("TEST5 FAIL (expected parity error)");
        else
            $display("TEST5 PASS");

        // Test 6: Stop bit error injection (expect stop_err=1)
        apply_config(2'b01, 1'b1, 1'b0, 2'b00); // 19200, no parity
        send_uart_frame(8'hF0, 1'b1, 2'b00, 1'b0, 1'b0, 1'b1); // force bad stop
                                                               // hF0 = 11110000
        wait_and_consume();
        if (last_rx_err !== 2'b10)
            $display("TEST6 FAIL (expected stop error)");
        else
            $display("TEST6 PASS");

        // Test 7: 19.2k, 7O1 (odd parity)
        apply_config(2'b01, 1'b0, 1'b0, 2'b01);
        send_uart_frame(8'h2A, 1'b0, 2'b01, 1'b0, 1'b0, 1'b0); // h2A = 00101010
        wait_and_consume();
        if (last_rx_data !== 8'h2A || last_rx_err !== 2'b00)
            $display("TEST7 FAIL");
        else
            $display("TEST7 PASS");

        // Test 7: 115200, 8N2 (two stop bits, no parity)
        apply_config(2'b11, 1'b1, 1'b1, 2'b00);
        send_uart_frame(8'hC3, 1'b1, 2'b00, 1'b1, 1'b0, 1'b0); // hC3 = 11000011
        wait_and_consume();
        if (last_rx_data !== 8'hC3 || last_rx_err !== 2'b00)
            $display("TEST8 FAIL");
        else
            $display("TEST8 PASS");

        // Test 8: Back-to-back frames at 115200 8N1 (throughput)
        apply_config(2'b11, 1'b1, 1'b0, 2'b00);
        send_uart_frame(8'h12, 1'b1, 2'b00, 1'b0, 1'b0, 1'b0); // h12 = 00010010
        wait_and_consume();
        if (last_rx_data !== 8'h12 || last_rx_err !== 2'b00)
            $display("TEST8 FAIL (first frame)");
        else begin
            send_uart_frame(8'h34, 1'b1, 2'b00, 1'b0, 1'b0, 1'b0);
            wait_and_consume();
            if (last_rx_data !== 8'h34 || last_rx_err !== 2'b00)
                $display("TEST8 FAIL (second frame)");
            else
                $display("TEST8 PASS");
        end

        // Done
        repeat (200) @(posedge clk);
        $display("==== uart_rx_tb: completed ====");
        $finish;
    end

endmodule
