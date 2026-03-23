`timescale 1ns/10ps

/* Testbench for the c module that runs through all 16 4 bit inputs
** 
*/ 

module tb_c_rom;

    reg  [3:0] tb_ADDR;
    wire [3:0] tb_DATA;

    parameter period = 20;

    // Instantiate DUT
    c_rom uut (
        .ADDR(tb_ADDR),
        .DATA(tb_DATA)
    );

    // Stimulus
    integer i;
    initial begin
        for (i = 0; i < 16; i = i + 1) begin    //iterate through all input combinations
            tb_ADDR = i[3:0];   
            #period;                            // wait
        end
        $stop;
    end

endmodule
