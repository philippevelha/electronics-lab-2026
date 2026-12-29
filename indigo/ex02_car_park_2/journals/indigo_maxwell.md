# Journal — Exercise 2 — Car Park 2

> **You:** `indigo_maxwell` · **Group:** `indigo` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry - 2026-12-29
**Commit reference:** `90125e5 [FIX] Count cars that enter or exit at the same time`

**What I implemented or decided:**
I fixed the car counter in `Parking_Controller.vhd`. The `if/elsif` chain is now four separate `if`s, one per gate, that update a variable `count`. The result is assigned to `car_count` at the end.

**Why I structured it this way:**
With `elsif`, only one gate was counted per clock cycle. I used a variable because it updates immediately, while with the signal only the last assignment would count.

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**
Test case 3 failed: two cars entered together but only one was counted, so later the barrier at Gout2 did not open for the second car. After the fix, all four test cases run without errors.

---

## Post-submission reflection

**What worked and why:**

**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
