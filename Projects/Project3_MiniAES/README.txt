Taylor Zaugg
Mini-AES project
12-13-2025

File Structure:
	NibbleSub
		NibbleSub.v
		NibbleSub_tb.v
	
	shiftRow
		shiftRow.v
		shiftRow_tb.v
	
	PolyMult
		PolyMult.v
		PolyMult_tb.v
		Docs
			AnnotatedTests_PolyMult.png
			PolyMult_FSM_BubbleDiagram.png
	
	MixCol
		MixCol.v
		MixCol_tb.v
	
	K-Exp
		K-Exp.v
		K-Exp_tb.v
		K-Exp_FSM_BubbleDiagram.png
	
	AES_Cntr
		AES_Cntr.v
		AES_Cntr_tb.v
		Docs
			AES_Cntr_Test2_WaveformAnnotated.png
			AES_Cntr_12round_WaveformAnnotated.png
			AES_Cntr_FSM_BubbleDiagram.png
	
	AES_Min_top
		AES_Min_top.v
		AES_Min_top_tb.v
	
	AES_Min_top_utilization_synth.rpt
	ZauggTaylor_mini-aes_DemoVideo.mp4
	README.txt (this file)

Development Notes, testbench info, and FSM discussion:

Utilization Summary:
	Full AES_Min_top utilization can be found in project documents.
	
	There are no latches in the design, outside of the 7. Primatives -> Flop & Latch's which don't 
	seem to count as a pure latch.

	1. Slice Logic
	--------------
	+-------------------------+------+-------+------------+-----------+-------+
	|        Site Type        | Used | Fixed | Prohibited | Available | Util% |
	+-------------------------+------+-------+------------+-----------+-------+
	| Slice LUTs*             |  184 |     0 |          0 |     17600 |  1.05 |
	|   LUT as Logic          |  184 |     0 |          0 |     17600 |  1.05 |
	|   LUT as Memory         |    0 |     0 |          0 |      6000 |  0.00 |
	| Slice Registers         |  185 |     0 |          0 |     35200 |  0.53 |
	|   Register as Flip Flop |  185 |     0 |          0 |     35200 |  0.53 |
	|   Register as Latch     |    0 |     0 |          0 |     35200 |  0.00 | <- None
	| F7 Muxes                |    0 |     0 |          0 |      8800 |  0.00 |
	| F8 Muxes                |    0 |     0 |          0 |      4400 |  0.00 |
	+-------------------------+------+-------+------------+-----------+-------+

	Below is mildly interesting due to the % of the IO that this uses. 
	It uses 71/100 of the bonded IOB's, but this makes sense after breaking down the the top module 
	signals that are used. 
	Inputs: clk, reset_n, start => 3. [15:0]iv_in, data_in, keyin => 16x3 = 48. num_rounds => 4. 
	data_out => 16. 3+48+4+16 = 71 IOBs. 

	I had been worried at first about hte large % utilized, but for the setup of the top module it 
	actually makes sense.

	4. IO and GT Specific
	---------------------
	+-----------------------------+------+-------+------------+-----------+-------+
	|          Site Type          | Used | Fixed | Prohibited | Available | Util% |
	+-----------------------------+------+-------+------------+-----------+-------+
	| Bonded IOB                  |   71 |     0 |          0 |       100 | 71.00 | <- 71/100
	| Bonded IPADs                |    0 |     0 |          0 |         2 |  0.00 |
	| Bonded IOPADs               |    0 |     0 |          0 |       130 |  0.00 |
	| PHY_CONTROL                 |    0 |     0 |          0 |         2 |  0.00 |
	| PHASER_REF                  |    0 |     0 |          0 |         2 |  0.00 |
	| OUT_FIFO                    |    0 |     0 |          0 |         8 |  0.00 |
	| IN_FIFO                     |    0 |     0 |          0 |         8 |  0.00 |
	| IDELAYCTRL                  |    0 |     0 |          0 |         2 |  0.00 |
	| IBUFDS                      |    0 |     0 |          0 |        96 |  0.00 |
	| PHASER_OUT/PHASER_OUT_PHY   |    0 |     0 |          0 |         8 |  0.00 |
	| PHASER_IN/PHASER_IN_PHY     |    0 |     0 |          0 |         8 |  0.00 |
	| IDELAYE2/IDELAYE2_FINEDELAY |    0 |     0 |          0 |       100 |  0.00 |
	| ILOGIC                      |    0 |     0 |          0 |       100 |  0.00 |
	| OLOGIC                      |    0 |     0 |          0 |       100 |  0.00 |
	+-----------------------------+------+-------+------------+-----------+-------+

	7. Primitives
	-------------
	+----------+------+---------------------+
	| Ref Name | Used | Functional Category |
	+----------+------+---------------------+
	| FDCE     |  184 |        Flop & Latch |
	| LUT5     |   73 |                 LUT |
	| IBUF     |   55 |                  IO |
	| LUT3     |   52 |                 LUT |
	| LUT6     |   47 |                 LUT |
	| LUT4     |   38 |                 LUT |
	| LUT2     |   32 |                 LUT |
	| OBUF     |   16 |                  IO |
	| LUT1     |    5 |                 LUT |
	| FDPE     |    1 |        Flop & Latch | 
	| BUFG     |    1 |               Clock |
	+----------+------+---------------------+


MODULES:
----NibbleSub Module:
		Testbench output:
			NibbleSub tests
			in=0 -> out=e (in[3:0]=0000 -> out[3:0]=1110)
			in=1 -> out=4 (in[3:0]=0001 -> out[3:0]=0100)
			in=a -> out=6 (in[3:0]=1010 -> out[3:0]=0110)
			in=f -> out=7 (in[3:0]=1111 -> out[3:0]=0111)
	
----shiftRow Module:
	This module was fairly simple, you have a matrix [A, B]
													 [C, D]
													 
	and after shiftRow it should be 				 [A, B]
													 [D, C]
		Testbench output:
			shiftRow tests
			Input state:
			  [ 0  2 ]
			  [ 1  3 ]
			Output state:
			  [ 0  2 ]
			  [ 3  1 ]
			  
			Input state:
			  [ a  c ]
			  [ b  d ]
			Output state:
			  [ a  c ]
			  [ d  b ]
			  
			Input state:
			  [ f  f ]
			  [ 0  0 ]
			Output state:
			  [ f  f ]
			  [ 0  0 ]

----PolyMult Module:
		FSM States:
			IDLE
				Waits for load flag. On flag assertion loads signal inputs.
				
				If load flag == 0 stay in IDLE. 
				When load asserted, next state is MULTIPLY
				
			MULTIPLY
				Iterative GF(2^4) multiplication. If multiplicand LSB is 1, XOR current multiplier 
				into result. Then shifts multiplicand right to process next bit. Shift multiplier 
				left and reduce by the modulus as needed. 
				
				While multiplicand is > 0, remain in MULTIPLY state.
				When the multiplicand is 0, move to the DONE state.
				
			DONE
				Indicates multipliation is complete by asserting the output done signal. 
				
				Transitions to IDLE state.

		Testbench:
		10 tests were performed and a screenshot taken of the waveform that has been annotated and
		added to the project documents. 
		There is also a log output:
			[PASS]: 0 * 0 = 0
			[PASS]: 1 * f = f
			[PASS]: 2 * 8 = 3
			[PASS]: 2 * f = d
			[PASS]: 3 * f = 2
			[PASS]: 5 * 7 = 8
			[PASS]: 9 * 7 = a
			[PASS]: 7 * a = 3
			[PASS]: f * f = a
			[PASS]: c * c = f
			All tests finished
			
		Test outputs were validated with the lookup table in the appendix of the article provided.
		
----MixCol Module:
	Most complicated part of this was the submodule, the PolyMult. In here it jsut links 4 of them 
	together so it can operate on 16 bit inputs.
	Testbench:
		Starting MixCol tests:
		in=0000 out=0000
		in=1001 out=3223
		in=9a5c out=fc4d
		in=abcd out=89ef
		in=ffff out=ffff
		in=1f1f out=e0e0
		All tests completed
	The the MixCol tests were validated with the S-AES Module Verification Utility
		
----K-Exp Module:
		This was initially designed based on the provided article which suggested it was only going
		to need a max of 2 key rounds. So, the first version used a mux to select between the three 
		keys. After reviewing the demonstraion guidelines having number of rounds up to 12, I had to
		make a new version that was more flexible. It now uses a FSM to generate to higher round key
		values.
		
		FSM States:
			IDLE
				Waits for start signal flag. When start is asserted transisions to the START state
				and saves input configurations.
				
			START
				Initial key expansion is loaded, k0. The incoming 16-bit key is copied into cur_key
				and round_key. Round counter is set to 0 and rcon is initialized to 1. 
				
				If round_sel from the input signals is 0, then the next state will be set to DONE.
				Else, the next state will be set to COMPUTE
				
			COMPUTE
				The rightmost nibble of the current key is put into nibblesub and combined with cur0
				and rcon to form the new first nibble of the next round. The remaining nibbles of 
				the key are XOR-chained until end of the rounds key. 
				
				Remains in COMPUTE state until round counter reaches one less than the round index.
				
				Then, the next state is set to DONE
				
			DONE
				Asserts the done flag to indicate completion of the round key for the selected 
				number of rounds. It holds all value for one state and sets the next state as IDLE.
				
		Testbench:
			There are annotated waveforms of test 2 and test 6. Test 2 with only 2 rounds I
			looked a little more carefully at the closer steps and waveforms. With test 6 it had 12
			rounds so I mostly checked and verified the number of times that K-Exp was called for 
			the round key. As well as checked how many times MixCol was called.
			Output:
				Starting K-Exp FSM tests
				key=3a94 round_sel=0 -> round_key=3a94
				key=3a94 round_sel=1 -> round_key=0a37		<- test 2
				key=3a94 round_sel=2 -> round_key=a034
				key=3a94 round_sel=3 -> round_key=bb8c
				key=3a94 round_sel=4 -> round_key=a195
				key=3a94 round_sel=5 -> round_key=018d		<- test 6
				K-Exp FSM tests completed
		
			The the K-Exp tests were validated with hte S-AES Module Verification Utility
		
----AES_Cntr:
	This module actually took quite a while longer to setup than was initially expected. Mostly due
	to getting the FSM setup in a way that actually worked and didn't lock itself in one of the 
	states. Worst part, was the way I initially had the testbench was itself causing the FSM to be 
	locked up as the waveform tried to assert done and start at the same time. Between the early FSM
	and the testbench error it took a while to figure out the hang ups. 
	
		FSM States:
			IDLE
				Controller waits for start signal. All internal registers are cleared.
				
				While start is not asserted next state stays IDLE
				When start is assert next state is KEY_REQ
			
			KEY_REQ
				Controller asks for a round key by asserting kexp_start while also loading 
				kexp_round_sel with current round index.
				
				Next state is KEY_WAIT
			
			KEY_WAIT
				Controller waits for the Key-Exp module to assert round_key_valid. Then it captures 
				and saves the round key calculated. 
				
				From here the round index controls the next state.
				
				If the round is zero then the next state is INIT_ADD.
				
				If the round index is the same as the total number of rounds then the next state is
				FINAL_Add.
				
				If the round index is neither the beginning nor the end it moves to the ROUND_PRE 
				state.
			
			INIT_ADD
				Computes initial KeyAddition by XORing the plaintext input with the round key.
				
				Increments the round index. 
				
				State transitions to MIX_WAIT
			
			ROUND_PRE
				Controller prepares input for a MixColumns module by performing nibblesub and then 
				shiftrow. It loads this value in a register to be used in MixColum.
				
				It asserts the MixColumn module to start and sets the net state to MIX_WAIT
			
			MIX_WAIT
				Controller waits for MixColumns to complete by checking the mix_done flag.
				When mix_done is asserted by MixColumns the result is XORed with the current round
				key and increments the round index. 
				
				Next state is set as KEY_REQ.
			
			FINAL_ADD
				The controller applies the final key XOR to the nibblesub and shiftRow output. 
				This value is saved in a register for future output.
			
			DONE
				The controller asserts done indicating that the output is valid to sample.
				
				Next state returns to IDLE.
				
				
		Testbench:
		
			Starting AES_Cntr integration tests
			iv=0000 pt=0000 key=0000 rounds=2 -> ct=e1e1
			iv=0000 pt=3a94 key=3a94 rounds=2 -> ct=aaa6
			iv=0000 pt=ffff key=ffff rounds=2 -> ct=857a
			iv=0000 pt=1234 key=5678 rounds=2 -> ct=910a
			iv=0000 pt=e429 key=beef rounds=12 -> ct=6ff7
			iv=0000 pt=1234 key=5678 rounds=12 -> ct=7d05
			iv=0000 pt=e429 key=eaff rounds=12 -> ct=2900
			AES_Cntr tests completed
		
---- AES_min_top:
		The testbench simulates the cases for the demonstration video where the plaintext input is
		the first four letters of my name, TAYL. It also uses the key 0xFACE for each test.
		The IV changes in each test with test 1: 0xBEEF, test 2: 0xBEAD, test 3: 0xCAFE
		
		TAYL converted to hex ascii is "TA" = 0x5441, and "LY" = 0x594C. 
		
		Testbench output:
			Starting AES_Min_top tests
			TA
			INIT_ADD  round=0 state=0000 rk=face
			ROUND_PRE round=1 subshift=0000 rk=e486
			ROUND_PRE round=2 subshift=3914 rk=73bd
			ROUND_PRE round=3 subshift=15cf rk=de58
			FINAL_ADD round=4 state=afb5 rk=a419
			DONE      round=4 ct=cbde
			pt=5441 key=face iv=beef rounds=4 -> ct=cbde
			YL
			INIT_ADD  round=0 state=0000 rk=face
			ROUND_PRE round=1 subshift=0000 rk=e486
			ROUND_PRE round=2 subshift=d0fd rk=73bd
			ROUND_PRE round=3 subshift=85f5 rk=de58
			FINAL_ADD round=4 state=2562 rk=a419
			DONE      round=4 ct=79a6
			pt=594c key=face iv=beef rounds=4 -> ct=79a6

			TA
			INIT_ADD  round=0 state=0000 rk=face
			ROUND_PRE round=1 subshift=0000 rk=e486
			ROUND_PRE round=2 subshift=5cb8 rk=73bd
			ROUND_PRE round=3 subshift=7b57 rk=de58
			ROUND_PRE round=4 subshift=d565 rk=a419
			ROUND_PRE round=5 subshift=0785 rk=5109
			ROUND_PRE round=6 subshift=03f4 rk=9881
			ROUND_PRE round=7 subshift=350a rk=a2ab
			ROUND_PRE round=8 subshift=1b4e rk=ec6d
			FINAL_ADD round=9 state=4510 rk=e249
			DONE      round=9 ct=cc06
			pt=5441 key=face iv=bead rounds=9 -> ct=cc06
			YL
			INIT_ADD  round=0 state=0000 rk=face
			ROUND_PRE round=1 subshift=0000 rk=e486
			ROUND_PRE round=2 subshift=2151 rk=73bd
			ROUND_PRE round=3 subshift=c153 rk=de58
			ROUND_PRE round=4 subshift=7b94 rk=a419
			ROUND_PRE round=5 subshift=0328 rk=5109
			ROUND_PRE round=6 subshift=2009 rk=9881
			ROUND_PRE round=7 subshift=4293 rk=a2ab
			ROUND_PRE round=8 subshift=1502 rk=ec6d
			FINAL_ADD round=9 state=eafa rk=e249
			DONE      round=9 ct=e43f
			pt=594c key=face iv=bead rounds=9 -> ct=e43f

			TA
			INIT_ADD  round=0 state=0000 rk=face
			ROUND_PRE round=1 subshift=0000 rk=e486
			ROUND_PRE round=2 subshift=69f5 rk=73bd
			ROUND_PRE round=3 subshift=75ab rk=de58
			ROUND_PRE round=4 subshift=4196 rk=a419
			ROUND_PRE round=5 subshift=d713 rk=5109
			ROUND_PRE round=6 subshift=793c rk=9881
			ROUND_PRE round=7 subshift=9b57 rk=a2ab
			ROUND_PRE round=8 subshift=41a2 rk=ec6d
			ROUND_PRE round=9 subshift=7d3c rk=e249
			ROUND_PRE round=10 subshift=5ba1 rk=ec81
			ROUND_PRE round=11 subshift=1e7d rk=1d54
			FINAL_ADD round=12 state=2c5e rk=f273
			DONE      round=12 ct=2286
			pt=5441 key=face iv=cafe rounds=12 -> ct=2286
			YL
			INIT_ADD  round=0 state=0000 rk=face
			ROUND_PRE round=1 subshift=0000 rk=e486
			ROUND_PRE round=2 subshift=4ace rk=73bd
			ROUND_PRE round=3 subshift=c964 rk=de58
			ROUND_PRE round=4 subshift=064b rk=a419
			ROUND_PRE round=5 subshift=a2ad rk=5109
			ROUND_PRE round=6 subshift=5925 rk=9881
			ROUND_PRE round=7 subshift=b02c rk=a2ab
			ROUND_PRE round=8 subshift=51c9 rk=ec6d
			ROUND_PRE round=9 subshift=0ac6 rk=e249
			ROUND_PRE round=10 subshift=b7f2 rk=ec81
			ROUND_PRE round=11 subshift=9aa9 rk=1d54
			FINAL_ADD round=12 state=cb43 rk=f273
			DONE      round=12 ct=a35f
			pt=594c key=face iv=cafe rounds=12 -> ct=a35f
			AES_Min_top tests completed
			
Additional Comments:
	This course has been a particular challenge for me but I have enjoyed the struggles of trying to
	program and optimise things for a hardware limited board. After my portable and embedded 
	computing systems course I was doubtful if I would get to have another hands on course that 
	programs directly on smaller systems before I finished my degree, I'm glad I that was not the 
	case. This has been a rewarding experience despite the struggles I have had along the way. 
	Thank you.
	
Resources Used:
	I utilized chatgpt for assitance debugging some of the issues I encountered. I used VSCode for 
	most of this project. The autosuggestion feature has a tendeny to suggest poor comments in the
	testbench files. For example, when commenting the expected value of a test it'll suggest 
	something way wrong. It was mildly entertaining to see, but for basic comments it remained 
	helpful in keeping organized.