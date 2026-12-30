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

## 6. Outputs

| Output | Width | Description |
|:---:|:---:|---|
| `conveyor_run` | 1 bit | Indicates the conveyor is running |
| `scanner_enable` | 1 bit | Enables the baggage scanner |
| `belt_a` | 1 bit | Activates sorting Belt A |
| `belt_b` | 1 bit | Activates sorting Belt B |
| `complete` | 1 bit | Indicates completion of the sorting process |

### LED Representation

| LED | Output | Indication |
|:---:|:---:|---|
| LED 0 | `conveyor_run` | Conveyor running |
| LED 1 | `scanner_enable` | Scanner active |
| LED 2 | `belt_a` | Sorting to Belt A |
| LED 3 | `belt_b` | Sorting to Belt B |
| LED 4 | `complete` | Process completed |

## 7. FSM States

The airport baggage handling controller consists of eight states.

| State | Binary Encoding | Description |
|---|:---:|---|
| IDLE | `000` | Waits for incoming baggage |
| DETECT | `001` | Registers that baggage is detected |
| CONVEY | `010` | Runs the conveyor until movement is completed |
| SCAN | `011` | Scans the baggage and waits for completion |
| CLASSIFY | `100` | Checks the baggage destination |
| SORT_A | `101` | Sorts the baggage to Belt A |
| SORT_B | `110` | Sorts the baggage to Belt B |
| COMPLETE | `111` | Indicates completion of the sorting process |

## 8. FSM Transition Logic

- **IDLE:** Waits for `baggage_detect = 1`, then moves to DETECT.
- **DETECT:** Registers the detected baggage and moves to CONVEY on the next clock.
- **CONVEY:** Runs the conveyor and moves to SCAN when `conveyor_done = 1`.
- **SCAN:** Enables the scanner and moves to CLASSIFY when `scan_done = 1`.
- **CLASSIFY:** Checks `destination` and moves to SORT_A if it is 0, or SORT_B if it is 1.
- **SORT_A:** Activates Belt A and moves to COMPLETE.
- **SORT_B:** Activates Belt B and moves to COMPLETE.
- **COMPLETE:** Indicates successful sorting and returns to IDLE.

## 9. FSM State Diagram
The following diagram represents the state transitions of the Smart Library FSM.

<img width="1213" height="1600" alt="WhatsApp Image 2026-12-30 at 11 25 37 PM" src="https://github.com/user-attachments/assets/6e1fa422-5673-47ff-b62c-2265ef04f5e5" />
