/* Provided module D_ff from activity 2 notes
** Provides 2 versions, 1 default, 1 with an Enable (En) control signal
** 
*/ 

module D_ff(
            input Clk, Rst, D,
            output reg Q
            );
always@ (posedge Clk or negedge Rst)
    if (Rst == 0)
        Q <= 1'b0;
    else
        Q <= D;
endmodule


// Version 2, with Enable control (En) 
module D_ff(
            input Clk, Rst, En, D,
            output reg Q
            );
always@ (posedge Clk or negedge Rst)
    if (!Rst)
        Q<= 1'b0;
    else if (En)    //Enable control signal
        Q <= D;
        
endmodule