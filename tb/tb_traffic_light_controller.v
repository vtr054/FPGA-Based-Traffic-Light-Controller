// =============================================================================
// Module Name: tb_traffic_light_controller
// Project:     FPGA-Based Traffic Light Controller
// Description: Comprehensive testbench for verifying normal cycles, resets, 
//              pedestrian interrupts, and emergency overrides. Runs with 
//              simulation speedup enabled.
// =============================================================================

`timescale 1ns / 1ps

module tb_traffic_light_controller;

    // Testbench Inputs
    reg clk;
    reg rst;
    reg ped_request;
    reg emergency_trigger;

    // Testbench Outputs
    wire [2:0] ns_lights;
    wire [2:0] ew_lights;
    wire [1:0] ped_lights;
    wire [2:0] current_state;

    // Instantiate the Top-Level design under test (DUT)
    // We override parameters to keep simulation durations short:
    // SIM_SPEEDUP = 1 (scales down clock division factor to 4 clock cycles)
    // Timings: NS_GREEN=5, NS_YELLOW=2, EW_GREEN=5, EW_YELLOW=2, PED_WALK=4.
    traffic_light_top #(
        .CLK_IN_FREQ(100),            // Redundant for sim speedup
        .CLK_OUT_FREQ(25),            // Redundant for sim speedup
        .SIM_SPEEDUP(1),              // ENABLE SIMULATION SPEEDUP
        .SEC_NS_GREEN(5),             // 5 slow cycles
        .SEC_NS_YELLOW(2),            // 2 slow cycles
        .SEC_EW_GREEN(5),             // 5 slow cycles
        .SEC_EW_YELLOW(2),            // 2 slow cycles
        .SEC_PED_WALK(4)              // 4 slow cycles
    ) dut (
        .clk(clk),
        .rst(rst),
        .ped_request(ped_request),
        .emergency_trigger(emergency_trigger),
        .ns_lights(ns_lights),
        .ew_lights(ew_lights),
        .ped_lights(ped_lights),
        .current_state(current_state)
    );

    // Clock Generation: 100 MHz (10 ns period)
    always begin
        #5 clk = ~clk;
    end

    // Helper functions for state names in terminal logging
    function [127:0] get_state_name(input [2:0] state_val);
        case(state_val)
            3'd0: get_state_name = "NS_GREEN";
            3'd1: get_state_name = "NS_YELLOW";
            3'd2: get_state_name = "EW_GREEN";
            3'd3: get_state_name = "EW_YELLOW";
            3'd4: get_state_name = "PED_WALK";
            3'd5: get_state_name = "EMERGENCY";
            default: get_state_name = "UNKNOWN";
        endcase
    endfunction

    // Helper functions for traffic light colors
    function [47:0] get_light_color(input [2:0] light_val);
        case(light_val)
            3'b100: get_light_color = "RED";
            3'b010: get_light_color = "YELLOW";
            3'b001: get_light_color = "GREEN";
            default: get_light_color = "OFF";
        endcase
    endfunction

    // Helper functions for pedestrian light colors
    function [79:0] get_ped_color(input [1:0] ped_val);
        case(ped_val)
            2'b10: get_ped_color = "DONT_WALK";
            2'b01: get_ped_color = "WALK";
            default: get_ped_color = "OFF";
        endcase
    endfunction

    // Monitor outputs on any change
    initial begin
        $timeformat(-9, 2, " ns", 12);
        $display("[MONITOR] Starting Traffic Light Controller Simulation...");
        $monitor("Time: %0t | State: %0s | NS: %0s | EW: %0s | Ped: %0s", 
                 $time, 
                 get_state_name(current_state), 
                 get_light_color(ns_lights), 
                 get_light_color(ew_lights), 
                 get_ped_color(ped_lights));
    end

    // Test Sequence
    initial begin
        // Initialize Inputs
        clk = 0;
        rst = 0;
        ped_request = 0;
        emergency_trigger = 0;

        // ----------------------------------------------------
        // TEST CASE 1: Power-on Reset
        // ----------------------------------------------------
        $display("\n--- TEST CASE 1: Asserting System Reset ---");
        rst = 1;
        #40;
        rst = 0;
        $display("--- Reset Released. System should start in NS_GREEN ---");
        
        // Wait for one full cycle (NS_GREEN -> NS_YELLOW -> EW_GREEN -> EW_YELLOW -> NS_GREEN)
        // With SIM_SPEEDUP, 1 slow cycle = 8 clock cycles (80 ns).
        // Timings: NS_GREEN(5) + NS_YELLOW(2) + EW_GREEN(5) + EW_YELLOW(2) = 14 slow cycles.
        // 14 * 80 ns = 1120 ns. Let's wait 1300 ns.
        #1300;

        // ----------------------------------------------------
        // TEST CASE 2: Pedestrian Crossing Request
        // ----------------------------------------------------
        $display("\n--- TEST CASE 2: Triggering Pedestrian Request during NS_GREEN ---");
        // Pulse pedestrian request for 20 ns
        #10;
        ped_request = 1;
        #20;
        ped_request = 0;
        $display("Pedestrian request latched. Waiting for NS_YELLOW to finish...");
        
        // Wait for the state to transit to S_PED_WALK (usually after NS_YELLOW finishes)
        // Let's watch the transitions until S_PED_WALK state is active.
        #400; 
        
        // Wait for S_PED_WALK (4 slow cycles * 80 ns = 320 ns) to complete and return to NS_GREEN
        #400;

        // ----------------------------------------------------
        // TEST CASE 3: Emergency Vehicle Override
        // ----------------------------------------------------
        $display("\n--- TEST CASE 3: Triggering Emergency Vehicle Override ---");
        #100; // wait some time in NS_GREEN
        emergency_trigger = 1;
        $display("Emergency override active. All lights should immediately turn RED.");
        
        // Hold emergency for 5 slow clock cycles (5 * 80 ns = 400 ns)
        #400;
        
        $display("Clearing Emergency override. System should restart at NS_GREEN.");
        emergency_trigger = 0;
        
        // Wait to verify standard operations resume
        #500;

        // End Simulation
        $display("\n--- Simulation Completed Successfully ---");
        $finish;
    end

endmodule
