# Journal — Exercise 2 — Car Park 2

> **You:** `plum_cauchy` · **Group:** `plum` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry - 2026-12-23 - Entry and exit gate diagrams
*Written retrospectively about commit 82182af from 2026-11-24.*

**Commit reference:** `82182af`

**What I implemented or decided:**
I sketched the entry gate and the exit gate by hand, then committed a clean diagram of each. The entry gate has 4 states and the exit gate has 5. Each diagram is used twice, for Gin1/Gin2 and Gout1/Gout2.

**Why I structured it this way:**
I followed the handout for the states and most of the conditions, and I didn't consider another layout. The count changes only on the last arrow, when sensor B goes back to 0 and the car has cleared the gate. In WAIT_PAYMENT the machine stays even if the car leaves sensor A, because the handout lists it that way.

**What I am not sure about:**
Whether the barrier should already be open in CAR_DETECTED and PAYMENT_OK. I marked both with "?" in the diagrams.

**What the simulation or hardware told me I was wrong about:**
On 23 December I ran parking_tb_custom on the group's final VHDL in GHDL. All tests passed, and I looked at the waveform in GTKWave. At about 236 ns there is one space left and a car at both entry gates. Only in1 goes to 1 and in2 stays at 0. When that car is inside, red goes to 1, at about 275 ns.
This shows a gap in my entry diagram. Arrow 1 only checks count < CAPACITY, and that is true for both gates at the same moment, so both barriers would open for one space. The final VHDL reserves the space for Gin1 first.

---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**
Sketching each gate by hand first helped me get the states and arrows right before the clean version. I also needed only two diagrams for four gates, because gates of the same type work the same way.

**What I would change and why:**
I would settle the two "?" barrier outputs before committing 82182af, because the VHDL needs a fixed value for them.

**What assumption did I carry in from the previous exercise that I had to revise here:**
In Car Park 1 I only had to think about one gate and one car at a time. In Car Park 2 the gates share one count, so two can act at the same moment. My entry diagram checks count < CAPACITY for each gate separately, so with one space left both barriers would open.

**What part of this was my own contribution, and what did I learn from a teammate:**
My part was the two sketches and the two gate diagrams. I also contributed to writing the VHDL file with my group. The final VHDL answers my two "?" marks: the barrier is open in both CAR_DETECTED and PAYMENT_OK. It also covers a case my diagrams miss: if two cars arrive when one space is left, only Gin1 opens.
