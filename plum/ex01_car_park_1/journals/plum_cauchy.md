# Journal — Exercise 1 — Car Park 1

> **You:** `plum_cauchy` · **Group:** `plum` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry - 2026-12-23 - State diagram, from drafts to final
*Written retrospectively about commits 1453152 and 6f0eb6e from 2026-11-11.*

**Commit reference:** `1453152` (drafts v1, v2), `6f0eb6e` (final)

**What I implemented or decided:**
I drew two drafts of the state diagram on paper and then committed a clean final version. The five states come from the handout. The final diagram has 11 numbered arrows, each with its condition, and notes for the counter and the reset.

**Why I structured it this way:**
The drafts changed in three places:
- In v1, the arrows to right_pass and wrong_pass both said "counter < 10", so nothing separated a correct password from a wrong one. v2 separates them, and the final version checks the password at count = 9.
- v1 had no arrow from right_pass back to idle. v2 added it.
- That arrow needed back_sensor = 0 in v2. In the final version it needs back = 1 and front = 0, meaning the car has passed.

With the same condition on both password arrows, the FSM could not tell a right password from a wrong one. The back_sensor change follows the handout, where the car has passed when back_sensor = 1.

**What I am not sure about:**
I wasn't sure when the counter should reset, or what should happen if a second car arrives while the first is still passing.

**What the simulation or hardware told me I was wrong about:**
The mistake here shows up against the handout, not in a simulation. Draft v2 went from right_pass back to idle when back_sensor = 0. In Scenario 1 of the handout, the system returns to IDLE when back_sensor = 1, because that is when the car has passed. The final diagram has the correct condition.

---

### Entry - 2026-12-23 - Two fixes in car_park.vhd
*Written retrospectively about commit 869ee99 from 2026-11-18.*

**Commit reference:** `869ee99`

**What I implemented or decided:**
I reviewed the first version of car_park.vhd (32e6df8) and fixed two bugs. There was an extra ';' after the last port, and the reset was checked with '1' although reset_n is active-low. It is now checked with '0'.

**Why I structured it this way:**
I changed only those two lines. The handout asks for an active-low reset, so with '1' the circuit would have been held in reset during normal operation.

**What I am not sure about:**
The clock process still had no rising_edge(clk). I did not change that in this commit.

**What the simulation or hardware told me I was wrong about:**
My two fixes were not enough to make the file compile. ghdl -a then showed the next errors: '1111111' needs double quotes because it is a vector, and the case statement was unfinished.

---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**
Practising on small files first. On 17 November I had the same extra ';' error in my own OR gate, and I added an active-low reset to my own flip-flop. The next day I found both problems in car_park.vhd.
A phone lock screen also helped me understand FSMs. I added a TRY AGAIN state that goes back to LOCKED, and WRONG_PASS does the same with WAIT_PASSWORD.

**What I would change and why:**
I would give the final diagram (6f0eb6e) a proper background, because its grey text was hard to read and I had to rewrite the conditions as a table.

**What assumption did I carry in from the previous exercise that I had to revise here:**
Not applicable, this is the first exercise.

**What part of this was my own contribution, and what did I learn from a teammate:**
My part was the state diagram (1453152, 6f0eb6e) and the two fixes in 869ee99. I also contributed to writing the VHDL file with my group. The final version uses rising_edge(clk) in the state register, which is the part I left open in 869ee99. It also has separate processes for the next state, the counter, the blinking and the outputs.
