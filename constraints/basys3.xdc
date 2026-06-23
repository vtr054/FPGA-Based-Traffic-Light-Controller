## =============================================================================
## File Name:    basys3.xdc
## Project:      FPGA-Based Traffic Light Controller
## Target Board: Digilent Basys 3 (Artix-7 XC7A35T-1CPG236C)
## Description:  Physical constraints file mapping inputs (buttons/switches) 
##               and outputs (LEDs) to physical pins on the Basys 3 board.
## =============================================================================

## Clock Signal (100 MHz oscillator)
set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Slide Switches
# rst -> SW0
set_property -dict { PACKAGE_PIN V17   IOSTANDARD LVCMOS33 } [get_ports rst]
# emergency_trigger -> SW1
set_property -dict { PACKAGE_PIN V16   IOSTANDARD LVCMOS33 } [get_ports emergency_trigger]

## Push Buttons
# ped_request -> BTNC (Center Button)
set_property -dict { PACKAGE_PIN U18   IOSTANDARD LVCMOS33 } [get_ports ped_request]

## LEDs (Traffic Light Output Representation)
# North-South Lights
# ns_lights[0] (Green)  -> LD0
set_property -dict { PACKAGE_PIN U16   IOSTANDARD LVCMOS33 } [get_ports {ns_lights[0]}]
# ns_lights[1] (Yellow) -> LD1
set_property -dict { PACKAGE_PIN E19   IOSTANDARD LVCMOS33 } [get_ports {ns_lights[1]}]
# ns_lights[2] (Red)    -> LD2
set_property -dict { PACKAGE_PIN U19   IOSTANDARD LVCMOS33 } [get_ports {ns_lights[2]}]

# East-West Lights
# ew_lights[0] (Green)  -> LD3
set_property -dict { PACKAGE_PIN V19   IOSTANDARD LVCMOS33 } [get_ports {ew_lights[0]}]
# ew_lights[1] (Yellow) -> LD4
set_property -dict { PACKAGE_PIN W18   IOSTANDARD LVCMOS33 } [get_ports {ew_lights[1]}]
# ew_lights[2] (Red)    -> LD5
set_property -dict { PACKAGE_PIN U15   IOSTANDARD LVCMOS33 } [get_ports {ew_lights[2]}]

# Pedestrian Lights
# ped_lights[0] (Walk / Green)      -> LD6
set_property -dict { PACKAGE_PIN U14   IOSTANDARD LVCMOS33 } [get_ports {ped_lights[0]}]
# ped_lights[1] (Don't Walk / Red)  -> LD7
set_property -dict { PACKAGE_PIN V14   IOSTANDARD LVCMOS33 } [get_ports {ped_lights[1]}]

# Current State Debug LEDs
# current_state[0] -> LD8
set_property -dict { PACKAGE_PIN V13   IOSTANDARD LVCMOS33 } [get_ports {current_state[0]}]
# current_state[1] -> LD9
set_property -dict { PACKAGE_PIN V3    IOSTANDARD LVCMOS33 } [get_ports {current_state[1]}]
# current_state[2] -> LD10
set_property -dict { PACKAGE_PIN W3    IOSTANDARD LVCMOS33 } [get_ports {current_state[2]}]

## Configuration Bank Voltage Select (essential for standard Vivado programming)
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
