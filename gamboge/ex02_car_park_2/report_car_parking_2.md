Car Parking System Report — Lab 2 (Multi-Gate)
Authors: Group `gamboge` (`gamboge_faraday`, `gamboge_thevenin`, `gamboge_bohr`, `gamboge_planck`) Date: December 15, 2026

Objectives and Specification
The objective of this laboratory experience is to extend the single-gate parking controller of Lab 1 to a multi-gate system with four independent gates, a payment interface, and a shared capacity counter. The system manages vehicle entry and exit through two entry gates (Gin1, Gin2) and two exit gates (Gout1, Gout2), each with its own sensors and barrier, while enforcing a maximum capacity and displaying availability information.

Key Specifications & Constraints:

* Capacity: 7 parking spots, configurable through the generic `PARKING_CAPACITY`.
* Entry gates (x2) and exit gates (x2), each with two sensors (`sensor_A` before the barrier, `sensor_B` after) and one barrier output.
* Payment interface: `payment_request` (output, high while waiting for payment), `payment_done` (input, from the driver), `payment_accepted` (output, acknowledges the payment).
* Visual indicators: Green/Red LEDs for availability, 7-segment display showing the number of available spots (0–7).
* Asynchronous active-low reset (`nrst`), single clock (`clk`).

Block Diagram
To keep the design modular, we partitioned the system into a Control Unit (FSM) and a Datapath, joined by a top-level system. A draft of the design below.

* `Parking_Controller` (top level, in `carpark2gates.vhd`): Instantiates the FSM, provides the datapath (counter, display decoder, lights, `payment_accepted` combiner), and routes signals between the two.
* `FSM` (in `FSM.vhd`): Contains four independent state machines — one per gate — plus the state register process. Each gate operates in parallel with its own `inc`/`dec` pulse output and local payment signals.
* Datapath: Shared counter updated from the four `inc`/`dec` flags, 7-segment decoder, `Green_Light`/`Red_Light` comparators, and the OR combination of per-gate payment signals.

Components
FSM
Each entry gate uses a 4-state machine (`IDLE`, `CAR_DETECTED`, `CAR_ENTERING`, `CAR_ENTERED`) and each exit gate a 5-state machine (`IDLE`, `WAIT_PAYMENT`, `PAYMENT_OK`, `CAR_EXITING`, `CAR_EXITED`). The barrier is open from `CAR_DETECTED` onwards on entry and from `PAYMENT_OK` onwards on exit, so the gate is up before the car reaches sensor B. Reverse transitions are handled: the entry gate can roll back from `CAR_ENTERING` to `CAR_DETECTED` if the car backs up, and the exit gate can time out from `WAIT_PAYMENT` back to `IDLE` if the car leaves without paying. The `inc` and `dec` flags pulse for one clock cycle on the transition back to `IDLE`, which the datapath consumes to update the counter.

Datapath (Shared Counter & Display Logic)
Rather than giving each gate its own counter, we built a single 4-bit shared counter in the top level. The counter process handles simultaneous events with an explicit nested if-elsif chain, covering all combinations of entries and exits per cycle (±2, ±1, 0), which keeps the race-condition behavior deterministic.
The 7-segment display decoder is implemented as a VHDL function outside any clocked process, driven by a concurrent assignment: `display <= int_to_7seg(PARKING_CAPACITY - car_count)`. This shows the number of available spots and avoids a 1-cycle latency.
`Green_Light` and `Red_Light` are simple concurrent comparators against `car_count`. `payment_request` and `payment_accepted` are OR'd from per-gate internal signals (`payment_request_Gout1 or payment_request_Gout2`, same for `payment_accepted`), which prevents the multi-driver conflict that would otherwise appear on `std_logic`.

Results
Testbench
We ran all four testbench scenarios provided with the handout (basic entry/exit, sensor glitches and cross-gate attempts, simultaneous entries with a reverse, full-lot rejection with wrong-direction entry attempt). Each scenario reaches its final checks with zero assertion errors and zero warnings from the DUT. During testing we also corrected a few issues in the provided testbenches: `tb_case2/3/4` used placeholder entity and port names that did not match our design, `tb_case3` had a dangling `assert` with no condition, and all four files had the `payment_request` assertion written with an inverted condition (`= '0'` while the message said "should be high"). After these fixes the testbenches behave as described in the lab handout.

Waveforms of each scenario are shown below.

**Scenario 1** — basic entry, exit with payment, simultaneous entries, no-payment case.
![Case 1 waveform](case1.png)

**Scenario 2** — sensor glitch, cross-gate exit attempt, full-lot rejection.
![Case 2 waveform](case2.png)

**Scenario 3** — simultaneous entry, reverse at the barrier, sequential exits.
![Case 3 waveform](case3.png)

**Scenario 4** — wrong-direction entry attempt, alternating gates, full-lot detection.
![Case 4 waveform](case4.png)

Credits

* FSM for the four gates was developed collaboratively by Group `gamboge`. The split of control and datapath was inspired by the Lab 1 structure, extended to handle four parallel gates.
* The datapath (counter, display decoder, indicators) and the FSM barrier-timing fix were added on top of the FSM module during integration.