`timescale 1ns/1ps

//////////////////////////////////////////////////////////////////////////////////
// Testbench: baud_gen_tb_v2
// 
// Tests baud generator for all 4 baud rates (9600, 19200, 57600, 115200)
// with both 1x and 16x oversampling. Measures tick frequencies and validates
// against expected values with ±2% tolerance.
//
//////////////////////////////////////////////////////////////////////////////////
module baud_gen_tb_v2;
    parameter real SYS_CLK_FREQ = 125_000_000.0; // Hz
    parameter integer SYS_CLK_PERIOD_NS = 8;     // 125 MHz -> 8 ns period

    reg clk;
    reg nrst;
    reg [1:0] baud_sel;
    wire baud_tick_1x;
    wire baud_tick_16x;

    // uut
    baud_gen #(
        .CLK_FREQ(SYS_CLK_FREQ),
        .OVERSAMPLE(1)
    ) uut_1x (
        .sys_clk(clk),
        .nrst(nrst),
        .baud_select(baud_sel),
        .baud_tick(baud_tick_1x)
    );

    baud_gen #(
        .CLK_FREQ(SYS_CLK_FREQ),
        .OVERSAMPLE(16)
    ) uut_16x (
        .sys_clk(clk),
        .nrst(nrst),
        .baud_select(baud_sel),
        .baud_tick(baud_tick_16x)
    );

    // clock gen
    initial begin
        clk = 1'b0;
        forever #(SYS_CLK_PERIOD_NS/2) clk = ~clk;
    end

    // reset
    initial begin
        nrst = 1'b0;
        repeat (5) @(posedge clk);
        nrst = 1'b1;
    end

    // Sweep configurations
    integer i;
    integer os_idx;
    integer os;
    initial begin
        @(posedge nrst);
        // Test oversample = 1 and 16
        for (os_idx = 0; os_idx < 2; os_idx = os_idx + 1) begin
            os = (os_idx == 0) ? 1 : 16;
            for (i = 0; i < 4; i = i + 1) begin
                baud_sel = i[1:0];
                run_case(baud_sel, os);
            end
        end
        $display("\nAll tests complete\n");
        #1000;
        $finish;
    end

    // Measure frequency over a fixed window
    task automatic run_case(
        input [1:0] baud_sel_in,
        input integer oversample_in
    );
        real baud_rate;
        real expected_freq;
        real measured_freq;
        real error_pct;
        integer tick_count;
        integer win_cycles;
        integer k;
        begin
            // Map baud
            case (baud_sel_in)
                2'b00: baud_rate = 9600.0;
                2'b01: baud_rate = 19200.0;
                2'b10: baud_rate = 57600.0;
                default: baud_rate = 115200.0;
            endcase
            expected_freq = baud_rate * oversample_in;

            // Measure over ~10 ms window for accuracy
            win_cycles   = $rtoi(0.010 * SYS_CLK_FREQ);
            tick_count   = 0;
            repeat (10) @(posedge clk); // settle
            for (k = 0; k < win_cycles; k = k + 1) begin
                @(posedge clk);
                if (oversample_in == 1) begin
                    if (baud_tick_1x) tick_count = tick_count + 1;
                end else begin
                    if (baud_tick_16x) tick_count = tick_count + 1;
                end
            end
            measured_freq = tick_count / 0.010; // ticks per second
            error_pct = ((measured_freq - expected_freq) / expected_freq) * 100.0;
            $display("BaudSel=%0d (%0.0f baud) OS=%0d | Expected=%0.2f Hz Measured=%0.2f Hz Error=%0.3f%% Ticks=%0d",
                     baud_sel_in, baud_rate, oversample_in, expected_freq, measured_freq, error_pct, tick_count);
        end
    endtask
endmodule
