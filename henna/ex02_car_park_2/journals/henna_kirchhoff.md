# Journal — Exercise 2 — Car Park 2

> **You:** `henna_kirchhoff` · **Group:** `henna` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

---

### Entry · 2026-12-25

**Commit reference:** `dcfee37 [DOCS] design document for car park 2`

**What I implemented or decided:**
Added `report_car_park_2.md` with the FSM tables, the six design choices, assumptions, results of the four test cases and known limitations.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**
-

---

### Entry · 2026-12-25

**Commit reference:** `c1cb8b9 [RESULTS] simulation waveforms for test cases 1-4` (annotated in `39201d7`)

**What I implemented or decided:**
Ran the four testbenches with GHDL, opened the waveforms in GTKWave and added screenshots of cases 1-4 with the key events marked.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**
All four cases finished with no assertion errors or warnings. car_count: case 1 `0 1 2 3 2 4 5 4 3`, case 2 `0 1 2 1 2 3 4 5 6 7`, case 3 `0 2 1 0 1 2 3 4 5 6 7`, case 4 `0 1 2 3 4 5 6 7 6 5 6 7`.

---

### Entry · 2026-12-25

**Commit reference:** `5fe81fa [TEST] connect testbenches 1-4 to Parking_Controller and fix checks`

**What I implemented or decided:**
Connected the four provided testbenches to `Parking_Controller(Behavioral)`. Fixed: cases 2-4 still had `MODULE_NAME` / `YOUR_MODULE_...`, cases 3 and 4 had the wrong entity name, the `payment_request` checks expected `'0'` while waiting for payment (now `'1'`), a stray `assert` without condition in case 3, and added a final `wait;` so the stimulus does not restart.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**

---

### Entry · 2026-12-25

**Commit reference:** `5fb8764 [ADD] Task 6: display, indicator lights and payment outputs`

**What I implemented or decided:**
7-segment decoder for the free spots (`PARKING_CAPACITY - car_count`, codes from the handout's table, active low), `Green_Light` when `car_count < CAPACITY`, `Red_Light` when full, and `payment_request` / `payment_accepted` as the OR of the two exit gates.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**
-

---

### Entry · 2026-12-09

**Commit reference:** `3d3368e [ADD] Task 5: car counter`

**What I implemented or decided:**
Clocked counter process that adds `inc_Gin1` and `inc_Gin2` and subtracts `dec_Gout1` and `dec_Gout2` in the same clock cycle, then clamps the result to `0 .. PARKING_CAPACITY`.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**

---

### Entry · 2026-12-08

**Commit reference:** `e536d2b [ADD] Task 4: exit gate Gout1 state machine` and `4ede0d9 [ADD] Task 4: exit gate Gout2 state machine`

**What I implemented or decided:**
Exit FSMs IDLE -> WAIT_PAYMENT -> PAYMENT_OK -> CAR_EXITING -> CAR_EXITED -> IDLE for both exits. Differences from the handout: barrier opens in PAYMENT_OK, WAIT_PAYMENT returns to IDLE if the car leaves without paying, CAR_EXITING returns to PAYMENT_OK if the car reverses. Gout2 is a copy of Gout1.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**

---

### Entry · 2026-12-06

**Commit reference:** `a532a31 [ADD] Task 3: entry gate Gin1 state machine` and `e8bff7f [ADD] Task 3: entry gate Gin2 state machine`

**What I implemented or decided:**
Entry FSMs IDLE -> CAR_DETECTED -> CAR_ENTERING -> CAR_ENTERED -> IDLE, with the reversing transition back to CAR_DETECTED. The barrier opens in CAR_DETECTED and `inc` is 1 for one clock when sensor B clears. Gin2 is a copy of Gin1.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**

---

### Entry · 2026-12-05

**Commit reference:** `a37f425 [ADD] Task 2: state register process`

**What I implemented or decided:**
Clocked process with asynchronous active-low reset: on reset all four gates go to IDLE and the stored sensor values to '0'; on each rising edge every gate takes its next state and the sensor values are stored in the `*_prev` signals.

**Why I structured it this way:**

**What I am not sure about:**

**What the simulation or hardware told me I was wrong about:**
-

---

### Entry — 2026-11-11
**Commit reference:** `<!-- paste: git log --oneline -1 -->`

**What I implemented or decided:**
<!-- 2–4 sentences. Be specific about architecture choices. -->

**Why I structured it this way:**
<!-- What alternatives did you consider? Why did you reject them? -->

**What I am not sure about:**
<!-- Honest uncertainty. Never graded for correctness — only for presence. -->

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
