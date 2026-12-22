# Journal — Lab 1 — FPGA Implementation

> **You:** `plum_cauchy` · **Group:** `plum` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry - 2026-12-22 - Checking the calculator before it goes on the board
**Commit reference:** results: `4f41e8a`, constraints: `fdb681d`

**What I implemented or decided:**
I ran tb_debouncer and tb_alu in GHDL and checked the waveforms in GTKWave. Both pass, and the waveforms are in results/. In tb_debouncer the button is held for 12 clock ticks and pulse is 1 for only 1 tick, which is what the lab slides ask for.
The constraints file calculator.xdc for the Basys 3 is based on the professor's master file. It has not been tried in Vivado yet.

**Why I structured it this way:**
The buttons follow the slide: centre = init, up = add, left = subtract, right = multiply. Reset is on the down button because it is the only one left.
The seg pins are in the opposite order from the master file. In calculator.vhd seg(6) is segment a, but in the master file seg[0] is segment a. Copying the lines directly would show wrong digits even though all the names match.

**What I am not sure about:**
The output result has 32 bits and no pins on the board, so I expect Vivado to complain about it. This still has to be solved. I also have not run tb_accumulator, tb_seven_segment and tb_calculator myself.

**What the simulation or hardware told me I was wrong about:**
1. I predicted that the ALU outputs nothing when no button is pressed. It outputs b, the stored answer (7 in the first test).
2. I thought stable_value went to 0 when the button was released for 2 ticks (236-256 ns). It stayed at 1, because a release needs 3 stable ticks in this test. The debouncer treated the gap as a bounce, so there was no second pulse at 256-336 ns. stable_value only went back to 0 at about 405 ns.

---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**
Predicting the value first and then opening the waveform. The two predictions I got wrong showed me how the ALU default and the debouncer countdown work.

**What I would change and why:**
I would run all five testbenches. In 4f41e8a I only covered the debouncer and the ALU. I would also set GTKWave to signed decimal from the start, because in hexadecimal the value was cut off and I read a 7 as 0.

**What assumption did I carry in from the previous exercise that I had to revise here:**
In the car park labs the sensor inputs came from the testbench as clean 0 and 1 values. Here the input is a real button, which bounces and stays pressed for many clock ticks. I did not know what a debouncer was before this lab, and I had to learn why one press must become a single one-tick pulse.

**What part of this was my own contribution, and what did I learn from a teammate:**
My part was running and checking the debouncer and ALU simulations and saving the results. calculator.vhd and the testbenches are the group's shared work, committed from plum_kirchhoff's account.
