# Digital Alarm Clock – Verilog RTL Design

## 1. Project Overview

This project implements a **Digital Alarm Clock using Verilog HDL**, with a modular RTL architecture.

The design supports real-time clock operation, alarm-time configuration, keypad-based time entry, and alarm activation when the current time matches the configured alarm time.

The project follows a simulation-first design and verification approach using **Icarus Verilog** and **GTKWave**. The RTL design was subsequently synthesized and fitted using **Intel Quartus Prime Lite Edition 25.1** for a MAX 10 FPGA target.

The project focuses on modular RTL design, finite-state machine (FSM) implementation, synchronous digital logic, input synchronization, debouncing, simulation-based verification, and FPGA synthesis analysis.

## 2. Features

- **Digital timekeeping:** Maintains the current time using a clock-divider-based time generator and counter.
- **Alarm configuration:** Allows the user to configure an alarm time through keypad input.
- **Current-time configuration:** Supports setting the current time through the keypad.
- **Alarm detection:** Compares the current time with the configured alarm time and activates the alarm output on a match.
- **Keypad input processing:** Uses synchronizer, debouncer, and event-generation modules to process keypad inputs.
- **LCD-compatible output:** Generates ASCII character codes for displaying numerical digits.
- **LED display support:** Includes a separate display driver for LED-based digit output.
- **Fast-watch mode:** Provides an accelerated timekeeping mode for simulation and testing.
- **Modular architecture:** Separates time generation, counting, input processing, control logic, registers, and display functions into individual RTL modules.


## 3. System Architecture

The Digital Alarm Clock is designed using a modular RTL architecture. The major functional blocks are:

- **Time Generation:** Generates the one-second timing pulse from the input clock.
- **Counter:** Maintains the current time.
- **Keypad Input Processing:** Synchronizes, debounces, and detects keypad input events.
- **Key Register:** Stores keypad digits during time entry.
- **Alarm Register:** Stores the configured alarm time.
- **Controller:** Controls the operating modes and coordinates time-setting and alarm-setting operations using an FSM.
- **Display Logic:** Converts time data into display-compatible outputs.
- **Alarm Logic:** Detects when the current time matches the configured alarm time.


### Block Diagram

```text
                 CLOCK INPUT
                      |
                      v
                TIME GENERATOR
                      |
                      v
                    COUNTER
                      |
                      v
                CURRENT TIME
                      |
             +--------+--------+
             |                 |
             v                 v
        CONTROLLER        ALARM COMPARISON
             |                 |
       +-----+------+          v
       |            |      SOUND ALARM
       v            v
  KEY REGISTER  ALARM REGISTER
       ^
       |
  KEYPAD INPUT
       |
  SYNCHRONIZER
       |
   DEBOUNCER
       |
 KEY EVENT GENERATOR

        DISPLAY LOGIC
             |
        LCD / LED OUTPUT
```

## 4. RTL Module Description

<img width="3606" height="2206" alt="digital_alarm_clock_rtl_architecture" src="https://github.com/user-attachments/assets/5c34f539-cb28-437c-8fd1-1ad175898958" />


