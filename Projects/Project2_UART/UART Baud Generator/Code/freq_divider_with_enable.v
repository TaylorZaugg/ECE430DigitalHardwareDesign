`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: freq_divider_with_enable
// 
// Description:
//   Frequency divider that generates about 50% duty square wave.
//   Aligns baud timing so each bit has roughly half-period high/low.
//
// Parameters:
//   DIV_FACTOR  - Number of system clocks per output period
//
//////////////////////////////////////////////////////////////////////////////////

module freq_divider_with_enable #(
    parameter DIV_FACTOR  = 100_000_000   // Total period in system clocks
)(
    input  wire sys_clk,
    input  wire nrst,
    output reg  enable_out
);

    // Counter needs enough bits to count to DIV_FACTOR so the 'division' doesnt get weird
    reg [$clog2(DIV_FACTOR)-1:0] counter;
    
    // Use posedge to align baud_tick edges with system logic sampling.
    // Generate ~50% duty: high for DIV_FACTOR/2 clocks, low for DIV_FACTOR/2 clocks.
    always @(posedge sys_clk or negedge nrst) begin
        if (!nrst) begin
            counter    <= 0;
            enable_out <= 0;
        end else begin
            if (counter == (DIV_FACTOR/2 - 1)) begin
                counter    <= 0;
                enable_out <= ~enable_out; // toggle every half-period
            end else begin
                counter <= counter + 1;
            end
        end
    end

endmodule
