# Journal — Lab 1 — FPGA Implementation

> **You:** `henna_cauchy` · **Group:** `henna` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry — 2026-12-30
**Commit reference:** `8d3a9b77aa4710aa3921e9beeba24436718ac2da`

**What I implemented or decided:**
I implemented the debouncer and calcolatrice code. 
The `calcolatrice` code links the ALU, debouncer, accumulator, and the 7-segment driver so that, if brought onto a board, it may work as a calculator using the behaviour described in the code.
**Why I structured it this way:**
<!-- What alternatives did you consider? Why did you reject them? -->
Each block is separated for ease of testing. If one block failed, it was easier to understand which one and where it broke.
I considered implementing a more complex FSM making more work happen on the central calcolatrice block, but I discarded it due to its high complexity.
**What I am not sure about:**
<!-- Honest uncertainty. Never graded for correctness — only for presence. -->
I wasn't sure at the start of how I could implement such system with a simple calcolatrice file, but now I'm sure about what I did.
**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->
The simulation went smoothly, and what I believed to work seemed to actually work well.

---

## Post-submission reflection

**What worked and why:**

**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
My part in this was the calcolatrice and debouncer, both vhd and testbench,  
