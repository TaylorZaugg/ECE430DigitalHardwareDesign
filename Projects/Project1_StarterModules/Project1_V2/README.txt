Taylor Zaugg
Project 1
2025-10-12

Submission 2.

File Breakdown as follows:
	Code
		Sources
			alu.v
			ALU_Top.v
			comp_cell.v
			Freq_Div.v
			full_adder.v
			mux2bit.v
			mux8bit.v
			n_bit_adder.v
			n_bit_compare.v
			n_bit_inverter.v
			n_bit_reg.v
			n_bit_sub.v
			n_bit_twos_comp.v
			sw_edge_to_pulse.v
			
		Simulations
			tb_alu.v
			
		Constraints
			zybo_z7_master.xdc
			
	Images_Video
		n_bit_alu
			Case1_1111&1111_Compare.png
			fullwaveform.png
			GeneralCases_Waveform.png
			tlc_output.txt
			
		n_bit_compare
			EQ_case_Waveform.png
			fullwaveform.png
			GT_case_Waveform.png
			LT_case_Waveform.png
			
		n_bit_full_adder
			Case1_1100&0011.png
			Case2_1100&0101.png
			Case3_1111&1111.png
			FullSimulationWaveform_4bit.png
			
		n_bit_reg
			Case1_RstInitialTest.png
			Case2_DefaultRegisterLoad.png
			Case3_En0.png
			Case4_MidRunRst.png
			Fullwaveform.png
			
		n_bit_subtractor
			Case1_Pos6Neg4.png
			Case2_Pos7Neg14.png
			Case3_Pos9Neg9.png
			fullwaveform.png
			
		n_bit_twos_comp
			Case1_0001.png
			Case2_0110.png
			FullWaveform.png
			
		Schematic
			AnnotatedRTL_Schematic.png
		
		Utilization
			Utilization.png	
			UtilizationDevice_Full.png
			UtilizationDevice_ZoomedAnnotated.png
			
		Zaugg_Project1Video.mp4
	
	ALU_Top.bit
Unknowns:
For the bit shifting, not sure if it was supposed to wrap around. eg. 0001 shift right -> 1000
Currently it does not do this.

Issues Encountered:
Time management. Had some personal difficulties arrise last couple weeks, but there was still
enough time that I should have been able to get this done sooner. 

There are some hiccups at the end with connecting the top module to the constraints file. This was
fixed by creating a new project and copying over the source files. 

Debug issue 1:
Had large issue here where I set the wrong output value for the alu module and missed using it twice in the regR
Took a while to figure this out.

	wire [BITWIDTH:0] regR_out;
		
		n_bit_reg #(.WIDTH(BITWIDTH+1)) regR(
						.clk    (clk_25khz),
						.n_rst  (~pb[0]),
						.en     (pb3_en),
						.inp    (***regR_out***),
						.out    (***regR_out***)
		);
		
	alu #(.WIDTH(BITWIDTH)) alu1 (
				//inputs
				.A          (regA_out),         //Input A,                                      regA_out
				.B          (regB_out),         //Input B,                                      regB_out
				.FS         (sw[2:0]),          //Function select,                              sw[2:0] input
				.RS         (sw[3]),            //Rotate select for register shift direction    sw[3]
				
				//outputs
				.R          (***regR_out***),         //Main output register                          regR_out
				.carry_sgn  (alu1_carry)          // Sign or Carry bit none
	);
	
Addiitonal Notes:
I utilized chatgpt for debugging the issues I encountered and for proper syntax
assistance. Heavy utilized for creating the sw_edge_to_pulse module and ALU top simulation module.

