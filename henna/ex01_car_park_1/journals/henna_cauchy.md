# Journal — Exercise 1 — Car Park 1

> **You:** `henna_cauchy` · **Group:** `henna` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry — 2026-11-11
**Commit reference:** `e83d9cd36196aa90f397e1e1a311a20091d53aa8`

**What I implemented or decided:**
<!-- 2–4 sentences. Be specific about architecture choices. -->
I made the first basic structure of the FSM and of the datapath. I also decided how to start with the structure of the `.vhd` file, with the clock process and counter wrapping all other processes.

**Why I structured it this way:**
<!-- What alternatives did you consider? Why did you reject them? -->
I took inspiration from the clock in the traffic light exercise. I considered also making separate processes: `state_register`, `clock`, `FSM` but ultimately decided to merge them in order to update the clock cycle counter in an easier way. 

**What I am not sure about:**
<!-- Honest uncertainty. Never graded for correctness — only for presence. -->
I still have to decide how long should a clock cycle take and figure out how to connect the system with the contributes from the other members.

**What the simulation or hardware told me I was wrong about:**
<!-- No simulation was done yet>
<!-- Leave blank now. Fill in when you find out. Most important field. -->

---
<!-- Copy the block above for each significant commit. -->


### Entry — 2026-11-25
**Commit reference:** `b8017828448e7997c324fdfff6a61d4e13354987`

**What I implemented or decided:**
<!-- 2–4 sentences. Be specific about architecture choices. -->
I implemented the test bench, including the four scenarios proposed in the assignment. It runs at a 50 MHz clock frequency. A `check()` procedure tracks the errors through the four proposed scenarios, and returns what went wrong on the terminal.

**Why I structured it this way:**
<!-- What alternatives did you consider? Why did you reject them? -->
I chose this design as it was the closest to the older test benches seen in class, and because of restrictions coming from the VHDL code to be tested. I also considered whether to generate a clock in a dedicated process, but in the end I went with a single concurrent statement (`clk <= not clk after clk_period / 2`) as it was cleaner.

**What I am not sure about:**
<!-- Honest uncertainty. Never graded for correctness — only for presence. -->
I am mostly sure about everything I've done, the only thing I couldn't see instantly was that the clock needed an eleventh cycle to complete the state transition.

**What the simulation or hardware told me I was wrong about:**

As I stated in the previous question, I could not see instantly that the clock needed an eleventh cycle to complete the state transitions in order to input the password.
I also didn't expect to need to specify `stop-time=2000ns` in the `-r` command. Vaporview wouldn't show the signals properly, but limiting the test duration fixed the issue.
---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**
We managed to find out a good FSM and datapath that could describe the architecture well enough to make it easily implementable.<br>
We also implemented the testbench at the same time of the code to test, making it easier to coordinate and find issues with eachother's works.<br>
**What I would change and why:**
The code seems to work as best as it can, with all of our efforts combined, so I don't think a change is needed. Nevertheless, if I could redo the project alone, I would rewrite the `RIGHT_PASS` to `STOP` transition in order to consider the case where two cars are at the gates, with a slight gap between them, in a different way.<br>
**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
I helped my teammates with the VHDL syntax and with the reasoning to make a general system. I helped my teammates with the FSM and datapath design, basic clock architectures, and I implemented most of the test bench features. I learned some basics of git from my teammates.
