# Journal — Exercise 2 — Car Park 2

> **You:** `madder_bode` · **Group:** `madder` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry — 2026-25-11
**Commit reference:** `5bf3ef73064cc6bc10e9d42a0bd1b66813ec8790`

**What I implemented or decided:**
I told everyone how to initialize a local repository in order to use github in the right way and so I pushed an intial version just to make a base for everyone to download 

**Why I structured it this way:**
The "structure" is just the sigasi project and the rest are the files that were given

**What I am not sure about:**
Why are the files already made? What are we supposed to actually do? Why I don't understand anything about this labs, what we should do, how it should be done, ecc...? 

**What the simulation or hardware told me I was wrong about:**
<!-- Leave blank now. Fill in when you find out. Most important field. -->

---
### Entry — 2026-30-12
**Commit reference:** `b3076999754d1b54baf3ddbff86014b91b990f29`

**What I implemented or decided:**
I fixed the carpark2gates file checking for the other state (Gout1<->Gout2 and Gin1<->Gin2) so that the payment and the counting of the available parking lot (that are common variables) gets accesed one at the time. Then modified the delta variable to make it from -2 to 2 (so it doesn't initialize a 32bit integer); added the return to IDLE that was missing in certain cases and finally fixed the testebenches that didn't stop quite right. P.S. I also made the commit for Dimal Anushka when he sent the files to me.

**Why I structured it this way:**
I structured like this (the gout and gin thing) because it's the only clean way, the other option was to add delay but even then just checking weather the other stops being in the same state is enough. The IDLE thing is needed from the FSM so that was necessary. For the testbenches I just followed the "Best Practice" that I found online (I asked AI what was the best way to stop a testbench)

**What I am not sure about:**
Maybe I should have put the condition only in gout2 and gin2 so that the second entrance/exit has the constraints and the first one is free but if it works i guess it doesn't matter? I'm not really sure about the IDLE in the FSM I should check it again to be sure that that IDLE goes there.

**What the simulation or hardware told me I was wrong about:**
Nothing because the only change I made was something not on the testbenches (the concurrent payment and the concurrent parking when there is free parking space)

## Post-submission reflection

**What worked and why:**

**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
