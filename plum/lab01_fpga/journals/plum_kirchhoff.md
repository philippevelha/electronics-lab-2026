# Journal — Lab 1 — FPGA Implementation

> **You:** `plum_kirchhoff` · **Group:** `plum` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry — 2026-12-17 — Reading the Calculator and other testbench
**Commit reference:** `<!-- 7e403496254c0e06e82c622c0866871d758d2147  -->`

**What I implemented or decided:**
I ran tb_seven_segment and followed value, position, an and seg through one complete scan. The 1234 test made the scan order easy to check because all four digits were different.

**Why I structured it this way:**
The four digits share seven segment lines. The active-low an signal selects one digit at a time, and seg determines what appears there. The testbench gives each digit two clock cycles, so a complete scan takes 80 ns.

**What I am not sure about:**
I could check the segment patterns in simulation. I couldn’t verify the FPGA pin assignments, the visible refresh rate or the brightness of the physical display.

**What the simulation or hardware told me I was wrong about:**
Near the end of the waveform, seg stayed at 7E as the input changed from −1000 to 10000. The changing an signal showed that scanning continued. Both values need five positions, so the driver displayed a dash in each of the four available positions.

## Post-submission reflection

**What worked and why:**
Comparing the ALU output with the stored result made the timing clear. At 465 ns the ALU had already calculated 2 − 8 = −6, while the accumulator still held 8. At 475 ns the next rising edge stored −6. This was the clearest example of the difference between combinational and sequential logic in my design.

**What I would change and why:**
Comparing the ALU output with the stored result made the timing clear. At 465 ns the ALU had already calculated 2 − 8 = −6, while the accumulator still held 8. At 475 ns the next rising edge stored −6. This was the clearest example of the difference between combinational and sequential logic in my design.

**What assumption did I carry in from the previous exercise that I had to revise here**
In the introductory XOR exercise, I could check an output from the current switch values alone. That approach was incomplete for the calculator. To explain why the output stayed at 17 when the input changed to −4, I also needed the previous stored value, the enable signal and the clock edge.

**What part of this was my own contribution, and what did I learn from a teammate:**
I ran the simulations on my PC, opened the VCD files in VaporView and checked the component waveforms against the calculator results. I used ChatGPT to help generate the VHDL and testbenches, interpret the waveforms and draft this journal. I have no specific teammate feedback recorded for these sessions.
