`timescale 1ns / 1ps

/* Top wrapper module that connects alu.v to hardware
** 
** Hardware Inputs:
** clk              - sysclk? What default speed?
** sw[3:0]          - Switches on board
** 
** NOTE: for pushbuttons, need sw#_dge_to_pulse for detect pos edge of buttons
**          also, make sure this works on the negative edge of the clock
** pb[3:0]          - pushbuttons on board
**      pb[0]   -   Asyncronous reset, connected clkdivider and all registers
**      pb[1]   -   Register A Enable
**      pb[2]   -   Register B Enable
**      pb[3]   -   Output register and led mux Enable
**
** Hardware Outputs:
** led[3:0]         - Show ouput of results or sign
**
** Components Needed:
** [+] ALU
** [+] Register         - Hold Input A from sw[3:0] when pb1 pressed
** [+] Register         - Hold Input B from sw[3:0] when pb2 pressed
** [+] Clock divider    - Slow system clock to 25Khz, use output as main sysclk
** [+] Register         - LED output
** [+] mux2bit          - Choose between Output R, or Output Carry/Borrow/Sign value
** [ ] sw_edge_to_pulse - Handle button asyncronous input to a usable and stable signal
*/



module ALU_Top(
                input   sysclk,
                input   [3:0] pb,
                input   [3:0] sw,
                output  [3:0] led
    );
    
    parameter BITWIDTH = 4;
        // Button edge detection cleanup
    
    wire pb0_en, pb1_en, pb2_en, pb3_en;
    // Slow 125 MHz clock to 25 kHz pulse
    wire clk_25khz;
    
    //register wires
    wire [BITWIDTH-1:0] regA_out;
    wire [BITWIDTH-1:0] regB_out;
    wire [BITWIDTH:0] regR_out;
    
    //ALU wires
    wire alu1_carry;
    wire [BITWIDTH-1:0] alu1_out;
   
    sw_edge_to_pulse pb1_pulse (
            .clk        (clk_25khz), 
            .nrst       (~pb[0]), 
            .sw_in      (pb[1]), 
            .pulse_out  (pb1_en)
            );
            
    sw_edge_to_pulse pb2_pulse (
            .clk        (clk_25khz), 
            .nrst       (~pb[0]), 
            .sw_in      (pb[2]), 
            .pulse_out  (pb2_en)
            );
    
        sw_edge_to_pulse pb3_pulse (
            .clk        (clk_25khz), 
            .nrst       (~pb[0]), 
            .sw_in      (pb[3]), 
            .pulse_out  (pb3_en)
            );
    
   // Clock divider

    
    freq_divider_one_pulse #(.DIV_FACTOR(5000)) clkdiv_inst (
        .sys_clk    (sysclk),
        .nrst       (~pb[0]),       // active-low reset
        .pulse_out  (clk_25khz)
    );
   

   // ALU
   alu #(.WIDTH(BITWIDTH)) alu1 (
                    //inputs
                    .A          (regA_out),         //Input A,                                      regA_out
                    .B          (regB_out),         //Input B,                                      regB_out
                    .FS         (sw[2:0]),          //Function select,                              sw[2:0] input
                    .RS         (sw[3]),            //Rotate select for register shift direction    sw[3]
                    
                    //outputs
                    .R          (alu1_out),         //Main output register                          regR_out
                    .carry_sgn  (alu1_carry)          // Sign or Carry bit none
    );
   
   // Register A - input
   n_bit_reg #(.WIDTH(BITWIDTH)) regA(
                    .clk        (clk_25khz),         //TODO
                    .n_rst      (~pb[0]),         //TODO What is reset input??
                    .en         (pb1_en),
                    .inp        (sw[3:0]),
                    .out        (regA_out)
                        );
          
   // Register B - input
   n_bit_reg #(.WIDTH(BITWIDTH)) regB(
                    .clk        (clk_25khz),
                    .n_rst      (~pb[0]),
                    .en         (pb2_en),
                    .inp        (sw[3:0]),
                    .out        (regB_out)                        
                        );

    // Register R - output
    n_bit_reg #(.WIDTH(BITWIDTH+1)) regR(
                    .clk    (clk_25khz),
                    .n_rst  (~pb[0]),
                    .en     (pb3_en),
                    .inp    ({alu1_carry ,alu1_out}), //concatenate carry an alu1_out for 5 bit output (or sign)
                    .out    (regR_out)
    );
  
   // LED mux
    mux2bit #(.WIDTH(BITWIDTH)) ledmux(
                    .a      (regR_out[3:0]),              // input 0
                    .b      ({3'b000, regR_out[4]}),      // input 1 Concatenate to match WIDTH size
                    .sel    (sw[3]),                     // select signal
                    .y      (led[3:0])                    // output
    );

endmodule
