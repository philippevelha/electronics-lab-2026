# Journal — Lab 2 — FPGA Implementation

> **You:** `indigo_maxwell` · **Group:** `indigo` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry - 2026-12-16
**Commit reference:** `e544551 [FEAT]: add professors source files and constraint (not compiling)`

**What I implemented or decided:**
I added the professor's PIG game files to the repository without modifying them: the eight VHDL files in `src/` and the general `Basys3_Master.xdc` in `constraints/`. The Vivado project is outside the repository and points to these files.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**
The project did not build with the original constraints. Synthesis and routing finished, but the bitstream step failed: the `.xdc` uses `clk`, `sw`, `led`, `seg`, `an`, `btnC`..., while the top module has `CLK`, `SW`, `LED`, `SSEG_CA`, `SSEG_AN`, `BTN`. Vivado ignored every pin assignment and the clock. Fixed in `db7dfa8`.

---
### Entry - 2026-12-16
**Commit reference:** `db7dfa8 [FIX] Rename ports in Basys3_Master.xdc to match the top module`

**What I implemented or decided:**
I renamed the ports in `Basys3_Master.xdc` to match the entity `piggame`. For example `clk` became `CLK`, `seg`/`dp` became `SSEG_CA`, and `btnC`, `btnU`, `btnD`, `btnL`, `btnR` became `BTN[0]` to `BTN[4]`. The pins, the I/O standards and the 10 ns clock are the same as before.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**
With this commit I was able to test the game on a real board in the class lab, and I spotted these bugs:
- Rolling a 1 kept the turn and added 1 point, while rolling a 2 lost the turn. The control unit was reading the die value from before the last increment.
- Reaching 100 points did not win until the opponent held, and the display was wrong above 99.
- A high total could go back to a small number, because the 7-bit register overflowed.

Fixed in `d897ca1`.

---
### Entry - 2026-12-29
**Commit reference:** `d897ca1 [FIX] Correct die, win and player logic in the pig game`

**What I implemented or decided:**
I corrected the game logic in four files.
- `datapath_piggame.vhd`:
  - `DIE1`, `D` and `WN` are now combinational instead of registers.
  - The additions stop at 127 and the displayed score stops at 99.
  - `CP` and `FP` are `in` instead of `inout`.
- `controlunit_piggame.vhd`:
  - `CP = '0'` now loads `TR1` and `CP = '1'` loads `TR2` (they were swapped).
  - A new state `LOADTR` waits for the total to be updated before `TEST`.
  - `CP` changes in `TEST`, and only if nobody has won.
- `main_piggame.vhd`: the player LEDs match the scores, and the win LEDs turn off when there is no win.
- `debouncer.vhd`: the reset of the delayed signal was active low, now it is active high like the others.

**Why I structured it this way:**
The fixes follow Figures 6-30 and 6-31 of the lab material. There the comparators and the multiplexer are combinational, `LDT1` is active when `CP` is 0, and the current player changes in `TEST` only when `WN` is 0. `LOADTR` is not in the figure: it is needed because `LDT1`/`LDT2` are registered outputs here, so the total is updated one clock cycle later.

**What I am not sure about:**
- This version has been simulated and built, but not tried on the board yet.
- The debouncer waits 2^15 clock cycles, about 0.33 ms. This may be too short for a real button.

**What the simulation or hardware told me I was wrong about:**

---

## Post-submission reflection

**What worked and why:**

**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
