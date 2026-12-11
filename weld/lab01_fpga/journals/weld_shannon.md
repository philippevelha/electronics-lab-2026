# Journal � Lab 1 � FPGA Implementation

> **You:** `weld_shannon` � **Group:** `weld` � **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry � 2026-12-09
**Commit reference:** `<!-- paste: git log --oneline -1 -->`
f4b0295 (HEAD -> main, origin/main, origin/HEAD) Merge branch 'main' of https://github.com/philippevelha/electronics-lab-2026
**What I implemented or decided:**
<!-- 2�4 sentences. Be specific about architecture choices. -->
I have finished up the accumulator, the alu, and the debouncer. I tested all three of them and they worked, now I just need to finish up the calculator file.
**Why I structured it this way:**
<!-- What alternatives did you consider? Why did you reject them? -->
I never understand this question, I structured it this way because it works.
**What I am not sure about:**
<!-- Honest uncertainty. Never graded for correctness � only for presence. -->
what exactly does the accumulator do?
**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->
how the alu is supposed to work.
---
<!-- Copy the block above for each significant commit. -->

### Entry � 2026-12-09
**Commit reference:** `<!-- paste: git log --oneline -1 -->`
eb554b9 (HEAD -> main) [FIX] switched what left and right do for the buttons, didn't discovered this until the tb file, wtf man
**What I implemented or decided:**
<!-- 2�4 sentences. Be specific about architecture choices. -->
I did all of the testing, got all of the vcd files done. I tested on real hardware and everything works great.
**Why I structured it this way:**
<!-- What alternatives did you consider? Why did you reject them? -->
I had to change the division to addition because it took like 40 ns to complete and that's 4 clock cycles which is no good.
**What I am not sure about:**
<!-- Honest uncertainty. Never graded for correctness � only for presence. -->
nothing, I'm the goat.
**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->
Division to too lengthy
---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**
The code, because I'm the goat.
**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->
Probably should've figured out that division was too long a while ago.
**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->
Using Vivado after vs code was really hard, but I got used to it.
**What part of this was my own contribution, and what did I learn from a teammate:**
thank you very much claude, I used it to figure out that division wouldn't work (which I probably should've already known).