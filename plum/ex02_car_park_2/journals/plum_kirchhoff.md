# Journal — Exercise 2 — Car Park 2

> **You:** `plum_kirchhoff` · **Group:** `plum` · **Opened:** 2026-11-11
> The code in this folder is shared with your group. **This journal is yours alone.**
> Write entries as you work, not after the fact.

---

## Decision log

### Entry — 2026-12-09

**Commit reference:** Pending

**What I implemented or decided:**

- I joined to introduce a shared occupancy counter capable of processing simultaneous entry and exit events.
- Used capacity reservation to prevent multiple vehicles from being admitted when only one parking space remains.
- I and my team introduced payment arbitration to prevent a single payment confirmation from authorizing two exits.
- I worked together to add numerical debug signals to make FSM states easier to observe during simulation.

**Why I structured it this way:**

Unlike the previous parking system, this project required multiple FSMs to operate concurrently while sharing common resources.

Using the original `if...elsif` counter structure would prevent multiple counting events from being processed during the same clock cycle. Using independent conditional statements and an intermediate variable allowed the controller to calculate the combined effect of all entry and exit events.

Capacity reservation was introduced because correctly updating the counter alone would not prevent two vehicles from being admitted to the last available parking space.

**What I am not sure about:**

- Whether fixed gate priority is the most efficient approach under continuous traffic.
- How the controller would behave with noisy or faulty physical sensors.
- How to handle vehicles that abandon the payment process.
- Whether the implementation would meet timing and resource requirements on a physical FPGA.
- Whether all possible vehicle reversal scenarios are handled correctly.

**What the simulation or hardware told me I was wrong about:**

Initially, I expected all internal signals, including the FSM states, to be visible automatically in the waveform viewer. However, the enumeration based state signals were missing.

I learned that waveform formats and visualization tools can affect which signals are available for inspection. Numerical debug signals provided an alternative way of observing FSM states.

I also initially added almost every signal under DUT, assuming that displaying more information would make verification easier. Instead, the waveform became cluttered and difficult to interpret.

I resolved this by selecting only the relevant signals for each test scenario while retaining the clock, reset and occupancy counter as common signals.

The custom testbench subsequently completed all its assertions successfully. Physical hardware verification has not yet been performed.

---

## Post-submission reflection

**What worked and why:**

The controller successfully handled the scenarios defined in the custom testbench, including simultaneous entries, full parking capacity, separate payment confirmations and simultaneous exits.

The shared counter worked because it processed all counting events rather than selecting only one event per clock cycle.

The capacity reservation mechanism prevented overbooking, while payment arbitration ensured that each exiting vehicle required a separate payment confirmation.

Using scenario-specific waveform views also made verification considerably easier.

**What I would change and why:**

If I were to implement this project again, I would:

- Establish a verification plan before writing the complete controller.
- Identify shared resources and potential race conditions during the initial design stage.
- Introduce round-robin arbitration instead of fixed gate priority.
- Include timeout mechanisms for abandoned transactions and faulty sensors.
- Add debug signals earlier in the development process.
- Create dedicated waveform configurations for individual test scenarios.
- Perform FPGA synthesis and physical hardware verification.

These improvements would make the system more reliable, maintainable and suitable for real-world operation.

**What assumption did I carry in from the previous exercise that I had to revise here:**

The previous exercise mainly focused on the behaviour of an individual FSM.

This exercise demonstrated that having several individually correct FSMs does not necessarily guarantee that the complete system behaves correctly.

When multiple FSMs share resources, their decisions must also be coordinated. Two entry gates, for example, could each independently determine that a parking space is available while attempting to reserve the same space.

I learned that system-level correctness requires more than component-level correctness.

**What part of this was my own contribution, and what did I learn from a teammate:**

My contribution included studying the system requirements, examining the implementation, running simulations, identifying waveform visualization problems, verifying individual test scenarios and documenting the results.

Through this process, I gained a better understanding of resource arbitration, state representation, concurrent events and systematic hardware verification.

Specific contributions and lessons from my teammate should be added separately based on our actual collaboration.

