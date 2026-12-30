# FSM-Based-Airport-baggage-handling
Verilog HDL implementation of an FSM-based airport baggage handling and sorting controller using Vivado and Spartan-7 FPGA.
## 1. Project Overview

This project implements an FSM-Based Airport Baggage Handling and Sorting Controller using Verilog HDL and a Finite State Machine (FSM).

The system manages conveyor movement, baggage scanning and sorting by detecting incoming baggage and identifying its destination.

It supports baggage detection, conveyor control, scanner control, sorting to Belt A or Belt B and indication of process completion.

The design is simulated using Xilinx Vivado and implemented on the RealDigital Boolean FPGA Development Board, which is based on a Spartan-7 FPGA.

<img width="1600" height="1158" alt="WhatsApp Image 2026-12-30 at 11 19 17 PM" src="https://github.com/user-attachments/assets/6993064c-1dc8-4882-b080-da51724093cf" />

## 2. Problem Statement

Design an FSM-based airport baggage handling and sorting controller that:

- Detects incoming baggage.

- Controls conveyor movement until the baggage reaches the scanner.

- Enables the scanner and waits for scanning to complete.

- Identifies the destination through a 1-bit input (0 for Belt A, 1 for Belt B).

- Activates the corresponding sorting belt.

- Indicates completion of the sorting process.

- Returns to the IDLE state after each operation and on reset.

## 3. Features
- Airport baggage handling and sorting system.
- FSM-based control mechanism.
- Eight operating states with 3-bit binary encoding.
- Automatic conveyor and scanner control.
- 1-bit destination selection for sorting to Belt A or Belt B.
- Independent output timers to keep each LED visibly ON.
- Process completion indication.
- Asynchronous reset functionality.
- FPGA implementation and hardware demonstration.

## 4. Tools and Hardware Used
Software:

- Verilog HDL

- AMD/Xilinx Vivado Design Suite 2025.2

Hardware:

- RealDigital Boolean FPGA Development Board

- AMD/Xilinx Spartan-7 FPGA (XC7S50)

- On-board 100 MHz clock

- Slide switches, push buttons and LEDs

## 5. Inputs

| Input | Width | Description |
|:---:|:---:|---|
| `clk` | 1 bit | Clock signal |
| `rst` | 1 bit | Active-high reset signal |
| `baggage_detect` | 1 bit | Indicates incoming baggage |
| `conveyor_done` | 1 bit | Indicates completion of conveyor movement |
| `scan_done` | 1 bit | Indicates completion of baggage scanning |
| `destination` | 1 bit | Selects destination (0 = Belt A, 1 = Belt B) |

### Destination Selection

| Destination | Binary Input |
|---|:---:|
| Destination A (Belt A) | `0` |
| Destination B (Belt B) | `1` |
