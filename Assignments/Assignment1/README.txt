Taylor Zaugg
Assignment 1
ECE 430

File structure should, hopefully, be organized in a easy to navigate manner.
Each part is separated. Each part has a code and images/video file. Breakdown
should be something as follows:

	Code
		Sources
		Simulations
		Constraints
		
	Images_Video
		Waveform
		Schematic (Includes implementation schematic)
		Synthesis

Issues Encountered:
I got stuck on part 2 for more hours than I care to state because of Vivado's
default simulation max time of 1000ns. I kept rewritting the modules for 
nothing to change until it finally hit me that it was always stopping at
1000ns because of that setting.

I'm a bit unsure how the timing simulations is supposed to look like. 
After I ran it for Part 1, it gave me a log output that I used snipping tool to
capture (Part 1 - Images - TimingSim). Yet this doesn't seem to provide any 
information.

Addiitonal Notes:
I utilized chatgpt for debugging the issues I encountered and for proper syntax
assistance.