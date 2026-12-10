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

The design is organized into functional modules for timekeeping, keypad input processing, control, display, and alarm generation.

### RTL Architecture Block Diagram

<img width="3606" height="2206" alt="digital_alarm_clock_rtl_architecture" src="https://github.com/user-attachments/assets/5c34f539-cb28-437c-8fd1-1ad175898958" />

## 4. RTL Module Description

The design is implemented using the following Verilog RTL modules:

| Module Name | Description |
|---|---|
| `alarm_clk_rtl` | Top-level module that integrates the complete alarm clock design. |
| `alarm_clock_core` | Contains the main alarm clock functionality and connects the internal modules. |
| `time_generator` | Generates the one-second timing pulse from the input clock. |
| `counter` | Maintains and updates the current time. |
| `time_to_bcd` | Converts the time count into BCD digits for display. |
| `aclk_keyreg` | Stores and shifts the digits entered through the keypad. |
| `aclk_areg` | Stores the configured alarm time. |
| `aclk_controller` | Controls the operating sequence using a finite state machine (FSM). |
| `aclk_lcd_display` | Selects and organizes the time or alarm digits for display. |
| `aclk_lcd_driver` | Converts display digits into ASCII-compatible character outputs. |
| `key_synchronizer` | Synchronizes asynchronous keypad inputs with the system clock. |
| `key_debouncer` | Filters unwanted transitions caused by mechanical key bouncing. |
| `key_event_generator` | Generates a one-cycle event when a valid key press is detected. |


## 5. Design Specifications

| Parameter | Specification |
|---|---|
| Design Type | Digital Alarm Clock |
| HDL | Verilog |
| Design Approach | RTL Design |
| Input Clock Frequency | 256 Hz |
| Reset | Asynchronous, Active-High |
| Time Format | 24-hour format |
| Time Resolution | 1 second |
| Keypad Input | 4-bit BCD |
| Display Output | 8-bit ASCII-compatible data |
| Simulation Tool | Icarus Verilog |
| Waveform Viewer | GTKWave |
| Synthesis Tool | Intel Quartus Prime Lite 25.1 |
| Target FPGA Family | Intel MAX 10 |
| Target Device | 10M04DCU324I7G |

## 6. Verification and Simulation

The design was verified using Icarus Verilog and GTKWave.

### Testbench Verification

- Developed individual testbenches for the RTL modules.
- Verified FSM operation and keypad input handling.
- Tested keypad synchronization, debouncing, and key-event generation.
- Verified alarm-time entry and current-time setting.
- Tested alarm activation by comparing the current time with the stored alarm time.
- Performed integration-level simulation of the complete alarm clock design.

### Simulation Results

- 13 testbench simulations compiled and completed successfully.
- Self-checking testbenches reported passing results for their defined test cases.
- Waveforms were inspected using GTKWave to observe internal signals and verify expected behavior.

## 7. Synthesis and FPGA Resource Utilization

The RTL design was synthesized and fitted using Intel Quartus Prime Lite 25.1, targeting the MAX 10 FPGA device `10M04DCU324I7G`.

### Resource Utilization

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Logic Elements | 303 | 4,032 | 8% |
| Registers | 103 | — | — |
| I/O Pins | 41 | 246 | 17% |
| Memory Bits | 0 | 193,536 | 0% |
| Embedded Multipliers | 0 | 40 | 0% |
| PLLs | 0 | 2 | 0% |

### Compilation Status

## 8. Static Timing Analysis (STA)

Static Timing Analysis was performed using the Quartus Prime Lite Timing Analyzer.

### Timing Constraint

- Clock period: 200 ns
- Clock frequency: 5 MHz
- Timing analysis performed using a custom SDC constraint.

### Timing Results

| Parameter | Result |
|---|---:|
| Setup Timing Paths | 1 |
| Setup Violations | 0 |
| Worst-Case Setup Slack | 196.509 ns |
| Hold Analysis | Completed |

### Notes

- No setup violations were reported for the analyzed path.
- Hold analysis was also performed.
- Input and output delay constraints were not configured.
- A clock uncertainty warning remained during timing analysis.

**Important:** The 5 MHz clock was used as an experimental STA constraint. The RTL timekeeping and keypad debouncer parameters remain configured for the original 256 Hz clock. Therefore, this analysis does not establish functional operation at 5 MHz or constitute complete timing sign-off.
- Analysis and Synthesis: Successful
- Fitter: Successful

The design was successfully mapped to the selected MAX 10 device. The reported resource utilization is based on the Quartus Fitter results.

## 9. How to Run Simulation

### Prerequisites

Install the following tools:

- Icarus Verilog
- GTKWave
- Visual Studio Code (optional)

### Compile and Run a Testbench

Open PowerShell in the project root directory and use the following commands:

```powershell
iverilog -g2012 -Wall -s alarm_clk_rtl_tb -o sim/alarm_clk_rtl_tb.out rtl/*.v tb/alarm_clk_rtl_tb.v

vvp sim/alarm_clk_rtl_tb.out
```

### View Waveforms

If the testbench generates a VCD waveform file, open it using:

```powershell
gtkwave waveform.vcd
```

The waveform filename and location should match the `$dumpfile` setting in the testbench.

## 10. Limitations and Future Improvements

### Current Limitations

- The design has been verified through simulation but has not yet been tested on a physical FPGA board.
- Pin assignments and FPGA programming have not been completed.
- The 5 MHz timing analysis was experimental; the functional RTL configuration remains based on a 256 Hz clock.
- Input and output timing constraints are not yet fully defined.

### Future Improvements

- Complete timing constraints and perform comprehensive timing analysis.
- Assign FPGA pins and generate the programming file.
- Implement and test the design on a physical MAX 10 FPGA board.
- Explore additional display and alarm-control features.

## 11. Author

**Areeb Ahmad**

M.Tech – Control and Instrumentation

**Technical Interests:**
- RTL Design and VLSI
- Artificial Intelligence and Machine Learning
- Computer Vision and Deep Learning

**GitHub:** [Areeb9451](https://github.com/Areeb9451)
