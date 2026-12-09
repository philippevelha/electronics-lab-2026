# Exercise 1: Car_Park_1

### Authors: Bonecher Samuele, Asha Rigada, Zontini Noah, Riana Florentina Mazilu Date: 2/12/2026

## Objectives and Specification

Design a Finite State Machine (FSM) that simulates a simple car parking access system
using sensors, password inputs, LEDs, and 7-segment displays.
All work will be done in simulation (no physical hardware).

The entity definition, FSM States, display states and simulation scenarios were defined and provided in the original exercise handout.

## State Diagram

![State Diagram](src/State_Parking.drawio.png)  

[Assumptions Explanation](src/assumptions_explanation.md)

## Components

The components were already defined, as the exercise asked to use exactly the specified entity definition.

```bash
    clk         : in  std_logic;
    reset_n     : in  std_logic;              -- active low, asynchronous
    front_sensor: in  std_logic;
    back_sensor : in  std_logic;
    password_1  : in  std_logic_vector(1 downto 0);
    password_2  : in  std_logic_vector(1 downto 0);
    GREEN_LED   : out std_logic;
    RED_LED     : out std_logic;
    HEX_1       : out std_logic_vector(6 downto 0); -- segments gfedcba
    HEX_2       : out std_logic_vector(6 downto 0) 
```

## Results

The results are uploaded to the github as `.vcd` files.

[test1](test1.vcd)  
[test2](test2.vcd)  
[test3](test3.vcd)  
[test4](test4.vcd)



