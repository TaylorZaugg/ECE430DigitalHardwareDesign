`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench Name: uart_tx_v2_full_tb
//
// Description:
//   Self-checking UART TX testbench targeting uart_tx_v3.
//   Sweeps baud rate, data bits (7/8), parity (none/odd/even), stop bits (1/2),
//   and varied data patterns. Captures TX bits mid-bit and compares against
//   expected framing (LSB-first start/data/parity/stop).
//
//////////////////////////////////////////////////////////////////////////////////
module uart_tx_v2_full_tb;
    localparam integer CLK_FREQ_TB = 125_000_000; // 125 MHz test clock
    localparam integer CLK_PERIOD  = 100;        // ns

    reg        clk;
    reg        reset_n;
    reg        tx_valid;
    reg [1:0]  tx_baud_rate;
    reg        tx_data_bits;
    reg [7:0]  tx_data;
    reg        tx_stop_bits;
    reg [1:0]  tx_parity;

    wire       tx;
    wire       tx_ready;
    wire [2:0] state_debug;
    wire       baud_tick_debug;

    integer pass_cnt = 0;
    integer fail_cnt = 0;

    // clock
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // uut
    uart_tx_v3 #(
        .CLK_FREQ(CLK_FREQ_TB)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .tx_ready(tx_ready),
        .tx_valid(tx_valid),
        .tx_baud_rate(tx_baud_rate),
        .tx_data_bits(tx_data_bits),
        .tx_data(tx_data),
        .tx_stop_bits(tx_stop_bits),
        .tx_parity(tx_parity),
        .tx(tx),
        .state_debug(state_debug),
        .baud_tick_debug(baud_tick_debug)
    );

    // Reset and run test cases
    initial begin
        tx_valid     = 0;
        tx_baud_rate = 2'b00;
        tx_data_bits = 1'b1;
        tx_data      = 8'h00;
        tx_stop_bits = 1'b0;
        tx_parity    = 2'b00;

        reset_n = 0;
        repeat (5) @(posedge clk);
        reset_n = 1;
        repeat (5) @(posedge clk);

        // Sweep configurations
        // baud=9600, 8 data bits, no parity, 1 stop, data=0xA5 (165)
        run_case(2'b00, 1'b1, 1'b0, 2'b00, 8'hA5, "8N1@9600 data=165");
        // baud=19200, 7 data bits, odd parity, 2 stop, data=0x55 (85)
        run_case(2'b01, 1'b0, 1'b1, 2'b01, 8'h55, "7O2@19200 data=85");
        // baud=57600, 8 data bits, even parity, 1 stop, data=0x3C (60)
        run_case(2'b10, 1'b1, 1'b0, 2'b10, 8'h3C, "8E1@57600 data=60");
        // baud=115200, 8 data bits, no parity, 2 stop, data=0xFF (255)
        run_case(2'b11, 1'b1, 1'b1, 2'b00, 8'hFF, "8N2@115200 data=255");
        // baud=9600, 7 data bits, even parity, 1 stop, data=0x7F (127)
        run_case(2'b00, 1'b0, 1'b0, 2'b10, 8'h7F, "7E1@9600 data=127");
        // baud=19200, 8 data bits, odd parity, 2 stop, data=0x00 (0)
        run_case(2'b01, 1'b1, 1'b1, 2'b01, 8'h00, "8O2@19200 data=0");
        // baud=57600, 8 data bits, no parity, 1 stop, data=0x01 (1)
        run_case(2'b10, 1'b1, 1'b0, 2'b00, 8'h01, "8N1@57600 data=1");
        // baud=115200, 7 data bits, even parity, 2 stop, data=0x40 (64)
        run_case(2'b11, 1'b0, 1'b1, 2'b10, 8'h40, "7E2@115200 data=64");
        // Additional coverage
        // baud=9600, 8 data bits, odd parity, 1 stop, data=0xC3 (195)
        run_case(2'b00, 1'b1, 1'b0, 2'b01, 8'hC3, "8O1@9600 data=195");
        // baud=19200, 8 data bits, even parity, 2 stop, data=0x99 (153)
        run_case(2'b01, 1'b1, 1'b1, 2'b10, 8'h99, "8E2@19200 data=153");
        // baud=57600, 7 data bits, no parity, 1 stop, data=0x12 (18)
        run_case(2'b10, 1'b0, 1'b0, 2'b00, 8'h12, "7N1@57600 data=18");
        // baud=115200, 7 data bits, odd parity, 1 stop, data=0x2A (42)
        run_case(2'b11, 1'b0, 1'b0, 2'b01, 8'h2A, "7O1@115200 data=42");
        // baud=9600, 8 data bits, even parity, 1 stop, data=0x00 (0)
        run_case(2'b00, 1'b1, 1'b0, 2'b10, 8'h00, "8E1@9600 data=0");
        // baud=19200, 8 data bits, no parity, 2 stop, data=0xF0 (240)
        run_case(2'b01, 1'b1, 1'b1, 2'b00, 8'hF0, "8N2@19200 data=240");
        // baud=57600, 7 data bits, even parity, 2 stop, data=0x55 (85)
        run_case(2'b10, 1'b0, 1'b1, 2'b10, 8'h55, "7E2@57600 data=85");
        // baud=115200, 8 data bits, odd parity, 2 stop, data=0x81 (129)
        run_case(2'b11, 1'b1, 1'b1, 2'b01, 8'h81, "8O2@115200 data=129");

        $display("\nSimulation complete. Pass=%0d Fail=%0d", pass_cnt, fail_cnt);
        #1000;
        $finish;
    end

    // runcase task for a single transmission and verification
    task automatic run_case(
        input [1:0] baud_sel,
        input       data_bits,
        input       stop_bits,
        input [1:0] parity_sel,
        input [7:0] data,
        input [255:0] tag
    );
        integer i;
        integer total_bits;
        integer baud_div;
        integer half_clks;
        reg [15:0] expected;
        reg [15:0] received;
        reg [15:0] mask;
        reg        mismatch;
        reg [7:0] effective_data;
        reg       parity_bit;
    begin
        // Timing parameters per baud
        case (baud_sel)
            2'b00: baud_div = CLK_FREQ_TB / 9600;
            2'b01: baud_div = CLK_FREQ_TB / 19200;
            2'b10: baud_div = CLK_FREQ_TB / 57600;
            default: baud_div = CLK_FREQ_TB / 115200;
        endcase
        half_clks = baud_div/2;

        effective_data = data_bits ? data : {1'b0, data[6:0]};
        parity_bit = (parity_sel == 2'b01) ? ~^effective_data : ^effective_data;

        expected = 0;
        received = 0;
        total_bits = 0;
        expected[total_bits] = 1'b0; // start
        total_bits = total_bits + 1;
        for (i = 0; i < (data_bits ? 8 : 7); i = i + 1)
            expected[total_bits + i] = effective_data[i];
        total_bits = total_bits + (data_bits ? 8 : 7);
        if (parity_sel != 2'b00) begin
            expected[total_bits] = parity_bit;
            total_bits = total_bits + 1;
        end
        expected[total_bits] = 1'b1; // stop1
        total_bits = total_bits + 1;
        if (stop_bits) begin
            expected[total_bits] = 1'b1; // stop2
            total_bits = total_bits + 1;
        end

        // Handshake
        @(posedge clk);
        wait (tx_ready === 1'b1);
        tx_baud_rate <= baud_sel;
        tx_data_bits <= data_bits;
        tx_data      <= data;
        tx_stop_bits <= stop_bits;
        tx_parity    <= parity_sel;
        tx_valid     <= 1'b1;
        @(posedge clk);
        tx_valid     <= 1'b0;

        // Capture start bit mid-bit, then subsequent bits mid-bit after each baud edge
        @(negedge tx);
        repeat (half_clks) @(posedge clk);
        received[0] = tx;
        for (i = 1; i < total_bits; i = i + 1) begin
            @(posedge baud_tick_debug);
            repeat (half_clks) @(posedge clk);
            received[i] = tx;
        end

        mask = (total_bits == 16) ? 16'hFFFF : (16'hFFFF >> (16 - total_bits));
        mismatch = |(((received ^ expected) & mask));

        if (!mismatch) begin
            pass_cnt = pass_cnt + 1;
            $display("PASS %-12s bits=%0d rx=%b exp=%b", tag, total_bits, received & mask, expected & mask);
        end else begin
            fail_cnt = fail_cnt + 1;
            $display("FAIL %-12s bits=%0d rx=%b exp=%b", tag, total_bits, received & mask, expected & mask);
        end

        // Idle time between frames
        @(posedge baud_tick_debug);
        @(posedge baud_tick_debug);
    end
    endtask
endmodule
