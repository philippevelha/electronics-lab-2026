# Journal — Exercise 1 — Car Park 1

> **You:** `cobalt_nyquist` · **Group:** `cobalt` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry — 2026-12-22
**Commit reference:** `ab0651056e664dbb13c28ccf928eab5d70a5ed05

**What I implemented or decided:**
I implemented the entire testbench for the first exercise using the base skeleton that another group member provided. I decided to do one file with all four scenarios one after the other after talking to the other group members to simplify compilation and execution of the code. I decided to add all of the work at once despite working on it for weeks now just for personal convenience's sake.

**Why I structured it this way:**
At first I was rather prone on doing one file per test bench scenario as it was easier for me personally to implement or if anything, easier to visualize. After discussing about it with the other group members we settled on one file with all the scenarios to simplify compilation and execution of the code.

**What I am not sure about:**
As I am new to coding, the readability of the code is probably not the best and I could have implemented more functions especially for the idle checks in the fourth scenario but it was just easier for me to implement. Not sure if I was supposed to check for the WAIT_PASSWORD state each time, I only did it when I thought it was necessary. 

**What the simulation or hardware told me I was wrong about:**
Overall with this being my first direct experience with VHDL, it helped me grasp the concepts required for this task.

---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**
Implementing the testbench in one file actually simplified the compilation process although I struggled to piece the four scenarios together as I initially did a separate file for each scenario.
**What I would change and why:**
Would use more procedures and constants to simplify the readability of the code.

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
Aside from the base skeleton provided by a team member, I attempted to do the rest of the implementation by myself, thanks to this I learned the basics of the VHDL language and logic.
