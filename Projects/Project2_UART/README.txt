Taylor Zaugg
Project 2 - README file
12-09-2025

File Structure:
	UART Baud Generator (Includes all other submodules used)
		code
			baud_gen.v
			freq_div_with_enable.v
			edge_detector.v
			sw_edge_to_pulse_2DFF.v
		sim
			baud_gen_tb_v2.v
		documents
			9.6kWaveform.png
			19.2kWaveform.png
			57.6kWaveform.png
			115.2kWaveform.png
	UART TX
		code
			uart_tx_v3.v
		sim
			uart_tx_v2_full_tb.v
		documents
			FullTestbenchWaveform_NoAnnotations_uart_tx_v2_full_tb.png
			test1_9.6k_8bit_1stop_0parity.png
			test2_19.2k_7bit_2stop_01parity(odd).png
			test3_57.6k_8bit_1stop_10parity(even).png
			test4_115.2k_8bit_2stop_00parity(none).png
			UART_Transmitter_FSM_BubbleDiagram.png
	UART RX
		code
			uart_rx.v
		sim
			uart_rx_tb.v
		documents
			test1_9.6k_8bit_1Stopbit_00parity(none).png
			test2_19.2k_8bit_1stop_10parity(even).pg
			test3_57.6k_8bit_2stop_01parity(odd).png
			test4_115.2k_8bit_2stop_00parity(none).png
			UART_RX_FSM_BubbleDiagram.png		
	UART Controller
		code
			uart_controller.v
		sim
			uart_controller_tb.v
		documents
			Test 1.png
			Test 2.png
			Tests3-5.png
			UART_Controller_FSM_BubbleDiagram.png
	Top Module
		code
			uart_top.v
		
Design Breakdown:
	Main Modules and submodules they require
	Also their related testbench(s):
	
		Baud Generator - baud_gen.v
			freq_div_with_enable.v
			edge_detector.v
			
			baud_gen_tb_v2.v
		
		UART TX - uart_tx_v3.v
			baud_gen.v
	
			uart_tx_v2_full_tb.v
		
		UART RX - uart_rx.v
			baud_gen.v
			edge_detector.v
			
			uart_rx_tb.v
			
		UART Controller - uart_controller.v
			uart_controller_tb.v
		
		UART Top Module - uart_top.v
			edge_detector.v
			uart_controller.v
			uart_tx.v
			uart_rx.v
			sw_edge_to_pulse_2DFF.v

Development Notes:

Baud Generator
	Initial creation of the baud generator seemed to go smoothly. However even though inital testing
	was good, some odd pulses and syncing issues were found with how it generated pulses when 
	creating the UART transmitter.
	
	Tests: 
	I only captured the waveforms for the first 4 tests as the waveform shows both 1x and 16x at the
	same time. The output log just organizes the information differently. The simulation calculates 
	the error percentage from the expected output to the captured output. There is a limitation with
	this relating to the simulation environment. When running a slower simulation clock the error 
	rates increase as the oversampling increase. So the simulation is set to run at 125MHz to match 
	the zybo clock. This makes reading the waveform images more difficult, but allows for greater 
	accuracy estimation of the calculated values.
	
	baud_gen_tb_v2 output log:
		BaudSel=0 (9600 baud) OS=1 | Expected=9600.00 Hz Measured=9600.00 Hz Error=0.000% Ticks=96
		BaudSel=1 (19200 baud) OS=1 | Expected=19200.00 Hz Measured=19200.00 Hz Error=0.000% Ticks=192
		BaudSel=2 (57600 baud) OS=1 | Expected=57600.00 Hz Measured=57600.00 Hz Error=0.000% Ticks=576
		BaudSel=3 (115200 baud) OS=1 | Expected=115200.00 Hz Measured=115100.00 Hz Error=-0.087% Ticks=1151
		BaudSel=0 (9600 baud) OS=16 | Expected=153600.00 Hz Measured=153500.00 Hz Error=-0.065% Ticks=1535
		BaudSel=1 (19200 baud) OS=16 | Expected=307200.00 Hz Measured=307900.00 Hz Error=0.228% Ticks=3079
		BaudSel=2 (57600 baud) OS=16 | Expected=921600.00 Hz Measured=919100.00 Hz Error=-0.271% Ticks=9191
		BaudSel=3 (115200 baud) OS=16 | Expected=1843200.00 Hz Measured=1838200.00 Hz Error=-0.271% Ticks=18382

		All tests complete

UART Transmitter
	The UART transmitter is where I had the most issues in developing a working system.
	Part of this was due to poor fsm design and mishandling of the baud generator outputs and other 
	parts of it were due to a poor simulation setup in the testbench I was using. The testbench 
	wasn't sampling at the halfway point of the pulses causing inconsistent readings.

	FSM
		States:
			IDLE	Ready state waiting for transmission request. System waits here between UART
					frames. Holds tx = 1 and tx_ready = 1 indicating this idle state to interface.
					On posedge clock when tx_valid and tx_ready it will capture all configuration
					data (baud rate, data bits, data, stop bits, parity mode) and calcuate the 
					parity bit. Sets next state to SYNC.
			
			SYNC	Waits for baud generator to align UART frame with baud cycles. tx is still held 
					at 1 waiting for sync before sending the start bit. On the next baud cycle it 
					sets next state to START.
					
			START	Transmit the start bit signaling beginning of the UART data frame. tx = 0 for 
					one baud. Sets next state to DATA
			
			DATA	Transmit 7 or 8 data bits LSB first. Output tx = shift_reg[bit_idx] starting at
					0 and going until either 6 or 7 depending on bit length config. Each bit takes
					one baud cycle and maintains next state as DATA until all bits are transmitted.
					When the bit counter completes the parity mode is checked. If parity is enabled
					the next state is set to PARITY. If parity is disabled the next state is STOP.
					
			PARITY	Tranmit calculated parity bit for error detection. Outputs tx = parity based on 
					config indicating if the parity is even or odd. On the next baud pulse it sets
					the next state to the STOP state.
					
			STOP	Transmit 1 or 2 stop bits marking end of the UART data frame. It asserts the tx
					output to 1 for either 1 or 2 baud pulses depending on the configuration. After 
					the stop bits are sent the next state return the FSM to IDLE.
					
	Testbench:
	
		I captured 4 waveforms from the testbench and annotated them. They show the start, data, parity
		and stop bits with different configurations as it goes from 9.6k baud up to 115.2k baud. Full 
		test log output is provided.
		
		uart_tx_v2_full_tb.v log output:
			PASS                8N1@9600 data=165 bits=10 rx=0000001101001010 exp=0000001101001010
			PASS                7O2@19200 data=85 bits=11 rx=0000011110101010 exp=0000011110101010
			PASS                8E1@57600 data=60 bits=11 rx=0000010001111000 exp=0000010001111000
			PASS              8N2@115200 data=255 bits=11 rx=0000011111111110 exp=0000011111111110
			PASS                7E1@9600 data=127 bits=10 rx=0000001111111110 exp=0000001111111110
			PASS                 8O2@19200 data=0 bits=12 rx=0000111000000000 exp=0000111000000000
			PASS                 8N1@57600 data=1 bits=10 rx=0000001000000010 exp=0000001000000010
			PASS               7E2@115200 data=64 bits=11 rx=0000011110000000 exp=0000011110000000
			PASS                8O1@9600 data=195 bits=11 rx=0000011110000110 exp=0000011110000110
			PASS               8E2@19200 data=153 bits=12 rx=0000110100110010 exp=0000110100110010
			PASS                7N1@57600 data=18 bits=9 rx=0000000100100100 exp=0000000100100100
			PASS               7O1@115200 data=42 bits=10 rx=0000001001010100 exp=0000001001010100
			PASS                  8E1@9600 data=0 bits=11 rx=0000010000000000 exp=0000010000000000
			PASS               8N2@19200 data=240 bits=11 rx=0000011111100000 exp=0000011111100000
			PASS                7E2@57600 data=85 bits=11 rx=0000011010101010 exp=0000011010101010
			PASS              8O2@115200 data=129 bits=12 rx=0000111100000010 exp=0000111100000010

			Simulation complete. Pass=16 Fail=0

UART Reciever 
	The UART reciever went somewhat smoother after the transmitter. There were relativly few errors
	comparitively as the baud generator issues were mostly figured out from the tx module and the
	testbench sampling behavior. There was a lot in this but having written down the FSM logic and 
	creating a proper action plan seemed to help. This was one section where I used a fair amount of
	help from AI tools to figure out where I ordered operations wrong and why I was sampling at 
	weird parts of the data frame.
	
	FSM
		States:
			IDLE	Ready state waiting for incoming UART data frame. Avaliable for configuraiton 
					changes. 
					Holds the config_ready = 1 as the indicator of idling. 
					Captures config information when config_valid is driven high. 
					This captures and stores the baud rate, data bits, parity mode, and stop bits. 
					On the falling edge of rx it receives a start pulse. This locks the 
					configuration and sets config_ready = 0.
					
					Sets the next state to START state.
			
			START	Confirms that rx is low indicating start bit. 
					If rx is high at this point (it should be checking about in the middle of the 
					baud cycle) it will reject the start sequence and set next state to IDLE. If the
					start bit was confirmed, then the next state is set to DATA.
					
			DATA	Capture 7 or 8 data bits over the same amount of baud cycles. After all data 
					bits are captured check if parity is enabled or not. If parity is enabled next 
					state is PARITY. Elsewise the next state is STOP state.
					
			PARITY	Validate the received parity bit and see if it matches calculated parity from 
					the data. If parity doesn't match it will flag a parity error. After the parity 
					bit is sampled it sets the next state to STOP.
			
			STOP	Validates the stop bit(s) are set to high. Sends framing errors if they are low.
					After validating 1 or 2 stop bits the next state is set to COMPELTE.
			
			COMPLETE
					Format the final data output and signal that the data is ready for the 
					controller. Returns to IDLE state.

	Testbench:
		I annotated screenshots from the first 4 tests similar to the tx module.
		Further test results from log output shown below.
		
	uart_rx_tb.v log output:
		==== uart_rx_tb: starting comprehensive tests ====
		[132000] CONFIG  baud_sel=00 (8 bits, 1 stop, parity=00)
		[1248900000] RX     data=0xa5 err=00
		TEST1 PASS
		[1248924000] CONFIG  baud_sel=01 (7 bits, 1 stop, parity=10)
		[1872540000] RX     data=0x55 err=00
		TEST2 PASS
		[1872564000] CONFIG  baud_sel=10 (8 bits, 2 stop, parity=01)
		[2114484000] RX     data=0x3c err=00
		TEST3 PASS
		[2114508000] CONFIG  baud_sel=11 (8 bits, 2 stop, parity=00)
		[2225996000] RX     data=0xff err=00
		TEST4 PASS
		[2226020000] CONFIG  baud_sel=11 (8 bits, 1 stop, parity=10)
		[2337508000] RX     data=0x0f err=01
		TEST5 PASS
		[2337532000] CONFIG  baud_sel=01 (8 bits, 1 stop, parity=00)
		[2961148000] RX     data=0xf0 err=10
		TEST6 PASS
		[2961172000] CONFIG  baud_sel=01 (7 bits, 1 stop, parity=01)
		[3584788000] RX     data=0x2a err=00
		TEST7 PASS
		[3584812000] CONFIG  baud_sel=11 (8 bits, 2 stop, parity=00)
		[3696300000] RX     data=0xc3 err=00
		TEST8 PASS
		[3696324000] CONFIG  baud_sel=11 (8 bits, 1 stop, parity=00)
		[3799236000] RX     data=0x12 err=00
		[3902156000] RX     data=0x34 err=00
		TEST8 PASS
		==== uart_rx_tb: completed ====
		
UART Controller

	FSM
		States:
			IDLE
				Ready state waiting for system requests. Asserts system_ready. Accept reads/writes.
				Decode address and capture data. 
				On system_valid looks at system_write signal to determine read or write. 
				Then looks at the system_address to see what register is being accessed.
				
				Idle has many tranission paths since it needs to always be ready to quickly capture
				incoming data from the rx module. As such there are 8 total transition paths 
				(including the paths back to IDLE)
				
				1. system_valid & system_write & system_address == config register Go to WRITE_CONFIG
				2. system_valid & system_write & system_address == TX data register Go to WRITE_TX
				3. system_valid & !system_write & system_address == status register Go to READ_RESP
				4. system_valid & !system_write & system_address == config register Go to READ_RESP
				5. system_valid & !system_write & system_address == TX data register Go to READ_RESP
				6. system_valid & !system_write & system_address == RX data register Go to READ_RX_WAIT
				7. system_valid & system_write & system_address != 01 or 10. Go to IDLE
				8. !system_valid Go to IDLE
				
				Using AI I was able to create a more readable table to show the various inputs and state 
				parameters within a text document. It makes following the input value effects on IDLE a bit 
				more legible.
				================================================================================
				TRANSITION TABLE (Organized and structured with AI)
				================================================================================
				system_ | system_ | system_address | Next  | system_ | config_ | tx_    | rx_
				valid   | write   |                | State | ready   | valid   | valid  | ready
				--------|---------|----------------|-------|---------|---------|--------|--------
				0       |   X     |       X        | IDLE  |    1    |    0    |   0    |   0
				--------|---------|----------------|-------|---------|---------|--------|--------
				1       |   1     |      0x01      |WRITE_ |    1    |    1    |   0    |   0
						|         |  (Config)      |CONFIG |         |         |        |
				--------|---------|----------------|-------|---------|---------|--------|--------
				1       |   1     |      0x10      |WRITE_ |    1    |    0    |   1    |   0
						|         |   (TX Data)    |  TX   |         |         |        |
				--------|---------|----------------|-------|---------|---------|--------|--------
				1       |   1     |   0x00, 0x11   | IDLE  |    1    |    0    |   0    |   0
						|         | or undefined   |       |         |         |        |
						|         |  (Invalid Wr)  |       |         |         |        |
				--------|---------|----------------|-------|---------|---------|--------|--------
				1       |   0     |      0x00      |READ_  |    1    |    0    |   0    |   0
						|         |   (Status)     | RESP  |         |         |        |
				--------|---------|----------------|-------|---------|---------|--------|--------
				1       |   0     |      0x01      |READ_  |    1    |    0    |   0    |   0
						|         |   (Config)     | RESP  |         |         |        |
				--------|---------|----------------|-------|---------|---------|--------|--------
				1       |   0     |      0x10      |READ_  |    1    |    0    |   0    |   0
						|         |   (TX Data)    | RESP  |         |         |        |
				--------|---------|----------------|-------|---------|---------|--------|--------
				1       |   0     |      0x11      |READ_  |    1    |    0    |   0    |   1
						|         |   (RX Data)    |RX_WAIT|         |         |        |
				--------|---------|----------------|-------|---------|---------|--------|--------
				Legend:
				  system_valid     = Input signal requesting transaction
				  system_write     = Input signal: 1=write, 0=read
				  system_address   = Input signal selecting register (0x00-0x11)
				  Next State       = Resulting FSM state
				  system_ready     = Output: ready for next request
				  config_valid     = Output: config available for receiver
				  tx_valid         = Output: TX data available for transmitter
				  rx_ready         = Output: ready to receive from receiver
				  X                = Don't care (any value)


			READ_RESP
				Provide read response with captured data. 
				
				Asserts system_ready_valid. 
				Outputs system_read_data from register address. 
				
				On system_read_ready go to IDLE.
			
			READ_RX_WAIT
				Wait for receiver to provide data. 
				
				Assert rx_ready to enable receiver.
				
				On rx_valid go to READ_RESP 
				
			WRITE_CONFIG
				Configure receiver with UART parameters. 
				Assert config_valid. 
				Output config fields of baud rate, data bits, stop bits, and parity. 
				
				On config_ready go to IDLE
				
			WRITE_TX
				Send data to transmitter
				
				Assert tx_valid
				Output tx_data and configuration to transmitter
				
				On tx_ready go to IDLE
			
	Testbench:
	
		Captured and annotated 5 of the 11 tests. The images show read and write operations with 
		a variety of data as well as some forced errors.
		
		uart_controller_tb.v log output:
			uart_controller_tb: starting
			TEST1: cfg write 0x07 expect read 0x07 -> got 0x7 : PASS
			TEST2: TX request data=0xA5 cfg(parity/stop/baud)=00/0/11 -> observed data=0xa5 cfg=00/0/11 : PASS
			TEST3: Status after reset expect tx_ready=1 rx_error=00 -> got 0x1 : PASS
			TEST4: RX read data expect 0x5A err=01 -> got data=0x5a : PASS
			TEST5: Status expect rx_error=01 -> got 0x3 : PASS
			TEST6: cfg write 0x19 (7O2@19.2k) expect read 0x19 -> got 0x19 : PASS
			TEST7: TX under cfg 0x19 expect data=0x3C baud=01 parity=01 stop=1 data_bits=0 -> got data=0x3c baud=01 parity=01 stop=1 data_bits=0 : PASS
			TEST8: Clean RX expect rx_error=00 -> status=0x1 : PASS
			TEST9: Write to status ignored expect unchanged rx_error bits -> status=0x1 : PASS
			TEST10: Read transmit reg expect 0 -> got 0x0 : PASS
			TEST11: RX stop error expect status bits2:1=10 -> status=0x5 : PASS
			uart_controller_tb: completed
			
UART Top Module
	It was simple to setup so the code is there. I wasn't able to test the top module on the board
	due to time limitations. This also means I wasn't able to perform any ILA testing. I think my 
	testbenchs were fairly comprehensive and allowed me to refine the modules for them to be less 
	error prone, but it's still always better to be able to test on the board and be able to use the
	ILA to see what the hardware components are doing.
	
	I also hadn't gotten around to signing up for a demo slot as I wasn't sure that I would be 
	finished on time. In some respect I was right, as it is 3:11AM on 12-09 and	I have just finished
	the documentation to a point that seems good.
	
Addiitonal Comments:
I utilized chatgpt for debugging the issues I encountered and for proper syntax assistance. 
I also had switched to using mostly VSCode as my editor. During this swtich I found out VSCode has 
an auto generated comment suggestion feature now that pops up every now and then. I used this and it
seemed to help me keep things organised. I think it uses Copilot for the comment creation, but I'm 
not sure.