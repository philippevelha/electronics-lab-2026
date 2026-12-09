# Journal � Exercise 2 � Car Park 2

> **You:** `henna_bode` � **Group:** `henna` � **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

## Decision log

---

### Entry � 2026-12-04
**Commit reference:** `fb34273 [ADD] Task 1: declare types and internal signals`

**What I implemented or decided:**
I started by drawing the state diagrams for the entry gates (Gin1/Gin2) and the exit gates (Gout1/Gout2), following the transitions in section 3.2 of the task. Then I declared the architecture's types and internal signals (Task 1, Section 4.1).

![Entry gate FSM](img/lab2_entry_fsm.drawio.png)
![Exit gate FSM](img/lab2_exit_fsm.drawio.png)

**Why I structured it this way:**
- In the edge-detection signals lines, there is a comment "add for other gates". I declared them for all 8 sensors (A and B of Gin1, Gin2, Gout1, Gout2).
- The payment terminal is shared by both exit gates, so `payment_request` is a single output that both exit FSMs would want to write. If two processes assign the same signal, there are multiple drivers on one wire and this is a problem. So each exit FSM drives its own internal signal and they are combined with an OR at the output, the same way the task already does for `payment_accepted`: `payment_request <= payment_request_Gout1 or payment_request_Gout2;`

**What I am not sure about:**
The task says changes are accepted if justified but I am not sure how far we can deviate from it. At the moment we just have two changes. We also have to decide what happens in WAIT_PAYMENT 

**What the simulation or hardware told me I was wrong about:**
-

---

### Entry � 2026-12-02
**Commit reference:** `68a857d [IMPL] Add Parking_Controller entity with empty architecture`

**What I implemented or decided:**
I created carpark2gates.vhd with the Parking_Controller entity copied exactly from the task and an empty architecture just to check that the interface compiles. 

**Why I structured it this way:**
I kept the entity identical to the handout because the provided testbenches instantiate Parking_Controller with these exact names and ports. I compiled before adding any logic, so that later errors can only come from the new code. As the handout suggests the plan is to add and test one gate at a time.

**What I am not sure about:**
I need to decide with my group how to handle some parts of the task and justify the changes. I also wrote the wrong tag for this commit. 

**What the simulation or hardware told me I was wrong about:**
The entity compiled without errors.

---

### Entry � 2026-11-11
**Commit reference:** `<!-- paste: git log --oneline -1 -->`

**What I implemented or decided:**
<!-- 2�4 sentences. Be specific about architecture choices. -->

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
