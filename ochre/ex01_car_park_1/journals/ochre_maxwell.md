# Journal — Exercise 1 — Car Park 1

> **You:** `ochre_maxwell` · **Group:** `ochre` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry — 2026-11-11
**Commit reference:** `<!-- paste: git log --oneline -1 -->`

**What I implemented or decided:**
<!-- 2–4 sentences. Be specific about architecture choices. -->
I structured the FSM around the 5 different states considering all the changes needed at every stage to go to the next state. Implemented that when a second car is detected when still the back sensor is detected the state will remain the same unless the first car moves and then the cycle can start again.
**Why I structured it this way:**
<!-- What alternatives did you consider? Why did you reject them? -->
I followed the structure suggested and I used an FSM because the system has defined conditions and different transitions. In this way I could understand and  implement the problem in smaller steps.
**What I am not sure about:**
<!-- Honest uncertainty. Never graded for correctness — only for presence. -->
I need to improve my understanding of of the testbench and how to interpret the waveforms to verify that the system behaves as should be expected of it
**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->
It helped me understand what other things could be wrong even if the code compiles. Also showed that it's important to try the different scenarios.

---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**
The FSM worked as intended in the main operating scenarios. The testbenches, especially the waveforms, were super useful for understanding what was wrong with the code especially telling when it changed state unexpectedly.
**What I would change and why:**
I wanted to find a way to make it possible so that when the car was passing through the gate both front_sensor and back_sensor would become of value '1' at the same time for a bit but I wasn't able since it made the FSM change state to STOP.

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
I contributed to the design and implementation of the VHDL code. I also developed the testbench and tested the different scenarios.
