// =============================================================================
// Module Name: traffic_light_top
// Project:     FPGA-Based Traffic Light Controller
// Description: Top-level wrapper that instantiates the clock divider and FSM 
//              controller. Configures timing parameters and connects internal 
//              signals to FPGA physical pins.
// =============================================================================

`timescale 1ns / 1ps

module traffic_light_top #(
    parameter CLK_IN_FREQ      = 100_000_000, // 100 MHz default FPGA clock
    parameter CLK_OUT_FREQ     = 1,           // 1 Hz operational clock
    parameter SIM_SPEEDUP      = 0,           // 1 = Simulation speedup, 0 = Real HW run
    
    // Timer configurations (in seconds)
    parameter SEC_NS_GREEN     = 20,
    parameter SEC_NS_YELLOW    = 5,
    parameter SEC_EW_GREEN     = 20,
    parameter SEC_EW_YELLOW    = 5,
    parameter SEC_PED_WALK     = 10
)(
    input  wire       clk,                    // FPGA physical onboard 100MHz clock
    input  wire       rst,                    // Reset switch / button
    input  wire       ped_request,            // Pedestrian button press (e.g. BTNC)
    input  wire       emergency_trigger,      // Emergency override slide switch
    
    output wire [2:0] ns_lights,              // North-South LEDs: Red, Yellow, Green
    output wire [2:0] ew_lights,              // East-West LEDs: Red, Yellow, Green
    output wire [1:0] ped_lights,             // Pedestrian LEDs: [Don't Walk, Walk]
    output wire [2:0] current_state           // Expose state to LEDs for debugging
);

    // Internal signal for divided clock
    wire clk_slow;

    // Instantiate Clock Divider
    clk_divider #(
        .CLK_IN_FREQ(CLK_IN_FREQ),
        .CLK_OUT_FREQ(CLK_OUT_FREQ),
        .SIM_SPEEDUP(SIM_SPEEDUP)
    ) clk_div_inst (
        .clk(clk),
        .rst(rst),
        .clk_out(clk_slow)
    );

    // Instantiate FSM Controller
    // In simulation mode, we run directly off clk (100MHz) or slow clock.
    // If SIM_SPEEDUP is enabled, the clk_divider outputs a fast clock (25MHz).
    // So the controller will still use the clock output from clk_divider.
    traffic_light_controller #(
        .SEC_NS_GREEN(SEC_NS_GREEN),
        .SEC_NS_YELLOW(SEC_NS_YELLOW),
        .SEC_EW_GREEN(SEC_EW_GREEN),
        .SEC_EW_YELLOW(SEC_EW_YELLOW),
        .SEC_PED_WALK(SEC_PED_WALK)
    ) fsm_inst (
        .clk(clk_slow),
        .rst(rst),
        .ped_request(ped_request),
        .emergency_trigger(emergency_trigger),
        .ns_lights(ns_lights),
        .ew_lights(ew_lights),
        .ped_lights(ped_lights),
        .current_state(current_state)
    );

endmodule
