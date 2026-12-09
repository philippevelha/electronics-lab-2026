
> **You:** `gamboge_faraday` · **Group:** `gamboge` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry — 2026-11-16 
**Commit reference:** [REFLECT] Changed the file structure and added TODOS + 
[IMPL] Added the files for datapath and FSM with skeleton.

**What I implemented or decided:**
I decided to divide the system in three files. One for the datapath, one for the Control unit (FSM) and one for the instantiation and connection of the signals.

**Why I structured it this way:**
I considered doing everything in one file, however, I think this division makes it easier to debug and to implement later. 

**What I am not sure about:**
I'm not sure whether this is the best way to structure it in the end, since I haven't had direct experience yet. Going forward in the project will allow me to evaluate if this is the case, and provide insights also for later projects.

**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->

---
<!-- Copy the block above for each significant commit. -->

### Entry — 2026-11-18 
**Commit reference:** [IMPL] Implementation of the FSM. 

**What I implemented or decided:**
Starting from the FSM that we have drawn on paper last wednesday, I wrote the code for the FSM while my groupmates checked and tested the logic. I decided to create three separate processes for states, next states and outputs. I decided to encode the control signals for the two displays independently using a 3-bit gray code. We decided together to make the led blink for three clock cycles, using a counter in the datapath (to be implemented).

**Why I structured it this way:**
I used three processes to decouple the code and have an easier time debugging and finding out what breaks later. I decided to use two independent 3-bit gray codes to minimize the bits used and to avoid glitches.

**What I am not sure about:**
I'm not sure if using two 3-bit codes is the best idea or if there are better alternatives, also considering the future structure of the datapath.

**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->

---



### Entry — 2026-11-19 
**Commit reference:** [IMPL] Implementation of the display and the single counter for the datapath and logic for the LEDs. 

**What I implemented or decided:**
I implemented the display, the counter and the LEDs in the datapath. I decided to use only one 4-bit counter that can count either to 3 or to 10 depending on the control signal. I implemented the display with concurrent conditional assignments.

**Why I structured it this way:**
I decided to use one counter to simplify the logic. I kept the display outside a clocked process to avoid clutter code and prevent a 1-clock-cycle delay in the ouputs.

**What I am not sure about:**
I am not sure if using a buffer for the counter is the best idea. I find the logic to start and stop the counter a little bit heavy and perhaps it is not the best way to doit.

**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->

---

### Entry — 2026-11-26 
**Commit reference:** [TEST] Implementation of the testbench for scenario 1: normal entry. Test is passed without errors.

**What I implemented or decided:**
I decided to check if the system goes back to idle from the outputs of the leds and the display.


**Why I structured it this way:**
Because the state IDLE is the only with those specific outputs.

**What I am not sure about:**
I am not sure wheter it would be better to encode the states and put them into a register to check if we are in a certain state.

**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->



### Entry — 2026-11-30 
**Commit reference:** [TEST] Implementation of the testbench for scenario 2, 3 and 4. Stability constraint. Test passed. Testbench completed. 

**What I implemented or decided:**
I decided to change the way the password is passed. I input the passwords before we go to wait password so that they will be stable in the wait period of 10 clock cycles.
I completed the other three scenarios of the testbench.
I check the reset_n (scenario 4) in an asynchronous way by resetting in the middle of a cycle and not on a rising edge.

**Why I structured it this way:**
The constraint is that passwords must be stable during the 10-clock cycle waiting.Even if this is not realistic in a real car parking, this satisfies the constraint. 


**What I am not sure about:**
I am not sure whether I put enough checks and whether I should test it more. I just did the 4 scenarios in the handout.


## Post-submission reflection

**What worked and why:**

**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
