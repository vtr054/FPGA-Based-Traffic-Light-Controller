# FPGA-Based Traffic Light Controller

An industry-oriented VLSI project implementing a digital traffic light controller on an FPGA. The system is designed using modular Verilog HDL and verified via self-monitoring testbenches in Xilinx Vivado and ModelSim.

This project is tailored for digital design students and junior verification engineers as a portfolio piece showing proof of work in FSM designs, clock dividers, prioritized interrupts, physical constraint mapping, and synthesis workflows.

---

## 🚀 Project Overview & Problem Statement

Standard traffic junctions require real-time, high-reliability control circuits to manage traffic flows. While microcontrollers are flexible, they can suffer from software crashes, latch-ups, or operating system lags, which are unacceptable in safety-critical situations.

This project implements a hardware-level **Traffic Light Controller** on a field-programmable gate array (FPGA). Running directly on synchronous logic gates, the controller guarantees zero operating system overhead, deterministic latency, and instantaneous responses to emergency vehicle overrides and pedestrian requests.

---

## 🛠️ Key Digital Design & VLSI Concepts

- **Finite State Machine (FSM)**: Modeled as a Mealy/Moore FSM with 6 states to sequence traffic flows.
- **Clock Division**: Scaling down the onboard 100 MHz oscillator to a 1 Hz human-readable timebase.
- **Prioritized Interrupt Handling**: Synchronizing asynchronous triggers (`emergency_trigger` and `ped_request`) without causing sudden transitions that violate traffic safety.
- **Clock Speedup Parameterization**: Implementing a `SIM_SPEEDUP` parameter in Verilog to compress simulations from seconds into microseconds for rapid verification.
- **Physical Constraints Mapping**: Assigning internal design nets to physical FPGA board IO pins (LEDs, buttons, switches) using Xilinx Design Constraints (`.xdc`).

---

## 📂 Project Directory Structure

```
FPGA-Traffic-Light-Controller/
│
├── rtl/                        # Register-Transfer Level (RTL) Verilog sources
│   ├── clk_divider.v           # 100 MHz to 1 Hz Clock Divider module
│   ├── traffic_light_controller.v # Core FSM logic and timing counters
│   └── traffic_light_top.v     # Top-Level module connecting divider and FSM
│
├── tb/                         # Simulation Testbenches
│   └── tb_traffic_light_controller.v # Self-checking simulator stimulator
│
├── constraints/                # Physical IO Constraint files
│   └── basys3.xdc              # Digilent Basys 3 board mapping file
│
├── docs/                       # Project Documentation & Reports
│   └── project_report.md       # In-depth architectural report and Q&As
│
├── waveforms/                  # Saved waveform screenshots & VCD files
│   └── (Save your simulator waveforms here)
│
├── images/                     # Screenshots for GitHub documentation
│   └── (Save hardware test & simulation screenshots here)
│
├── reports/                    # Vivado Synthesis, Implementation, and Timing reports
│   └── (Export your Vivado report summaries here)
│
├── .gitignore                  # Git pattern exclusions for Vivado/ModelSim
└── README.md                   # Project Landing Page (This file)
```

---

## 📊 FSM Architecture & State Encoding

The controller operates as a 6-state Finite State Machine:

```
                  +-----------------------------------+
                  |                                   | (Emergency Active)
                  v                                   |
            +-----------+                             |
            | EMERGENCY | <───────────────────────────+
            +-----------+
                  │ (Emergency Deactivated)
                  ▼
  +====> [S0: NS_GREEN] ──(timer_expired)──> [S1: NS_YELLOW]
  │                                                │
  │                                                │ (timer_expired)
  │                                                ▼
  │                                          [S2: EW_GREEN] <────+ (If ped_request_latch = 0)
  │                                                │             │
  │                                                │ (timer_expired)
  │                                                ▼             │
  │                                          [S3: EW_YELLOW] ----+
  │                                                │
  │                                                │ (If ped_request_latch = 1)
  │                                                ▼
  +───────────────────────────────────────── [S4: PED_WALK]
```

### Outputs & Colors Representation

- **Traffic Lights**: 3-bit representation `[Red, Yellow, Green]`
  - `3'b100` = Red
  - `3'b010` = Yellow
  - `3'b001` = Green
- **Pedestrian Lights**: 2-bit representation `[Don't Walk (Red), Walk (Green)]`
  - `2'b10` = Don't Walk (Red)
  - `2'b01` = Walk (Green)

---

## 💻 Simulation & Waveform Verification

### Step-by-Step Run Guides

#### 1. Running in Xilinx Vivado (XSim)
1. Launch Vivado and create an RTL project.
2. Add files from the `rtl/` folder as design sources and the files from `tb/` as simulation sources.
3. Click **Run Simulation** -> **Run Behavioral Simulation**.
4. Set the simulation time range to `3 us` and click **Run**.
5. Use **Zoom Fit** to view all transitions.

#### 2. Running in ModelSim / QuestaSim
1. Create a project in ModelSim.
2. Add all `.v` files from `rtl/` and `tb/`.
3. Compile all files.
4. Run `vsim -voptargs="+acc" work.tb_traffic_light_controller`.
5. Select all signals in the Wave window and run commands: `run 3us`.

#### 3. Running on EDA Playground (Zero Install)
1. Go to [EDA Playground](https://www.edaplayground.com).
2. Set tools to **Verilog/SystemVerilog** and choose **Icarus Verilog** or **Aldec Riviera-Pro** as the simulator.
3. Check the box **Open EPWave after run**.
4. Add [tb_traffic_light_controller.v](tb/tb_traffic_light_controller.v) on the left panel, and the RTL files from `rtl/` on the right panel.
5. Click **Run**.

---

## 🔌 FPGA Hardware Deployment Steps

If you have a physical FPGA board (e.g., Digilent Basys 3):

1. **Synthesize & Implement**: Click **Run Synthesis** followed by **Run Implementation** in Vivado.
2. **Review Resource Utilization**: Check the generated logs in `reports/` for LUT, flip-flop, and IO usage.
3. **Generate Bitstream**: Click **Generate Bitstream** to create the programming configuration file (`.bit`).
4. **Program Device**: Connect the board, open the **Hardware Manager**, search for target devices, and upload the `.bit` file.
5. **Physical Mapping Verification**:
   - `SW0` (Reset): Turning SW0 ON forces all lights to default state (NS Green).
   - `SW1` (Emergency): Turning SW1 ON immediately triggers `S_EMERGENCY` (both directions Red, pedestrian light Don't Walk Red).
   - `BTNC` (Center Button): Pressing the button latches a pedestrian request, triggering the crosswalk state at the end of the next yellow phase.

---

## 📸 Portfolio & GitHub Verification Checklist

To make this repository stand out on GitHub, you should include the following visual assets:

1. **RTL Schematic Diagram**:
   - In Vivado, open the synthesized design and click **Schematic**.
   - Export this diagram as an image and place it in `images/rtl_schematic.png`.
2. **Simulation Waveforms**:
   - Take a screenshot of the behavioral simulation waveform showing a full normal cycle (S0 -> S1 -> S2 -> S3 -> S0).
   - Take a screenshot of the pedestrian request transition (S1 -> S4 -> S0).
   - Take a screenshot of the emergency override interrupt (S0/S2 -> S5 -> S0).
   - Save these under the `waveforms/` or `images/` directory.
3. **Physical / Virtual Implementation Proof**:
   - If using hardware, take a photo or video of the board displaying light sequences (e.g. green LEDs, yellow LEDs, red LEDs).
   - If no hardware is available, upload your simulation console print logs showing state outputs.

---

## 🔮 Future Improvements & Smart City Expansion

1. **Adaptive Timing**: Incorporate vehicle sensors (loop detectors) on the side roads to dynamically shorten the green light if no cars are waiting.
2. **Pedestrian Countdown Timers**: Add a 7-segment display driver output showing a counting down timer (seconds remaining) during pedestrian crosswalk states.
3. **Emergency RF Transceiver Integration**: Interface the FPGA with an RF or infrared sensor (e.g. Opticom system) that automatically triggers the emergency state when an ambulance approaches.

---

## 🎓 Key Learning Outcomes

By completing this course project, you will learn to:
- Design, state-encode, and write robust FSM architectures in synthesizable Verilog.
- Perform top-level integration using modular RTL component layouts.
- Formulate advanced testbenches that mock real-world physical switch toggles and button clicks.
- Map logic gates to physical board constraints and understand layout synthesis on real silicon FPGAs.
