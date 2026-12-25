# Car Park 2 – Multi-Gate Parking Controller

**Authors:** Group `henna` (`henna_bode`, `henna_cauchy`, `henna_faraday`, `henna_kirchhoff`)
**Date:** December 2026

## Objectives and specification

The goal of this lab is to design and verify in VHDL a controller for a parking lot with
**two entry gates** (Gin1, Gin2), **two exit gates** (Gout1, Gout2), a shared payment
terminal, a car counter and visual indicators.

* **Capacity:** 7 cars (generic `PARKING_CAPACITY`).
* **Sensors:** every gate has sensor A (before the barrier) and sensor B (after the barrier).
* **Entry:** a car is let in only if the parking is not full.
* **Exit:** a car must pay before the barrier opens (`payment_request` → `payment_done` → `payment_accepted`).
* **Outputs:** one barrier per gate, a 7-segment display with the number of **free** spots,
  green light (spots available) and red light (full).
* **Clock / reset:** 100 MHz clock, active-low asynchronous reset `nrst`.

## Architecture

The design (`src/carpark2gates.vhd`, entity `Parking_Controller`) is made of:

| Block | Process | Description |
|---|---|---|
| State register | `stateregister` | Clocked process: updates the state of the 4 FSMs and stores the sensor values (`*_prev`). Asynchronous reset to `IDLE`. |
| Entry FSMs | `gin1`, `gin2` | One combinational FSM per entry gate. Drives the barrier and a 1-clock `inc_GinX` flag when a car has entered. |
| Exit FSMs | `gout1`, `gout2` | One combinational FSM per exit gate. Drives the barrier, its own `payment_request_GoutX` / `payment_accepted_GoutX`, and a 1-clock `dec_GoutX` flag when a car has left. |
| Car counter | `countermgt` | Clocked process: adds all `inc` flags and subtracts all `dec` flags in the same clock cycle. |
| Outputs | `display_decoder` + concurrent assignments | 7-segment decoder for `PARKING_CAPACITY - car_count`, green/red lights, OR of the payment signals of the two exits. |

The four gates are independent: each FSM has its own state signal, barrier output and
increment/decrement flag, so cars can use different gates at the same time.

## State machines

### Entry gate (Gin1, Gin2)

![Entry gate FSM](journals/img/lab2_entry_fsm.drawio.png)

| From | Condition | To | Output |
|---|---|---|---|
| IDLE | `sensor_A = '1'` and `car_count < CAPACITY` | CAR_DETECTED | barrier = 0 in IDLE |
| CAR_DETECTED | `sensor_B = '1'` | CAR_ENTERING | barrier = 1 |
| CAR_DETECTED | `sensor_A = '0'` (car left) | IDLE | |
| CAR_ENTERING | `sensor_A = '0'` and `sensor_B = '1'` | CAR_ENTERED | barrier = 1 |
| CAR_ENTERING | `sensor_A = '1'` and `sensor_B = '0'` (reversing) | CAR_DETECTED | |
| CAR_ENTERED | `sensor_B = '0'` | IDLE | barrier = 1, `inc = 1` for one clock |

### Exit gate (Gout1, Gout2)

![Exit gate FSM](journals/img/lab2_exit_fsm.drawio.png)

The implemented exit FSM differs from the diagram above in two transitions (see design choices 3 and 4):

| From | Condition | To | Output |
|---|---|---|---|
| IDLE | `sensor_A = '1'` and `car_count > 0` | WAIT_PAYMENT | barrier = 0 in IDLE |
| WAIT_PAYMENT | `payment_done = '1'` | PAYMENT_OK | `payment_request = 1` |
| WAIT_PAYMENT | `sensor_A = '0'` (car left without paying) | **IDLE** (diagram: stay) | |
| PAYMENT_OK | `sensor_B = '1'` | CAR_EXITING | `payment_accepted = 1`, barrier = 1 |
| CAR_EXITING | `sensor_A = '0'` and `sensor_B = '1'` | CAR_EXITED | barrier = 1 |
| CAR_EXITING | `sensor_A = '1'` and `sensor_B = '0'` (reversing) | **PAYMENT_OK** (added) | |
| CAR_EXITED | `sensor_B = '0'` | IDLE | barrier = 1, `dec = 1` for one clock |

## Design choices

1. **The barrier opens in CAR_DETECTED (entry) and PAYMENT_OK (exit).**
   In the handout the barrier opens only in CAR_ENTERING / CAR_EXITING, which are reached
   when sensor B becomes active. Sensor B is *after* the barrier, so the car could never
   reach it with the barrier closed. The provided testbenches also check `barrier = '1'`
   while only sensor A is active.

2. **The counter applies all four flags in the same clock cycle.**
   The handout's counter is an `if / elsif` chain, so only one flag is applied per clock.
   If two cars finish entering at the same time (Gin1 and Gin2), one of them is lost.
   Our counter adds `inc_Gin1 + inc_Gin2 - dec_Gout1 - dec_Gout2` in one step and
   clamps the result to `0 .. PARKING_CAPACITY`. Test cases 1 and 3 have two
   simultaneous entries and the count goes up by 2 (2→4 and 0→2).

3. **WAIT_PAYMENT returns to IDLE if the car leaves without paying.**
   `payment_done` is one signal shared by both exits. If a gate stayed in WAIT_PAYMENT
   with no car in front of it, the next payment made at the *other* exit would open this
   barrier too. Test case 4 has a short glitch on `sensor_front_gout2`: with this choice the
   gate returns to IDLE and the barrier never opens.

4. **CAR_EXITING returns to PAYMENT_OK if the car reverses.**
   Not in the handout; it mirrors the reversing transition of the entry gate. The car
   has already paid, so it does not have to pay again.

5. **Separate payment signals per exit, combined with OR.**
   Both exit FSMs need to drive `payment_request` and `payment_accepted`. Assigning the
   same output from two processes would create multiple drivers, so each FSM drives
   `payment_request_GoutX` / `payment_accepted_GoutX` and the outputs are their OR.

6. **The 7-segment decoder is a process instead of a function.**
   Same segment codes as the handout's `int_to_7seg` table (`abcdefg`, active low), written
   as a `case` in a process so that no declaration had to be added to the architecture's
   declarative part.

## Assumptions

* Sensors are active long enough to be sampled by the 100 MHz clock (several clock cycles).
* A car always passes sensor A before sensor B when entering or exiting.
* There is one payment terminal for both exits, and `payment_done` is a pulse given while a car is waiting.
* The parking starts empty after reset.

## Results

All four testbenches (`tb/parking_tb_case1..4.vhd`) were connected to the design and run
with GHDL. All four run to the end with **no assertion errors or warnings**.

| Case | Scenario | `car_count` over time |
|---|---|---|
| 1 | Sequential entries, normal exit, simultaneous entries, exits via Gout2, exit without payment | 0 1 2 3 2 **4** 5 4 3 |
| 2 | Car backs away, wrong-direction sensor, fill the parking, car refused when full | 0 1 2 1 2 3 4 5 6 7 |
| 3 | Simultaneous entries, reversing car, two exits, fill the parking | 0 **2** 1 0 1 2 3 4 5 6 7 |
| 4 | Sensor glitch at an exit, full, exits, full again, car refused | 0 1 2 3 4 5 6 7 6 5 6 7 |

Testbench changes: DUT instantiated as `work.Parking_Controller(Behavioral)` with the real
port names; `payment_request` is an output of the design, so it is checked with
`assert payment_request = '1'` instead of being driven by the testbench; a stray `assert`
without condition removed in case 3; a final `wait;` added so the stimulus does not restart.

### Waveforms

![Test case 1](sim/case1.png)
![Test case 2](sim/case2.png)
![Test case 3](sim/case3.png)
![Test case 4](sim/case4.png)

## Known limitations and possible improvements

* **Last free spot, two cars at once:** with one spot left, two cars arriving at Gin1 and
  Gin2 in the same moment both see `car_count < CAPACITY` and both barriers open. The counter
  is clamped at 7, but physically 8 cars are inside. Fix: an entry gate that is busy with a car
  "reserves" a spot (count busy gates in the capacity check, with a priority between Gin1 and Gin2).
* **Shared `payment_done`:** if cars wait at both exits at the same time, one payment opens
  both. A real system needs one payment signal per exit (or a payment tied to a gate).
* **No debouncing:** a sensor glitch can start a gate cycle (it returns to IDLE when the
  sensor drops). A debouncer (input stable for N clock cycles) would filter it.
* **Stuck sensor:** a sensor stuck at '1' keeps a gate busy forever. A timeout counter per
  state could detect it and raise an alarm.
* **Asynchronous inputs:** the sensors are read directly by the FSMs; a two-flip-flop
  synchronizer on each input would protect against metastability on real hardware.
* **Scaling:** more gates → `for generate` of a gate FSM component and an adder for the
  flags; more spots → wider counter and a multi-digit display.
