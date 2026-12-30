# Journal � Lab 1 � FPGA Implementation

> **You:** `henna_bode` � **Group:** `henna` � **Opened:** 2026-12-09
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry � 2026-12-09
**Commit reference:** 3ede1a2 [IMPL] Lab1 first design: AND, OR and custom function

**What I implemented or decided:**
I implemented the first design from the lab slides: 3 inputs, 3 outputs that copy them, and 1 output with a logic function. 
I first did it alone with a function from the course slides, f = ab + b'c. Then, together with my group mates, I wrote the AND and OR versions and we tried them on the Basys 3.

**Why I structured it this way:**
top.vhd uses two copies of first_design, because the slides ask for at least two components: one uses sw(0) to sw(2), the other sw(3) to sw(5). The logic is separate from the board connections, so to go from one function to another I only changed one line in first_design.vhd. The unused LEDs are set to 0, because an output must always be driven.

**What I am not sure about:**


**What the simulation or hardware told me I was wrong about:**
In the first build Vivado gave critical warnings on the constraints file. I had enabled the lines of the buttons, but top.vhd has no button ports. It was an easy fix because in the next versions I commented them out and the warnings disappeared. The constraints file must match the ports of the top entity.

It was really nice to see the hardware working:
![Basys 3 running first design (AND)](../results/first_design_board.jpeg)

---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**

**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
