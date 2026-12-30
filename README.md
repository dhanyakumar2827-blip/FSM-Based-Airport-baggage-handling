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
The following diagram represents the state transitions of the Airport Baggage Handling FSM

<img width="1213" height="1600" alt="WhatsApp Image 2026-12-30 at 11 25 37 PM" src="https://github.com/user-attachments/assets/6e1fa422-5673-47ff-b62c-2265ef04f5e5" />

## 10. RTL Design Code

The design is implemented using Verilog HDL with separate sequential and combinational logic blocks.

The RTL implementation includes:

- State register and next-state logic.

- Asynchronous reset.

- Baggage detection and conveyor control.

- Scan completion verification.

- Destination-based sorting to Belt A or Belt B.
 
- Independent LED timers.

- Status output generation.

 Complete RTL Source Code:

```verilog
module baggage_controller(
    input clk,
    input rst,
    input baggage_detect,
    input conveyor_done,
    input scan_done,
    input destination,

    output reg conveyor_run,
    output reg scanner_enable,
    output reg belt_a,
    output reg belt_b,
    output reg complete
);

parameter IDLE     = 3'b000;
parameter DETECT   = 3'b001;
parameter CONVEY   = 3'b010;
parameter SCAN     = 3'b011;
parameter CLASSIFY = 3'b100;
parameter SORT_A   = 3'b101;
parameter SORT_B   = 3'b110;
parameter COMPLETE = 3'b111;

parameter LED_TIME = 100000000;

reg [2:0] state, next_state;

reg [26:0] timer_conveyor;
reg [26:0] timer_scanner;
reg [26:0] timer_a;
reg [26:0] timer_b;
reg [26:0] timer_complete;

reg conveyor_active;
reg scanner_active;
reg belt_a_active;
reg belt_b_active;
reg complete_active;

// State register
always @(posedge clk or posedge rst)
begin
    if (rst)
        state <= IDLE;
    else
        state <= next_state;
end

// Next state logic
always @(*)
begin
    next_state = state;

    case(state)

        IDLE:
            if (baggage_detect)
                next_state = DETECT;

        DETECT:
            next_state = CONVEY;

        CONVEY:
            if (conveyor_done)
                next_state = SCAN;

        SCAN:
            if (scan_done)
                next_state = CLASSIFY;

        CLASSIFY:
            if (destination == 0)
                next_state = SORT_A;
            else
                next_state = SORT_B;

        SORT_A:
            next_state = COMPLETE;

        SORT_B:
            next_state = COMPLETE;

        COMPLETE:
            next_state = IDLE;

        default:
            next_state = IDLE;

    endcase
end

// Independent LED timers and output logic
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        conveyor_run <= 0;
        scanner_enable <= 0;
        belt_a <= 0;
        belt_b <= 0;
        complete <= 0;

        conveyor_active <= 0;
        scanner_active <= 0;
        belt_a_active <= 0;
        belt_b_active <= 0;
        complete_active <= 0;

        timer_conveyor <= 0;
        timer_scanner <= 0;
        timer_a <= 0;
        timer_b <= 0;
        timer_complete <= 0;
    end
    else
    begin

        // Conveyor LED
        if (next_state == CONVEY && state != CONVEY)
        begin
            conveyor_active <= 1;
            timer_conveyor <= 0;
        end
        else if (conveyor_active)
        begin
            if (timer_conveyor < LED_TIME - 1)
                timer_conveyor <= timer_conveyor + 1;
            else
            begin
                conveyor_active <= 0;
                conveyor_run <= 0;
            end
        end

        // Scanner LED
        if (next_state == SCAN && state != SCAN)
        begin
            scanner_active <= 1;
            timer_scanner <= 0;
        end
        else if (scanner_active)
        begin
            if (timer_scanner < LED_TIME - 1)
                timer_scanner <= timer_scanner + 1;
            else
            begin
                scanner_active <= 0;
                scanner_enable <= 0;
            end
        end

        // Belt A LED
        if (next_state == SORT_A && state != SORT_A)
        begin
            belt_a_active <= 1;
            timer_a <= 0;
        end
        else if (belt_a_active)
        begin
            if (timer_a < LED_TIME - 1)
                timer_a <= timer_a + 1;
            else
            begin
                belt_a_active <= 0;
                belt_a <= 0;
            end
        end

        // Belt B LED
        if (next_state == SORT_B && state != SORT_B)
        begin
            belt_b_active <= 1;
            timer_b <= 0;
        end
        else if (belt_b_active)
        begin
            if (timer_b < LED_TIME - 1)
                timer_b <= timer_b + 1;
            else
            begin
                belt_b_active <= 0;
                belt_b <= 0;
            end
        end

        // Completion LED
        if (next_state == COMPLETE && state != COMPLETE)
        begin
            complete_active <= 1;
            timer_complete <= 0;
        end
        else if (complete_active)
        begin
            if (timer_complete < LED_TIME - 1)
                timer_complete <= timer_complete + 1;
            else
            begin
                complete_active <= 0;
                complete <= 0;
            end
        end

        conveyor_run <= conveyor_active ||
                        (next_state == CONVEY && state != CONVEY);

        scanner_enable <= scanner_active ||
                         (next_state == SCAN && state != SCAN);

        belt_a <= belt_a_active ||
                  (next_state == SORT_A && state != SORT_A);

        belt_b <= belt_b_active ||
                  (next_state == SORT_B && state != SORT_B);

        complete <= complete_active ||
                    (next_state == COMPLETE && state != COMPLETE);

    end
end

endmodule
```

## 11. Testbench Code

A Verilog testbench is developed to verify the functionality of the Airport Baggage Handling and Sorting FSM.

The testbench generates the clock signal, applies reset and provides baggage detection, conveyor completion, scan completion and destination inputs for both sorting belts.

Complete Testbench Source Code:

```verilog
`timescale 1ns/1ps

module tb_baggage_controller;

reg clk, rst;
reg baggage_detect;
reg conveyor_done;
reg scan_done;
reg destination;

wire conveyor_run;
wire scanner_enable;
wire belt_a;
wire belt_b;
wire complete;

baggage_controller #(
    .LED_TIME(10)
) uut (
    .clk(clk),
    .rst(rst),
    .baggage_detect(baggage_detect),
    .conveyor_done(conveyor_done),
    .scan_done(scan_done),
    .destination(destination),
    .conveyor_run(conveyor_run),
    .scanner_enable(scanner_enable),
    .belt_a(belt_a),
    .belt_b(belt_b),
    .complete(complete)
);

// Clock generation
always #5 clk = ~clk;

// Test stimulus
initial
begin
    clk = 0;
    rst = 1;

    baggage_detect = 0;
    conveyor_done = 0;
    scan_done = 0;
    destination = 0;

    #12;
    rst = 0;

    // Destination A
    $display("---- DESTINATION A ----");

    #10;
    baggage_detect = 1;

    #10;
    baggage_detect = 0;

    wait(conveyor_run == 1);
    $display("Conveyor LED ON");

    #20;
    conveyor_done = 1;

    #10;
    conveyor_done = 0;

    wait(scanner_enable == 1);
    $display("Scanner LED ON");

    #20;
    scan_done = 1;

    #10;
    scan_done = 0;

    wait(belt_a == 1);
    $display("BELT A LED ON");

    wait(complete == 1);
    $display("COMPLETE LED ON");

    #30;

    // Reset for Destination B
    rst = 1;
    #10;
    rst = 0;

    // Destination B
    $display("---- DESTINATION B ----");

    destination = 1;

    #10;
    baggage_detect = 1;

    #10;
    baggage_detect = 0;

    wait(conveyor_run == 1);
    $display("Conveyor LED ON");

    #20;
    conveyor_done = 1;

    #10;
    conveyor_done = 0;

    wait(scanner_enable == 1);
    $display("Scanner LED ON");

    #20;
    scan_done = 1;

    #10;
    scan_done = 0;

    wait(belt_b == 1);
    $display("BELT B LED ON");

    wait(complete == 1);
    $display("COMPLETE LED ON");

    #30;

    $display("---- SIMULATION COMPLETED ----");

    $finish;
end

// Monitor outputs and FSM state
initial
begin
    $monitor("Time=%0t | State=%b | Conveyor=%b | Scanner=%b | BeltA=%b | BeltB=%b | Complete=%b",
    $time, uut.state, conveyor_run, scanner_enable,
    belt_a, belt_b, complete);
end

endmodule
```

## 12. Simulation Results

Behavioural simulation is performed using Xilinx Vivado.

<img width="1600" height="581" alt="WhatsApp Image 2026-12-30 at 11 18 16 PM" src="https://github.com/user-attachments/assets/2d3dbcf2-9218-47ec-a772-8878e93f74b3" />

Simulation Results

- The following operations are verified:

- Destination B selection (destination = 1).

- Activation of the conveyor (conveyor_run = 1).

- Activation of the scanner (scanner_enable = 1).

- Successful sorting to Belt B (belt_b = 1, belt_a = 0).

- Process completion indication (complete = 1).

## 13. RTL Schematic View

The RTL schematic illustrates the hardware structure generated from the Verilog design and shows the internal logic connections.

<img width="1600" height="612" alt="WhatsApp Image 2026-12-30 at 11 18 01 PM" src="https://github.com/user-attachments/assets/b8c41582-9891-4d62-bc24-03faa6458cfa" />

## 14. I/O Ports Declaration

The following image shows the input and output port declarations of the Airport Baggage Handling and Sorting Controller design in Vivado.

<img width="1600" height="670" alt="WhatsApp Image 2026-12-31 at 12 53 55 AM" src="https://github.com/user-attachments/assets/3c069f1c-6cfd-4852-a48f-09dda93c51de" />


## 15. FPGA Pin Assignment

The FPGA pin assignments are defined using the XDC constraints file.

| Signal | FPGA Package Pin |
|---|---|
| `clk` | F14 |
| `rst` | J2 |
| `baggage_detect` | K1 |
| `conveyor_done` | K2 |
| `scan_done` | L1 |
| `destination` | M1 |
| `conveyor_run` | G1 |
| `scanner_enable` | G2 |
| `belt_a` | F1 |
| `belt_b` | F2 |
| `complete` | E1 |

**I/O Standard:** LVCMOS33

## 16. Design Timing Constraints

The design is analysed using Vivado Static Timing Analysis with a 100 MHz clock constraint.

The clock period is defined as 10 ns in the XDC file.

```tcl
create_clock -period 10.000 -name sys_clk [get_ports {clk}]
```

<img width="1226" height="282" alt="WhatsApp Image 2026-12-31 at 12 15 37 AM" src="https://github.com/user-attachments/assets/c1bde674-c753-4f5e-aec5-6ff3e6fdbfd4" />

## Timing Summary

| Parameter | Result |
|:--|--:|
| Worst Negative Slack (WNS) | +4.933 ns |
| Total Negative Slack (TNS) | 0.000 ns |
| Worst Hold Slack (WHS) | +0.171 ns |
| Total Hold Slack (THS) | 0.000 ns |
| Worst Pulse Width Slack (WPWS) | +4.500 ns |
| Number of Failing Endpoints | 0 |

**Timing Result:** All user-specified timing constraints are met. 

## 17. Power Summary

The Vivado Power Summary provides the estimated power analysis of the implemented FPGA design.

<img width="1183" height="647" alt="WhatsApp Image 2026-12-31 at 12 17 46 AM" src="https://github.com/user-attachments/assets/4bcf4d95-0d98-4acd-97ba-4674ad442a89" />

## 18. Resource Utilization

The resource utilisation report shows the FPGA hardware resources consumed by the Airport Baggage Handling and Sorting Controller design.

<img width="991" height="530" alt="WhatsApp Image 2026-12-31 at 12 19 23 AM" src="https://github.com/user-attachments/assets/3f1feec5-a8fb-44d0-a0bd-7ae475a2a45b" />

## 19. Project File Structure

The project is organised into separate folders for source code, simulation, constraints and implementation screenshots.

<img width="640" height="698" alt="WhatsApp Image 2026-12-31 at 12 20 17 AM" src="https://github.com/user-attachments/assets/5617d153-6e36-47ed-854e-5ab2935bab0b" />

### Repository Organisation

- `Source/` – Verilog RTL design.
- `Simulation/` – Testbench and waveform configuration.
- `Constraints/` – FPGA pin assignments and clock constraints.
- `Image/` – Project diagrams, simulation and implementation reports.
- `README.md` – Project documentation.

## 20. FPGA Implementation

The design is implemented on the RealDigital Boolean FPGA Development Board using Xilinx Vivado.

### Implementation Steps

1. RTL design creation.
2. Behavioural simulation.
3. Synthesis.
4. Pin assignment using the XDC constraints file.
5. Design implementation.
6. Bitstream generation.
7. FPGA programming and hardware verification.

## 21. FPGA Hardware Demonstration

The completed FSM-Based Airport Baggage Handling and Sorting Controller is demonstrated on the FPGA board using physical switches, a push button and LEDs.

The demonstration covers baggage detection, conveyor operation, scanning, sorting to Belt A or Belt B, process completion and system reset.

**FPGA Implementation Video:** https://drive.google.com/file/d/1wPh_IupW1hmGRXhG1W5I8tdkTKhXaMLG/view?usp=drive_link

## 22. Final Output

The FSM-Based Airport Baggage Handling and Sorting Controller demonstrates automatic baggage detection, conveyor control, scanning, destination-based sorting to Belt A or Belt B and process completion.

The design was simulated using Xilinx Vivado and implemented on the RealDigital Boolean Spartan-7 FPGA board.

## 23. Author

**Dhanya Kumar**  
Electronics and Communication Engineering  
Bannari Amman Institute of Technology

**LinkedIn:** [Dhanya Kumar](https://www.linkedin.com/in/dhanya-kumar-0b5b34381)



















