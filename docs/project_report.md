# Project Report: FPGA-Based Traffic Light Controller

**Course/Domain:** VLSI Design & Digital System Design  
**Target Platform:** Xilinx Artix-7 FPGA (Digilent Basys 3)  
**Language:** Verilog HDL (IEEE 1364-2001)  

---

## 1. Project Explanation

### What is an FPGA-Based Traffic Light Controller?
A **Traffic Light Controller (TLC)** is a digital system that controls the traffic lights at an intersection. By using an Field Programmable Gate Array (FPGA) to implement this controller, we can program the hardware logic directly to control the lights based on set time limits, pedestrian requests, and emergency overrides. FPGAs provide real-time, deterministic execution, making them ideal for safety-critical automation systems like traffic control.

### Simple Explanation
Imagine a system that automatically changes traffic lights from Green to Yellow to Red, allowing cars to pass safely from one side and then the other. If a pedestrian wants to cross, they press a button, and the system safely stops all cars (all lights turn Red) to let them cross. If an emergency vehicle (like an ambulance or fire truck) arrives, a switch is activated, and all traffic lights turn Red immediately to let the emergency vehicle pass.

### Technical Explanation
The controller is designed as an **FSM-based (Finite State Machine)** synchronous digital system. It divides a high-frequency system clock (100 MHz) to a 1 Hz timebase. A counter tracks the seconds elapsed in each state. Transitions between states depend on timer thresholds and asynchronous/synchronous interrupts:
1. **Pedestrian Input (`ped_request`)**: Handled as an asynchronous edge, latched by a flip-flop, and serviced at the end of the current green-yellow phase to prevent sudden stoppages.
2. **Emergency Override (`emergency_trigger`)**: Handled as a high-priority interrupt that bypasses the timer and immediately forces all lanes to Red, ensuring maximum safety.

### System Workflow
```
[100 MHz clock] ──> [Clock Divider] ──> [1 Hz Clock (clk_slow)]
                                                  │
                                                  ▼
[ped_request] ─────> [Request Latch] ───> [FSM Controller] <─── [emergency_trigger]
                                                  │
                                                  ▼
                                       [State Transition Logic]
                                                  │
                                                  ▼
                                        [Output Light Logic]
                                                  │
                                                  ▼
                                      [NS / EW / Pedestrian LEDs]
```

---

## 2. Industry Relevance

In industrial applications, concepts demonstrated in this project are used in:
- **Smart Cities**: Adaptive traffic signal control, transit priority systems.
- **Embedded Controllers**: Power grid automation, automotive control units, avionics.
- **Industrial Automation**: PLCs, conveyor belt controls, packaging systems, assembly line schedulers.
- **Critical Control Systems**: High-reliability systems where microcontrollers are too slow or prone to software crashes. FPGAs run on dedicated physical gates, making them immune to software loops and operating system hangs.

### Business and Technical Value
- **Deterministic Latency**: Guarantees sub-nanosecond response time for emergency overrides.
- **Hardware-Level Reliability**: Bypasses the vulnerabilities of OS crashes and microcode hangs.
- **Configurable Scalability**: Can easily scale from a simple two-road junction to a complex 8-phase crossing without changing the hardware board.

---

## 3. Tech Stack Options Comparison

| Feature | Option A (Simulation Focus) | Option B (Standard Hardware) | Option C (Advanced Smart City) |
| :--- | :--- | :--- | :--- |
| **HDL Language** | Verilog | Verilog / SystemVerilog | Verilog / SystemVerilog |
| **EDA Tools** | ModelSim / EDA Playground | Xilinx Vivado | Xilinx Vivado |
| **Hardware Required** | No (Virtual Simulator Only) | Yes (Xilinx Basys 3 / Nexys A7) | Yes (FPGA + Pedestrian Switches) |
| **Complexity** | Low (Beginner Friendly) | Medium (Recommended) | High (Advanced) |
| **Output** | Waveform simulation plots | Onboard LED blink sequence | Adaptive sensor timing, overrides |

**Recommendation:** **Option B** is highly recommended for students. It balances theoretical design with practical hands-on FPGA mapping. If you do not have hardware, you can complete Option B using Vivado's built-in simulation tool (XSim), which acts as a powerful virtual verification platform.

---

## 4. Digital Design Concepts Used

1. **FPGA (Field Programmable Gate Array)**: A semiconductor device containing programmable logic blocks (CLBs) and routing matrices that can be configured to implement any digital circuit.
2. **Verilog HDL**: A hardware description language used to model electronic systems. We use structural and behavioral modeling.
3. **Finite State Machine (FSM)**: A mathematical model of computation that transitions between a finite number of states based on inputs.
4. **Clock Divider**: A sequential circuit that divides the input clock frequency down to a human-readable pace (1 Hz) by counting clock pulses.
5. **Sequential Logic**: Circuits whose output depends on both current inputs and past states (implemented using clock-edge triggered Flip-Flops).
6. **Combinational Logic**: Circuits whose output depends solely on the current inputs (logic gates without storage elements, e.g., output light encoding).
7. **Active-High Reset**: Forces the system back to a known initial state (`S_NS_GREEN`) to prevent unpredictable startup behavior.
8. **Testbench**: A non-synthesizable Verilog module used to generate clock signals, stimulate inputs, and verify the outputs of the Design Under Test (DUT).

---

## 5. System Architecture & Pin Mapping

### Text-Based Block Diagram
```
                    +------------------------------------+
                    |         traffic_light_top          |
                    |                                    |
  clk (100MHz) ---->|  +---------------+                 |
  rst (SW0) -------->|  |  clk_divider  |                 |
                    |  |               |                 |
                    |  |  clk_slow ----+--+              |
                    |  +---------------+  |              |
                    |                     v              |
                    |               +---------------+    |
  ped_request ------>|               |  traffic_fsm  |    |----> ns_lights [2:0] (LED0-2)
  (BTNC)            |               |               |    |----> ew_lights [2:0] (LED3-5)
  emergency_trig --->|               |               |    |----> ped_lights [1:0] (LED6-7)
  (SW1)             |               +---------------+    |----> current_state [2:0] (LED8-10)
                    |                                    |
                    +------------------------------------+
```

### Pin Configuration Table (Basys 3)
- `clk` -> `W5` (100 MHz clock source)
- `rst` -> `V17` (SW0 slide switch)
- `emergency_trigger` -> `V16` (SW1 slide switch)
- `ped_request` -> `U18` (Center push button)
- `ns_lights[2:0]` -> `U19` (Red), `E19` (Yellow), `U16` (Green)
- `ew_lights[2:0]` -> `U15` (Red), `W18` (Yellow), `V19` (Green)
- `ped_lights[1:0]` -> `V14` (Red / Don't Walk), `U14` (Green / Walk)
- `current_state[2:0]` -> `W3` (MSB), `V3`, `V13` (LSB)

---

## 6. Finite State Machine (FSM) Design

The FSM transitions through six distinct states to coordinate traffic:

```
               +--------------------------------------+
               |                                      | (emergency_trigger = 1)
               v                                      |
         +-----------+                                |
         | EMERGENCY | <------------------------------+
         +-----------+
               | (emergency_trigger = 0)
               v
  +====> [S0: NS_GREEN] ──(timer_expired)──> [S1: NS_YELLOW]
  |                                                │
  |                                                │ (timer_expired)
  |                                                ▼
  |                                          [S2: EW_GREEN] <----+ (If ped_request_latch = 0)
  |                                                │             |
  |                                                │ (timer_expired)
  |                                                ▼             |
  |                                          [S3: EW_YELLOW] ----+
  |                                                │
  |                                                │ (If ped_request_latch = 1)
  |                                                ▼
  +───────────────────────────────────────── [S4: PED_WALK]
```

### State Table & Outputs

| State Name | Binary Code | NS Lights (R-Y-G) | EW Lights (R-Y-G) | Pedestrian Lights (D_Walk-Walk) | Description | Next State (Normal) |
| :--- | :---: | :---: | :---: | :---: | :--- | :--- |
| `S_NS_GREEN` | `3'b000` | `3'b001` (Green) | `3'b100` (Red) | `2'b10` (Don't Walk) | North-South Flowing | `S_NS_YELLOW` |
| `S_NS_YELLOW`| `3'b001` | `3'b010` (Yellow)| `3'b100` (Red) | `2'b10` (Don't Walk) | North-South Stopping | `S_EW_GREEN` (or Ped Walk)|
| `S_EW_GREEN` | `3'b010` | `3'b100` (Red) | `3'b001` (Green) | `2'b10` (Don't Walk) | East-West Flowing | `S_EW_YELLOW` |
| `S_EW_YELLOW`| `3'b011` | `3'b100` (Red) | `3'b010` (Yellow)| `2'b10` (Don't Walk) | East-West Stopping | `S_NS_GREEN` (or Ped Walk)|
| `S_PED_WALK` | `3'b100` | `3'b100` (Red) | `3'b100` (Red) | `2'b01` (Walk) | Pedestrians Crossing | `S_NS_GREEN` |
| `S_EMERGENCY`| `3'b101` | `3'b100` (Red) | `3'b100` (Red) | `2'b10` (Don't Walk) | Emergency Override | `S_NS_GREEN` (on release)|

---

## 7. Verification and Simulation Steps

To run the simulation and inspect the design waveforms virtual proof:

### A. Simulating in ModelSim / QuestaSim
1. Open ModelSim and create a new project.
2. Add files: `clk_divider.v`, `traffic_light_controller.v`, `traffic_light_top.v`, and `tb_traffic_light_controller.v`.
3. Compile all files (`Compile -> Compile All`).
4. Start simulation: `vsim -voptargs="+acc" work.tb_traffic_light_controller`.
5. Add waveforms: Select all signals in the objects panel and right-click -> `Add Wave`.
6. Run simulation: Type `run -all` or `run 3us` in the console window.

### B. Simulating in Xilinx Vivado (XSim)
1. Open Vivado, create a project, and add all RTL files as **Design Sources**.
2. Add `tb_traffic_light_controller.v` as a **Simulation Source**.
3. Under the **Flow Navigator**, click **Run Simulation** -> **Run Behavioral Simulation**.
4. Right-click on the signals inside the wave window and set Radix to Binary (or Hexadecimal).
5. Zoom Fit to view the complete timing transitions (e.g. from 0 ns to 3000 ns).

### C. Simulating on EDA Playground (Zero-Installation Option)
1. Open [EDA Playground](https://www.edaplayground.com).
2. Set the testbench design option to **Verilog/SystemVerilog**.
3. Set the simulator compiler tool to **Icarus Verilog** or **Aldec Riviera-Pro**.
4. Check the box for **Open EPWave after run**.
5. Paste the testbench code on the left pane (`testbench.sv`) and all RTL modules on the right pane (`design.sv`).
6. Click **Run**. A new window will pop up showing the waveform diagram.

---

## 8. Waveform and Timing Diagram Analysis

When analyzing the simulation waveform:
- **At Reset (t = 0 to 40 ns)**: `ns_lights` should read `3'b001` (Green), `ew_lights` `3'b100` (Red), and `ped_lights` `2'b10` (Don't Walk).
- **At Normal Cycling**: Every slow clock tick (marked by `clk_slow` toggles), the state timers increment.
  - State transitions follow: `S_NS_GREEN` (0) -> `S_NS_YELLOW` (1) -> `S_EW_GREEN` (2) -> `S_EW_YELLOW` (3) -> `S_NS_GREEN` (0).
- **Pedestrian Crossing Event**:
  - When `ped_request` is pulsed, the internal signal `ped_request_latch` rises.
  - When the controller exits the yellow state (`S_NS_YELLOW` or `S_EW_YELLOW`), it transitions into `S_PED_WALK` (4) instead of proceeding directly to the opposite road's Green state.
  - In `S_PED_WALK`, `ped_lights` becomes `2'b01` (Walk / Green) and both lanes show Red (`3'b100`).
  - At the end of `SEC_PED_WALK` cycles, the latch resets, and the system transitions back to `S_NS_GREEN`.
- **Emergency Override Event**:
  - When `emergency_trigger` is high, the system immediately jumps to state `S_EMERGENCY` (5), forcing all traffic lights to Red.
  - When it falls back to low, the system transitions to `S_NS_GREEN` (0) and normal timing resumes.

---

## 9. FPGA Synthesis and Implementation (Xilinx Vivado)

1. **Create Project**: Open Vivado -> New Project -> Name it `FPGA_Traffic_Light_Controller` -> Select project type **RTL Project**.
2. **Add Files**: Import `clk_divider.v`, `traffic_light_controller.v`, and `traffic_light_top.v` as design sources.
3. **Add Constraints**: Import `basys3.xdc` as a constraint source.
4. **Select Board**: Search and select `xc7a35tcpg236-1` (Artix-7 Basys 3 board part).
5. **Run Synthesis**: Click **Run Synthesis** and wait for completion. Inspect the schematic diagrams.
6. **Run Implementation**: Click **Run Implementation**. Review the placement and physical routing reports. Check power and timing slack.
7. **Generate Bitstream**: Click **Generate Bitstream**. This creates the `traffic_light_top.bit` file.
8. **Program Board**: Connect Basys 3 via USB, open **Hardware Manager**, search for target devices, and click **Program Device** with the generated bitstream.
9. **Physical Verification**: Toggle `SW0` (reset), toggle `SW1` (emergency override), and press `BTNC` (pedestrian crossing button) to visually check the LED changes.

---

## 10. Interview Preparation (viva Q&A)

### Q1: Why do we use a clock divider? Why can't we run the FSM directly on the 100 MHz clock?
**Answer:** A 100 MHz system clock changes state every 10 ns. If the FSM directly uses this clock, the states will change too fast for the human eye or physical traffic systems to observe (changing green to yellow in microseconds). The clock divider slows the clock down to 1 Hz (1 second interval) to provide human-observable timings.

### Q2: What is the purpose of the SIM_SPEEDUP parameter?
**Answer:** In physical execution, traffic lights take 5 to 20 seconds to change state. If we simulate this timing directly on a 100 MHz simulator clock, the simulator has to run millions of cycles to advance 1 second of simulation time, leading to slow runs and massive logs. The `SIM_SPEEDUP` parameter reduces the clock division limit from 50,000,000 down to 4 during simulations, letting states change in microseconds so we can verify the entire behavior instantly.

### Q3: Why is it bad practice to use a divided clock output (clk_slow) as the clock source for another FSM?
**Answer:** Running clocks through logic generates "clock skew" because the clock routing paths on the FPGA are not optimized for layout-divided clocks. This can cause timing violations in larger designs. In industry, it is preferred to use the primary clock (100 MHz) with a **Clock Enable (CE)** pulse from the divider to drive the FSM. However, for smaller course designs, running the FSM off a divided clock is acceptable for simplicity.

### Q4: How does the system handle a pedestrian request when the traffic flow is currently Green?
**Answer:** The pedestrian request is latched immediately when the button is pressed (`ped_request_latch <= 1'b1`). The state machine does not interrupt the current green phase immediately (which would cause sudden, unsafe traffic stops). Instead, it lets the current green and yellow phases run, and then transitions to the `S_PED_WALK` state.

---

## 11. Conclusion

This FPGA-Based Traffic Light Controller showcases critical VLSI design disciplines, including Finite State Machine planning, synchronous reset handling, signal latching, high-priority asynchronous interrupts, and clock division. It demonstrates how hardcoded digital circuits are written to manage real-world systems, forming an excellent foundation for more advanced topics in hardware design and digital controllers.
