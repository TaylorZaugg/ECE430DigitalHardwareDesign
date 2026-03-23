/* a timescale directive is used to specify that 
The simulation time unit is 1 ns and
The simulation timestep is 10 ps */

`timescale 1 ns/10 ps

// Main testbench simulaiton of the full_adder_2bit


// testbench module has no ports
module tb_full_adder_2bit();

//signal declarations
// inputs are declared as reg
    reg [1:0] tb_a , tb_b;      //2bit input a and input b
    reg tb_cin;                 //carry in. This isn't used, but is required to be here
  
// outputs are declared as wire
    wire [1:0] tb_op;           //output
    wire tb_cout;               //carry out
    
// other declaration
    parameter period=50; 
    /* a constant value of 50ns used to space the inputs */
    integer i;                  //for the for loop later
    
// instantiate the unit under test
    full_adder_2bit uut (
        .a(tb_a),
        .b(tb_b),
        .cin(tb_cin),
        .op(tb_op),
        .cout(tb_cout)
    );
    
//in-line stimulus
    initial
/* initial block executes only once and
the statements within executes sequentially */

    begin
    
        tb_a = 0;               // Ensure inputs are 0 to start
        tb_b = 0;
        tb_cin = 0;             // cin will remain 0 for all tests
        
// Test all input combinations in for loop. Using Concatenation to increment through all a1b1 and a0b0 combinations
        for (i = 0; i < 16; i = i+1)
            begin
            {tb_a, tb_b} = i;   // Concatenate into a single counter covers from (0b00 + 0b00) to (0b11 + 0b11) for i = (0 - 15)
                                // This allows using a single for loop instead of a nested sequence.
            #period;
            end                 // end of for loop
            
        // wait some time then stop the simulation
        # (period*5) $stop; 
        /* you may use also use $finish but it will exit the simulation */
        
    end // of initial block
endmodule
