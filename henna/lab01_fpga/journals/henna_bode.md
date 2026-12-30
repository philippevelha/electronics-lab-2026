# Journal � Lab 1 � FPGA Implementation

> **You:** `henna_bode` � **Group:** `henna` � **Opened:** 2026-12-09
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log
### Entry � 2026-12-30
**Commit reference:** `1f4991e [IMPL] Lab1 calculator: ALU`

**What I implemented or decided:**
I implemented the ALU of the calculator starting from the professor's skeleton. It is a combinational block that computes a + b, a - b, a * b or a simplified division on 16-bit signed numbers.

I also added two cases to the given testbench: a negative result (3 - 8 = -5) and an overflow (300 * 200).

**Why I structured it this way:**
The process starts with r <= a, so r always has a value. 
The operand a is the accumulator and b the switches, so the subtraction is "previous result minus new number". 
The multiplication is outside the process and always computed, the process only selects its result. 
I replaced the division with a shift, because the slides do not ask for it and a real division fails when b = 0.

**What I am not sure about:**
Same doubt as previous entry.

**What the simulation or hardware told me I was wrong about:**
I was already familiar with signed numbers, but not with how to write them in VHDL. The overflow test gives -5536 instead of 60000, because the result wraps modulo 2^16.

---

### Entry � 2026-12-30
**Commit reference:** `6eb7c3e [IMPL] Lab1 calculator: accumulator`

**What I implemented or decided:**
I implemented the accumulator of the calculator, starting from the professor's skeleton. It is a 16-bit register that keeps the last result: acc_init sets it to 0, acc_enable stores the value coming from the ALU, and otherwise it keeps its value. 

I also fixed a typo in the given testbench (`reset <= 10';` instead of `reset <= '1';`), which did not compile.

**Why I structured it this way:**
I used a clocked process with an asynchronous reset, like the state register of the car park. There is no final else, because a register has to keep its value when nothing is active. The ports are signed and not std_logic_vector, because the calculator also has to work with negative numbers.

**What I am not sure about:**
How to put all the pieces together with my group mates...

**What the simulation or hardware told me I was wrong about:**
I got a few syntax errors because I confused the symbols. I put a semicolon after the last port, and I wrote `acc_in <= acc_out` instead of `acc_out <= acc_in`.
The (fixed) simulation showed the value 3 stored at 45 ns, on the rising edge of the clock and not when acc_enable goes to 1 at 40 ns.

---

### Entry � 2026-12-30
**Commit reference:** `6eb7c3e [IMPL] Lab1 calculator: accumulator`

**What I implemented or decided:**
I implemented the accumulator of the calculator, starting from the professor's skeleton. It is a 16-bit register that keeps the last result: acc_init sets it to 0, acc_enable stores the value coming from the ALU, and otherwise it keeps its value. 

I also fixed a typo in the given testbench (`reset <= 10';` instead of `reset <= '1';`), which did not compile.

**Why I structured it this way:**
I used a clocked process with an asynchronous reset, like the state register of the car park. There is no final else, because a register has to keep its value when nothing is active. The ports are signed and not std_logic_vector, because the calculator also has to work with negative numbers.

**What I am not sure about:**
How to put all the pieces together with my group mates...

**What the simulation or hardware told me I was wrong about:**
I got a few syntax errors because I confused the symbols. I put a semicolon after the last port, and I wrote `acc_in <= acc_out` instead of `acc_out <= acc_in`.
The (fixed) simulation showed the value 3 stored at 45 ns, on the rising edge of the clock and not when acc_enable goes to 1 at 40 ns.

---

### Entry � 2026-12-09
**Commit reference:** `3ede1a2 [IMPL] Lab1 first design: AND, OR and custom function`

**What I implemented or decided:**
I implemented the first design from the lab slides: 3 inputs, 3 outputs that copy them, and 1 output with a logic function. 
I first did it alone with a function from the course slides, f = ab + b'c. Then, together with my group mates, I wrote the AND and OR versions and we tried them on the Basys 3.

**Why I structured it this way:**
top.vhd uses two copies of first_design, because the slides ask for at least two components: one uses sw(0) to sw(2), the other sw(3) to sw(5). The logic is separate from the board connections, so to go from one function to another I only changed one line in first_design.vhd. The unused LEDs are set to 0, because an output must always be driven.

**What I am not sure about:**
--

**What the simulation or hardware told me I was wrong about:**
In the first build Vivado gave critical warnings on the constraints file. I had enabled the lines of the buttons, but top.vhd has no button ports. It was an easy fix because in the next versions I commented them out and the warnings disappeared. The constraints file must match the ports of the top entity.

It was really nice to see the hardware working:
![Basys 3 running first design (AND)](../results/first_design_board.jpeg)

---
<!-- Copy the block above for each significant commit. -->

## Post-submission reflection

**What worked and why:**

**What I would change and why:**
<!-- Be specific. Reference commit hashes. -->

**What assumption did I carry in from the previous exercise that I had to revise here:**
<!-- Required from Exercise 2 onward. -->

**What part of this was my own contribution, and what did I learn from a teammate:**
