`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: AES_Min_top_tb
//
// Description:
//  Drives the AES_Min_top for the video demonstration. 
//
//  The state tracker implementation has all states that the AES_Cntr FSM uses
//  however it can't track all states due to limitations in controller output signals.
//  An extra signal from the controler that directly tells it's current state would have 
//  been nice to implement for visibility but I didn't get to it.
//  This testbench would be fairly easy to change if that got added later.
//////////////////////////////////////////////////////////////////////////////////

module AES_Min_top_tb;
    reg         clk;
    reg         reset_n;
    reg         start;
    reg  [15:0] iv_in;
    reg  [15:0] data_in;
    reg  [15:0] key_in;
    reg  [3:0]  num_rounds;
    wire [15:0] data_out;

    // Instantiate uut
    AES_Min_top uut (
        .clk       (clk),
        .reset_n   (reset_n),
        .start     (start),
        .iv_in     (iv_in),
        .data_in   (data_in),
        .key_in    (key_in),
        .num_rounds(num_rounds),
        .data_out  (data_out)
    );

    // Internal done from controller (top does not expose done)
    wire cntr_done      = uut.u_cntr.done;
    // Tap internal controller signals for tracing
    wire [2:0]  cntr_state     = uut.u_cntr.current_state;
    wire [3:0]  cntr_round     = uut.u_cntr.round_idx;
    wire [15:0] cntr_state_reg = uut.u_cntr.state_reg;
    wire [15:0] cntr_round_key = uut.u_cntr.round_key;
    wire        mix_done       = uut.mix_done;
    wire [15:0] mix_out        = uut.mix_out;

    // Controller states for output tracking
    localparam IDLE      = 3'b000;
    localparam KEY_REQ   = 3'b001;
    localparam KEY_WAIT  = 3'b010;
    localparam INIT_ADD  = 3'b011;
    localparam ROUND_PRE = 3'b100;
    localparam MIX_WAIT  = 3'b101;
    localparam FINAL_ADD = 3'b110;
    localparam DONE_ST   = 3'b111;

    // Clock gen
    parameter CLK_PERIOD = 50; // 20 MHz example
    initial clk = 1'b0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // apply_reset resets the uut and initializes inputs
    task apply_reset;
    begin
        reset_n <= 1'b0;
        start   <= 1'b0;
        iv_in   <= 16'h0000;
        data_in <= 16'h0000;
        key_in  <= 16'h0000;
        num_rounds <= 4'd0;
        repeat (2) @(posedge clk);
        reset_n <= 1'b1;
        @(posedge clk);
    end
    endtask

    // run_case task: applies inputs, starts encryption, waits for done, and displays result

    task run_case; //usage: run_case(plaintext, key, iv, rounds);
        input [15:0] pt;
        input [15:0] key;
        input [15:0] iv;
        input [3:0]  rounds;
    begin
        // initialize and apply reset
        apply_reset;
        iv_in      <= iv;
        data_in    <= pt;
        key_in     <= key;
        num_rounds <= rounds;

        // send start signal
        @(posedge clk);
        start      <= 1'b1;
        @(posedge clk);
        start      <= 1'b0;

        // wait for done signal
        @(posedge cntr_done);
        $display("pt=%h key=%h iv=%h rounds=%0d -> ct=%h",
                 data_in, key_in, iv_in, num_rounds, data_out);
        @(negedge cntr_done);
    end

    endtask

    // Trace controller progress and print out state values along the way
    reg [2:0] prev_state;
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            prev_state <= IDLE;
        end else begin
            if (cntr_state != prev_state) begin
                case (cntr_state)
                    INIT_ADD:  
                        $display("INIT_ADD  round=%0d state=%h rk=%h",  cntr_round, cntr_state_reg, cntr_round_key);

                    ROUND_PRE: 
                        $display("ROUND_PRE round=%0d subshift=%h rk=%h",  cntr_round, mix_out, cntr_round_key);

                    MIX_WAIT:  
                        if (mix_done) 
                            $display("MIX_DONE  round=%0d state=%h mix_out=%h rk=%h",  cntr_round, cntr_state_reg, mix_out, cntr_round_key);
                    
                    FINAL_ADD: 
                        $display("FINAL_ADD round=%0d state=%h rk=%h",  cntr_round, cntr_state_reg, cntr_round_key);
                    
                    DONE_ST:   
                        $display("DONE      round=%0d ct=%h",  cntr_round, data_out);
                    default: ;
                endcase
                prev_state <= cntr_state;
            end
        end
    end

    // Simulation output for video demo
    initial begin
        // Test vectors (plaintext/key fixed)
        $display("Starting AES_Min_top tests");
        // Format: plaintext, key, iv, num_rounds

        // 4 rounds
        //TA
        $display("TA");
        run_case(16'h5441, 16'hFACE, 16'hBEEF, 4'd4); //TA = 16'h5441
        //YL
        $display("YL");
        run_case(16'h594C, 16'hFACE, 16'hBEEF, 4'd4); //YL = 16'h594C
        $display("");
        
        // 9 rounds
        //TA
        $display("TA");
        run_case(16'h5441, 16'hFACE, 16'hBEAD, 4'd9); //TA = 16'h5441
        //YL
        $display("YL");
        run_case(16'h594C, 16'hFACE, 16'hBEAD, 4'd9); //YL = 16'h594C
        $display("");
        
        //12 rounds
        //TA
        $display("TA");
        run_case(16'h5441, 16'hFACE, 16'hCAFE, 4'd12); //TA = 16'h5441
        //YL
        $display("YL");
        run_case(16'h594C, 16'hFACE, 16'hCAFE, 4'd12); //YL = 16'h594C
        
        $display("AES_Min_top tests completed");
        $finish;
    end
endmodule
