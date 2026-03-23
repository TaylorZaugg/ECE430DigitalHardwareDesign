//////////////////////////////////////////////////////////////////////////////////
// Module Name: PolyMult
//
// Description: 
//  A non-ROM based module that performs polynomial multiplication in GF(2^4) for mini-AES
//  Uses a FSM with registers to store the two input numbers and the multiplication output.  
//
//  Simplified algorithm based on finding the greateset common divisor (GCD) for polynomials
//  using the Extended Euclidean algorithm.
//
//  Operation:
//
//  1. Initialize three registers:
//   a. A Multiplier register (MPR-R) of 8 bits to store the value of hte multiplier
//   b. A Multiplicand Register (MCD-R) of 4 bits to store the value of hte multiplicand
//   c. A result register (Rslt) of 8 bits and initialize it to 0x00
//
//  2. If the multipland is greater than 0
//   a. If the LSB of hte MCD-R is 1 -> Set (Rslt) = (Rslt) XOR (MPR-R)
//   b. Shift the MPR-R left by 1
//   c. If the 5th bit of hte MPR-R register is set -> Set (MPR-R) = (MPR-R) XOR (0x03)
//   d. Shift the MCD-R right by 1 bit
//
//  3. Go to step 2 and repeat until the MCD-R is 0.
//
//  4. When the MCD-R is 0, your output = (Rslt) AND (0x0F)
//
// Interface:
//   Inputs:
//     clk              : system clock
//     reset            : active-low reset
//     load             : flag to load multiplier, multiplicand, and then start
//     multiplier       : 4-bit multiplier
//     multiplicand     : 4-bit multiplicand
//   Outputs:
//     product[3:0]     : nibble of accumulated result
//     done             : high when multiplication completes
//////////////////////////////////////////////////////////////////////////////////

module PolyMult(
    // inputs
    input wire clk,
    input wire reset,   //ctive low reset

    // Required for loading values present on multplier and multiplicand ports into hte appropriate register
    input wire load,           

    input wire [3:0] multiplier,
    input wire [3:0] multiplicand,

    //output signal containing final value
    output reg [3:0] product,

    // Done signal
    output reg done
);
    // States
    localparam IDLE = 2'b00,
               MULTIPLY = 2'b01,
               DONE = 2'b10;

    localparam MODULUS = 8'h03;

    // State registers
    reg [1:0] current_state, next_state;

    // Registers for multiplier, multiplicand, and result
    reg [7:0] MPR_R;
    reg [3:0] MCD_R;
    reg [7:0] Rslt;

    // Registers for holding next calculation values
    reg [7:0] mpr_next;
    reg [7:0] mpr_shift;
    reg [3:0] mcd_next;
    reg [7:0] rslt_next;

    // FSM state register update on clock edge or reset
    always @(posedge clk or negedge reset) begin
        if (!reset)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    // FSM state transisions
    always @(*) begin
        // Default assignments
        next_state = current_state;
        done = 1'b0;

        case (current_state)
            IDLE: begin             //Idle state waiting for load signal
                if (load) begin
                    next_state = MULTIPLY;
                end
                else
                    next_state = IDLE;
            end

            MULTIPLY: begin         //Perform multiplication steps with shifts and xors
                if (mcd_next == 4'b0000) begin  //When multiplicand reaches 0, go to DONE state
                    next_state = DONE;
                end
                else 
                    next_state = MULTIPLY;
            end

            DONE: begin             //Multiplication done, assert done signal
                done = 1'b1;
                next_state = IDLE;
            end

            default: next_state = IDLE;
        endcase
    end

    // Next value computation for multiplier, multiplicand, and result during MULTIPLY
    always @(*) begin
        // defaults hold state
        mcd_next  = MCD_R;
        rslt_next = Rslt;
        mpr_next  = MPR_R;
        mpr_shift = MPR_R;

        if (current_state == MULTIPLY) begin        
            // Accumulate partial product and shift multiplicand
            if (MCD_R[0]) begin
                rslt_next = Rslt ^ MPR_R;
            end else begin
                rslt_next = Rslt;
            end
            mcd_next  = {1'b0, MCD_R[3:1]};

            // Shift multiplier left and reduce by modulus on carry
            mpr_shift = {MPR_R[6:0], 1'b0};
            if (mpr_shift[4]) begin
                mpr_shift = mpr_shift ^ MODULUS;
            end
            mpr_next = mpr_shift;
        end
    end

    // FSM output logic and operations
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            MPR_R <= 8'b0;
            MCD_R <= 4'b0; 
            Rslt <= 8'b0;
            product <= 4'b0;

        end else begin
            case (current_state)
                IDLE: begin
                    if (load) begin
                        MPR_R <= {4'b0, multiplier}; // Load multiplier into MPR-R
                        MCD_R <= multiplicand;       // Load multiplicand into MCD-R
                        Rslt <= 8'b0;                // Clear result register
                    end
                end

                MULTIPLY: begin
                    Rslt <= rslt_next;              // Update result register
                    MPR_R <= mpr_next;              // Update multiplier register
                    MCD_R <= mcd_next;              // Update multiplicand register  

                    // Update product when multiplicand is zero
                    if (mcd_next == 4'b0000) begin
                        product <= rslt_next[3:0];
                    end
                end

                DONE: begin
                    product <= Rslt[3:0]; // Lower 4 bits of Rslt as the product
                end
            endcase
        end 
    end 

endmodule
