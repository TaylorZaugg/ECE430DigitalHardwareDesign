Taylor Zaugg
Assignment 3
2025-11-03

File Breakdown as Follows:

		code
			sim
				commands.txt
				my_functions_2.v
				tb_soda_machine.v
				tb_soda_machine_cmd.v
				tb_soda_machine_simple.v
			source
				comp_cell.v
				Freq_Div.v
				full_adder.v
				n_bit_adder.v
				n_bit_compare.v
				n_bit_reg.v
				soda_machine_datapath.v
				soda_machine_fsm.v
				soda_machine_top.v
		images
			Simulation_Testbench
				case1_3Nickel.png
				case1_4quarter.png
				case1_5dime.png
				case1_reset1.png
				Case2_annotated.png
				case2_reset.png
			Schematic.png
		commands.txt
		README.txt
		results.txt
		soda_machine_top_utilization_synth_Binary.rpt
		soda_machine_top_utilization_synth_Gray.rpt

Sythesis Analysis
FSM - 4 FFs
	1 for each state
Datapath - 8 FFs
	1 for each bit of the 8 bit tot register
	
	Total expected 	12
	Total used		12
	
No latches were needed for the design after some adjustments to initial version.
Under primitives there is some use of Flop & Latch which I am unsure if that counts.

Comparing Binary vs Gray encodings:
I ran sythesis for both binary (one hot encoding) and gray encoding.
I did this by manually changing from assigning states e.g. INIT = 4'b0001 to INIT = 2'b00. 
As well as updating the state registers to only need 2 bits.

There are a few small differences, but they would probably be more impactful on larger designs.
In using gray encoding, the LUT as logic dropped from 22 to 21. FFs remained the same.
Looking at the primatives shows a little more information. 
In going from Binary to Gray:
LUT6 decreased by 2
LUT4 decreased by 6
LUT5 increased by 2
LUT3 increased by 2
LUT2 increased by 2

7. Primitives (Binary)						7. Primitives (Gray)
-------------								-------------

+----------+------+---------------------+	+----------+------+---------------------+
| Ref Name | Used | Functional Category |	| Ref Name | Used | Functional Category |
+----------+------+---------------------+	+----------+------+---------------------+
| IBUF     |   19 |                  IO |	| IBUF     |   19 |                  IO |
| FDCE     |   11 |        Flop & Latch |	| FDCE     |   11 |        Flop & Latch |
| LUT6     |   10 |                 LUT |	| LUT6     |    8 |                 LUT |
| OBUF     |    9 |                  IO |	| OBUF     |    9 |                  IO |
| LUT4     |    9 |                 LUT |	| LUT4     |    3 |                 LUT |
| LUT5     |    5 |                 LUT |	| LUT5     |    7 |                 LUT |
| LUT3     |    1 |                 LUT |	| LUT3     |    3 |                 LUT |
| LUT2     |    1 |                 LUT |	| LUT2     |    3 |                 LUT |
| LUT1     |    1 |                 LUT |	| LUT1     |    1 |                 LUT |
| FDPE     |    1 |        Flop & Latch |	| FDPE     |    1 |        Flop & Latch |
| BUFG     |    1 |               Clock |	| BUFG     |    1 |               Clock |
+----------+------+---------------------+	+----------+------+---------------------+

Unknowns and Comments:
When running simulations I noticed particular behavior of the state machine that I was annoyed by.
Every flag action has at least a 1 clock cycle delay. This is fine in most instances. However, 
when the d flag for dispense is set this takes up about 3 cycles before returning to WAIT state.
During this time any coins added don't get added to current total coin value amounts. 
I looked into adding a second coin register for storing 'lost' coins so they could be added later.
The way I tried to implement this required additional inputs and registers in the datapath that 
didn't match the activity's expectations so I reverted it back.

With this, I have set for the dispense flag to take priority over additional coins. Since extra
coins are wasted anyway, it should probably dispense as soon as possible to help avoid lost coins.
Not sure if coins are expected to be checked first, but this made more sense to me.

Issues Encountered:
After first testing of the soda_machine_top module the sythesis analysis showed 2 latches being
used. From some reasearch and looking at my code it seemed to stem from the FSM logic. There were 
a few output states I didn't specify an output value. 
I also added an initial "next_state = state" assignment to the Next_State_Logic block as it seemed
next_state being 'uninitialized' might have contributed to weird latch additions. I made both 
changes at once, but it seems likely that updating "next_state" is unnecessary.

File operations in the testbench setup were tricky. I ran into a lot of issues with having the 
files in the correct directory and name convention so the simulation can 'point' at the right file. 



Tcl output of tb_soda_machine_cmd:
========== TESTBENCH START ==========
[INIT] Clock period set to 10 ns from file
[CLOCK] Starting with period=10 ns
cmd:                             ClkP
val:          10
cmd:                           nReset
val:           7
cmd:                             Cost
val:         150
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:          10
cmd:                             Dept
val:          10
cmd:                             Dept
val:          10
cmd:                             Dept
val:          10
cmd:                             Dept
val:          10
cmd:                             Dept
val:           5
cmd:                             Dept
val:           5
cmd:                             Dept
val:           5
cmd:                           nReset
val:           7
cmd:                             Cost
val:         200
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:          10
cmd:                             Dept
val:          10
cmd:                             Dept
val:           5
cmd:                             Dept
val:           5
cmd:                             Dept
val:           5
cmd:                             Dept
val:          25
cmd:                             Dept
val:          25
cmd:                             Dept
val:           5
========== TESTBENCH END ==========