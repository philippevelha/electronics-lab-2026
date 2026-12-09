# Journal � Exercise 1 � Car Park 1

> **You:** `teal_kirchhoff` � **Group:** `teal` � **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry � 2026-11-18
**Commit reference:** `<!-- paste: git log --oneline -1 -->`

**What I implemented or decided:**
3cb55ea, a3f3743 I fixed the state diagram, because I realized that there were some scenarios that we didnt consider. 

**Why I structured it this way:**
From the state Wrong_Pass if a wrong password is entered we must stay in the state Wrong_Pass. We didnt consider this possibility

**What I am not sure about:**
I'm still not sure about the reset. Up to now we decided to keep an arrow that goes into Idle with reset_n=0 but I'm not sure it is the right way.

**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->


### Entry � 2026-11-19
**Commit reference:** 
1165004 `<!-- paste: git log --oneline -1 -->`

**What I implemented or decided:**
I fixed the state diagram by adding a transition condition, counter>=10, and by adding the missing outputs in Idle state

**Why I structured it this way:**
The transition from wait_pass to right_pass and wrong_pass didnt check if the counter was greater than 10, so the passwords were checked immediately.

**What I am not sure about:**
I dont know if I have to write the self loops in every state or it is trivial


### Entry � 2026-12-08
**Commit reference:** 
c5f18de, 594f0fd,f96e8c0`<!-- paste: git log --oneline -1 -->`

**What I implemented or decided:**
I implemented 3 and 4 scenario of the testbench

**Why I structured it this way:**
I assumed that between car 1 passing and car 2 arriving front sensor stays at 1 and doesnt go back to 0. 

**What I am not sure about:**
The assumption I made for scenario 3. I dont know if front sensor should go back to 0. I will ask my teammates

**What the simulation or hardware told me I was wrong about:**


### Entry � 2026-11-11
**Commit reference:** `<!-- paste: git log --oneline -1 -->`

**What I implemented or decided:**
At first I tried to figure out how 

**Why I structured it this way:**
<!-- What alternatives did you consider? Why did you reject them? -->

**What I am not sure about:**
<!-- Honest uncertainty. Never graded for correctness � only for presence. -->

**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->

---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**

**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
