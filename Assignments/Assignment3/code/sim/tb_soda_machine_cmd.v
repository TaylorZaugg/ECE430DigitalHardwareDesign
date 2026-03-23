`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Taylor Zaugg
// 
// Create Date: 11/05/2025 07:39:21 AM
// Design Name: 
// Module Name: tb_soda_machine_cmd
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//include "my_functions_2.v";

module tb_soda_machine_cmd;

    reg clk;              // Clock    
    reg n_rst = 1;        // negative edge reset

    // DUT signals
    reg [7:0] a,          // 8 bit input,     value of deposited coin
              s;          // 8 bit input,     cost of soda
    reg c;                // 1 bit input,     flag for when coin is deposited
  
    wire d;               // 1 bit output,    set to 1 when total value coins >= cost of soda
    wire [7:0] tot_out;   // total coin value, mostly for debugging

    reg clock_enable;     // Set after getting clock period from commands to start clock

  // Instantiate DUT
  soda_machine_top dut(
    .clk(clk),          // driving clock
    .nrst(n_rst),       // negative edge reset, asyncronous
    .c(c),              // 1 bit input,     flag for when coin is deposited
    .a(a),              // 8 bit input,     value of deposited coin
    .s(s),              // 8 bit input,     cost of soda
    .d(d),              // 1 bit output,    set to 1 when total value coins >= cost of soda
    .tot_out(tot_out)   // total coin value, mostly for debugging
  );

  // Instantiate function module
  // main tasks to use, open_files, close_files, process_commands
  my_functions_2 my_func();

  // ===== CLOCK GENERATOR =====
    initial begin
        clk = 0;
        wait(clock_enable);  // WAIT FOR PERIOD TO BE SET
        $display("[CLOCK] Starting with period=%0d ns", my_func.period);
        forever #(my_func.period/2) clk = ~clk;
    end 

 // ===== MAIN TEST =====
  initial begin
    // Initialize
    clock_enable = 0;
    n_rst = 1;
    a = 0;
    s = 1;  //start as 1c so FSM isn't stuck in dispense loop
    c = 0;
    
    $display("\n========== TESTBENCH START ==========");
    
    // Open and read period
    my_func.open_files("commands.txt", "results.txt");
    my_func.get_clock_period();
    
    // Start clock
    clock_enable = 1;
    #(my_func.period * 2); // Let it run a little
    
    // Process commands
    my_func.process_commands(clk, n_rst, a, s, c);
    
    // Cleanup
    my_func.close_files();
    #(my_func.period * 5);
    
    $display("========== TESTBENCH END ==========\n");
    $finish;
  end
    
endmodule
