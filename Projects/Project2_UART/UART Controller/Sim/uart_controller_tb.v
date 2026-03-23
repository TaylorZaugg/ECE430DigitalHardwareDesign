`timescale 1ns/1ps

//////////////////////////////////////////////////////////////////////////////////
// Testbench: uart_controller_tb
// 
// Description:
//   Comprehensive testbench for the uart_controller module. Exercises all FSM 
//   states through register read/write transactions, validates proper handshaking 
//   with TX and RX interfaces, and injects test data and error conditions.
//   
// Test Coverage:
//   - Register writes: Configuration register (0x01) and TX data register (0x10)
//   - Register reads: Status (0x00), Config (0x01), TX (0x10), and RX (0x11) 
//   - Configuration propagation to receiver module (config_valid/config_ready)
//   - TX data handshake with transmitter (tx_valid/tx_ready)
//   - RX data reception with error injection (parity_err, stop_err)
//   - FSM state transitions: IDLE → WRITE_CONFIG/WRITE_TX/READ_RESP/READ_RX_WAIT → IDLE
//   - System interface ready/valid handshaking
//
// Test tasks:
//   - write_reg(addr, data): Write to register via system interface
//   - read_reg(addr): Read from register via system interface
//   - test_writes(): Exercise write transactions
//   - test_reads(): Exercise read transactions (including RX wait)
//   - test_rx_reception(): Emulate RX module providing data and errors
//
// Emulated Interfaces:
//   - tx_ready: Tied high (transmitter always ready in test)
//   - config_ready: Tied high (receiver always ready in test)
//   - rx_valid: Injected dynamically to simulate receiver data arrival
//   - rx_data, rx_error: Injected test values to verify data capture
//
//////////////////////////////////////////////////////////////////////////////////
module uart_controller_tb;

    localparam CLK_HALF = 4; // 125 MHz -> 8 ns period

    reg clk = 1'b0;
    always #CLK_HALF clk = ~clk;

    reg reset_n = 1'b0;

    // System interface
    reg        system_valid      = 1'b0;
    reg [1:0]  system_address    = 2'b00;
    reg        system_write      = 1'b0;
    reg [7:0]  system_write_data = 8'h00;
    reg        system_read_ready = 1'b0;
    wire       system_ready;
    wire       system_read_valid;
    wire [7:0] system_read_data;

    // TX interface (emulated tx_ready tied high)
    reg        tx_ready = 1'b1;
    wire       tx_valid;
    wire [1:0] tx_baud_rate;
    wire       tx_data_bits;
    wire [7:0] tx_data;
    wire       tx_stop_bits;
    wire [1:0] tx_parity;

    // RX config interface
    wire       config_valid;
    reg        config_ready = 1'b1;
    wire [1:0] config_baud_rate;
    wire       config_data_bits;
    wire       config_stop_bits;
    wire [1:0] config_parity;

    // RX read interface (emulated)
    wire       rx_ready;
    reg        rx_valid = 1'b0;
    reg [7:0]  rx_data  = 8'h00;
    reg [1:0]  rx_error = 2'b00;

    // Registers for reads
    reg [7:0] rd;
    reg [7:0] rx_rd;

    uart_controller uut ( // Instantiate the UART controller
        .clk(clk),
        .reset_n(reset_n),
        .system_ready(system_ready),
        .system_valid(system_valid),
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

    // Perform a register write
    task automatic write_reg;
        input [1:0] addr;
        input [7:0] data;
        begin
            wait (system_ready);
            @(posedge clk);
            system_valid      <= 1'b1;
            system_write      <= 1'b1;
            system_address    <= addr;
            system_write_data <= data;
            @(posedge clk);
            system_valid      <= 1'b0;
            system_write      <= 1'b0;
            system_address    <= 2'b00;
            system_write_data <= 8'h00;
            // Wait for controller to return idle
            wait (system_ready);
        end
    endtask

    // Perform a simple register read (non-receive)
    task automatic read_reg;
        input  [1:0] addr;
        output [7:0] data_out;
        begin
            wait (system_ready);
            @(posedge clk);
            system_valid   <= 1'b1;
            system_write   <= 1'b0;
            system_address <= addr;
            @(posedge clk);
            system_valid   <= 1'b0;
            system_address <= 2'b00;
            // Wait for read valid
            wait (system_read_valid);
            data_out = system_read_data;
            system_read_ready <= 1'b1;
            @(posedge clk);
            system_read_ready <= 1'b0;
            wait (system_ready);
        end
    endtask

    // Read receive register with supplied RX data/error
    task automatic read_receive_with_mock;
        input  [7:0] rx_payload;
        input  [1:0] rx_err;
        output [7:0] data_out;
        begin
            wait (system_ready);
            @(posedge clk);
            system_valid   <= 1'b1;
            system_write   <= 1'b0;
            system_address <= 2'b11; // receive register
            @(posedge clk);
            system_valid   <= 1'b0;
            system_address <= 2'b00;

            // Wait for controller to assert rx_ready, then provide rx_valid/data/error
            wait (rx_ready);
            rx_data  <= rx_payload;
            rx_error <= rx_err;
            rx_valid <= 1'b1;
            @(posedge clk);
            rx_valid <= 1'b0;

            // Wait for read response
            wait (system_read_valid);
            data_out = system_read_data;
            system_read_ready <= 1'b1;
            @(posedge clk);
            system_read_ready <= 1'b0;
            wait (system_ready);
        end
    endtask

    initial begin
        $display("uart_controller_tb: starting");

        // Reset sequence
        reset_n <= 1'b0;
        repeat (4) @(posedge clk);
        reset_n <= 1'b1;
        repeat (4) @(posedge clk);

        // 1) Write/read config register (115200, 8N1 -> 0x07)
        write_reg(2'b01, 8'h07);
        read_reg(2'b01, rd);
        $display("TEST1: cfg write 0x07 expect read 0x07 -> got 0x%0h : %s",
                 rd, (rd == 8'h07) ? "PASS" : "FAIL");

        // 2) Write transmit register (0xA5) and observe tx_valid pulse
        fork
            begin
                write_reg(2'b10, 8'hA5);
            end
            begin
                wait (tx_valid);
                $display("TEST2: TX request data=0xA5 cfg(parity/stop/baud)=%b/%b/%b -> observed data=0x%0h cfg=%b/%b/%b : %s",
                         tx_parity, tx_stop_bits, tx_baud_rate,
                         tx_data, tx_parity, tx_stop_bits, tx_baud_rate,
                         (tx_data == 8'hA5 && tx_parity==2'b00 && tx_stop_bits==1'b0 && tx_baud_rate==2'b11) ? "PASS" : "FAIL");
                @(posedge clk);
            end
        join

        // 3) Read status register after reset/error update
        read_reg(2'b00, rd);
        $display("TEST3: Status after reset expect tx_ready=1 rx_error=00 -> got 0x%0h : %s",
                 rd, (rd[0]==1'b1 && rd[2:1]==2'b00) ? "PASS" : "FAIL");

        // 4) Read receive register with mock data/error and verify status updates
        read_receive_with_mock(8'h5A, 2'b01, rx_rd);
        $display("TEST4: RX read data expect 0x5A err=01 -> got data=0x%0h : %s",
                 rx_rd, (rx_rd==8'h5A) ? "PASS" : "FAIL");

        // 5) Read status to confirm rx_error latched
        read_reg(2'b00, rd);
        $display("TEST5: Status expect rx_error=01 -> got 0x%0h : %s",
                 rd, (rd[2:1]==2'b01) ? "PASS" : "FAIL");

        // 6) Write config to 19.2k, 7O2 (parity odd, two stop) -> parity=01 stop=1 data=0 baud=01 => 0x19
        write_reg(2'b01, 8'h19);
        read_reg(2'b01, rd);
        $display("TEST6: cfg write 0x19 (7O2@19.2k) expect read 0x19 -> got 0x%0h : %s",
                 rd, (rd==8'h19) ? "PASS" : "FAIL");

        // 7) Transmit another byte under new config, check tx outputs update
        fork
            begin
                write_reg(2'b10, 8'h3C);
            end
            begin
                wait (tx_valid);
                $display("TEST7: TX under cfg 0x19 expect data=0x3C baud=01 parity=01 stop=1 data_bits=0 -> got data=0x%0h baud=%b parity=%b stop=%b data_bits=%b : %s",
                         tx_data, tx_baud_rate, tx_parity, tx_stop_bits, tx_data_bits,
                         (tx_data==8'h3C && tx_baud_rate==2'b01 && tx_parity==2'b01 && tx_stop_bits==1'b1 && tx_data_bits==1'b0) ? "PASS" : "FAIL");
                @(posedge clk);
            end
        join

        // 8) Receive with no error, ensure status clears previous error
        read_receive_with_mock(8'h99, 2'b00, rx_rd);
        read_reg(2'b00, rd);
        $display("TEST8: Clean RX expect rx_error=00 -> status=0x%0h : %s",
                 rd, (rd[2:1]==2'b00) ? "PASS" : "FAIL");

        // 9) Attempt write to status register (ignored)
        write_reg(2'b00, 8'hFF);
        read_reg(2'b00, rd);
        $display("TEST9: Write to status ignored expect unchanged rx_error bits -> status=0x%0h : %s",
                 rd, (rd[2:1]==2'b00) ? "PASS" : "FAIL");

        // 10) Attempt read of transmit register (should return 0)
        read_reg(2'b10, rd);
        $display("TEST10: Read transmit reg expect 0 -> got 0x%0h : %s",
                 rd, (rd==8'h00) ? "PASS" : "FAIL");

        // 11) Receive with stop-bit error and verify status updates to 10
        read_receive_with_mock(8'hA0, 2'b10, rx_rd);
        read_reg(2'b00, rd);
        $display("TEST11: RX stop error expect status bits2:1=10 -> status=0x%0h : %s",
                 rd, (rd[2:1]==2'b10) ? "PASS" : "FAIL");

        $display("uart_controller_tb: completed");
        #100;
        $finish;
    end

endmodule
