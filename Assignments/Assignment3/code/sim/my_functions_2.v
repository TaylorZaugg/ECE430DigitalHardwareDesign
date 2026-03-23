`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Taylor Zaugg
// 
// Create Date: 11/05/2025 07:19:46 AM
// Design Name: 
// Module Name: my_functions
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
//	Tasks for testing soda_machine_top 	
//	uses input file "commands.txt" to perform test tasks.
//	Commands avaliable: 
//		ClkP "xx"	- Set clock frequency in ns. 
//		nReset		- Sends reset signal to the FSM
//		Cost "xxx"	- Sets cost of soda in cents
//		Dept "xx"	- Deposits single coin with cent value
//
//	These command results will get sent to a "results.txt" file. 
//		This file will display the clock tick the command was read in, and 
//		relevant information about the command used and values of the FSM.
//		ex. 
//			"Dept 25" 
//		in commands.txt will result in
//			"52000 ns: Deposit 25, total = 25"
//		in the results.txt document
//////////////////////////////////////////////////////////////////////////////////

module my_functions_2;

  integer fd_in, fd_out;     // file handles
  integer period;            // clock period in ns
  integer price;             // soda price
  integer total_coins;       // accumulated deposited coins

  reg [8*128:1] line;        // line buffer
  reg [8*32:1]  cmd;         // command token
  integer val;               // numeric argument
  
    // Clock generation task

  
    // Initialize variables
    task init_vars;
    begin
        period      = 10;
        price       = 0;
        total_coins = 0;
    end
    endtask
    
    // Open files
    task open_files;
        input [8*32:1] fname_in;
        input [8*32:1] fname_out;
        begin
          fd_in  = $fopen(fname_in, "r");
          fd_out = $fopen(fname_out, "w");
          if (fd_in == 0 || fd_out == 0) begin
            $display("File open error");
            $finish;
          end
        end
    endtask
    
    // Close files
    task close_files;
        begin
            $fclose(fd_in);
            $fclose(fd_out);
        end
    endtask

    // Reset pulse
    task gen_reset;
        output reg n_rst;
        begin
            n_rst = 1; #(period/4);
            n_rst = 0; #(period);
            n_rst = 1; #(2*period);
        end
    endtask

  // Read clock period from first line of file
  task get_clock_period;
      integer rc, fc;
      begin
        init_vars;  // Initialize defaults first
        
        fc = $fgetc(fd_in);
        if (fc != -1) begin
          rc = $ungetc(fc, fd_in);
          rc = $fgets(line, fd_in);
          rc = $sscanf(line, "%s %d", cmd, val);
          
          if (cmd == "ClkP") begin
            period = val;
            $display("[INIT] Clock period set to %0d ns from file", period);
          end
          else begin
            $display("[WARNING] First command is not ClkP, using default period=%0d ns", period);
          end
        end
        else begin
          $display("[WARNING] Empty file, using default period=%0d ns", period);
        end
        
        // Rewind file to beginning for full processing
        $fclose(fd_in);
        fd_in = $fopen("commands.txt", "r");
        if (fd_in == 0) begin
          $display("ERROR: Could not reopen input file");
          $finish;
        end
      end
  endtask


    task process_commands;
        input clk;
    
        output reg n_rst;
        output reg [7:0] coin_value;
        output reg [7:0] soda_price;
        output reg c;
        
        integer rc; // recent character
        integer fc; // First character
        
        begin
          init_vars();
          n_rst = 1;
          coin_value = 0;
          soda_price = 0;
    
          fc = $fgetc(fd_in);
          
          while (fc != -1) begin         // Check first character exists
            line = "";
            cmd  = "";
            val  = 0;
    
            rc = $ungetc(fc, fd_in);     // Put first character back in fgets
            rc = $fgets(line, fd_in);    // get line
    
            rc = $sscanf(line, "%s %d", cmd, val); // parse command + number
            
            $display("cmd: %s", cmd);
            $display("val: %d", val);
            
            if (cmd == "ClkP") begin
              period = val;
              $fdisplay(fd_out, "%0t ns: Clock period set to %0d", $time, period);
            end
            
            else if (cmd == "nReset") begin
              gen_reset(n_rst);
            end
            
            else if (cmd == "Mode") begin
              $fdisplay(fd_out, "%0t ns: Mode set to %s", $time, line[6*8 +:16]);
            end
            
            else if (cmd == "Cost") begin
              price = val;
              soda_price = val[7:0];
              $fdisplay(fd_out, "%0t ns: Cost: %0d", $time, price);
            end
            
            else if (cmd == "Done") begin
              if (line[1*8 +:5] == "price")
                $fdisplay(fd_out, "%0t ns: Soda price = %0d", $time, price);
              else if (line[1*8 +:5] == "coins")
                $fdisplay(fd_out, "%0t ns: Total coins deposited = %0d", $time, total_coins);
            end
            
            else if (cmd == "Dept") begin
             
              coin_value = val[7:0];                    // send coin value
              total_coins = total_coins + coin_value;   // total_coins save for debugging TODO remove later?
              $fdisplay(fd_out, "%0t ns: Deposit %0d, total = %0d", $time, coin_value, total_coins);
              
              if (price > 0 && total_coins >= price) begin
                $fdisplay(fd_out, "%0t ns: Soda dispensed", $time);
                total_coins = 0;
              end
              
              c = 1;            // flag coin was deposited                               
            end
            
            else begin
              $fdisplay(fd_out, "%0t ns: Unknown command [%s]", $time, cmd);
            end
    
            fc = $fgetc(fd_in);
          end
        end
    endtask

endmodule