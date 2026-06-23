// =============================================================================
// Module Name: traffic_light_controller
// Project:     FPGA-Based Traffic Light Controller
// Description: Core Finite State Machine (FSM) that controls the state transitions
//              and timings for traffic and pedestrian lights, supporting emergency
//              override and pedestrian crossing inputs.
// =============================================================================

`timescale 1ns / 1ps

module traffic_light_controller #(
    // Light duration parameters (in seconds)
    parameter SEC_NS_GREEN  = 20,
    parameter SEC_NS_YELLOW = 5,
    parameter SEC_EW_GREEN  = 20,
    parameter SEC_EW_YELLOW = 5,
    parameter SEC_PED_WALK  = 10
)(
    input  wire clk,                  // Input clock (either divided 1Hz clock or simulation clock)
    input  wire rst,                  // Active-high reset
    input  wire ped_request,          // Pedestrian crossing button press
    input  wire emergency_trigger,    // Emergency vehicle override switch
    
    output reg [2:0] ns_lights,       // [Red, Yellow, Green] for North-South
    output reg [2:0] ew_lights,       // [Red, Yellow, Green] for East-West
    output reg [1:0] ped_lights,      // [Don't Walk (Red), Walk (Green)] for Pedestrians
    output reg [2:0] current_state    // Outputs current FSM state for debugging/display
);

    // State Encoding
    localparam S_NS_GREEN   = 3'd0;
    localparam S_NS_YELLOW  = 3'd1;
    localparam S_EW_GREEN   = 3'd2;
    localparam S_EW_YELLOW  = 3'd3;
    localparam S_PED_WALK   = 3'd4;
    localparam S_EMERGENCY  = 3'd5;

    // Traffic Light Encoding [Red, Yellow, Green]
    localparam LIGHT_RED    = 3'b100;
    localparam LIGHT_YELLOW = 3'b010;
    localparam LIGHT_GREEN  = 3'b001;

    // Pedestrian Light Encoding [Don't Walk (Red), Walk (Green)]
    localparam PED_DONT_WALK = 2'b10;
    localparam PED_WALK      = 2'b01;

    // Internal Registers
    reg [2:0]  state, next_state;
    reg [31:0] timer;                 // Counts seconds in the current state
    reg        ped_request_latch;     // Latches pedestrian request button press

    // 1. Pedestrian Request Latch Logic
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            ped_request_latch <= 1'b0;
        end else begin
            if (ped_request) begin
                ped_request_latch <= 1'b1;
            end else if (state == S_PED_WALK) begin
                ped_request_latch <= 1'b0; // Clear latch once pedestrian state is active
            end
        end
    end

    // 2. State Transition Logic (Sequential Process)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S_NS_GREEN;
            timer <= 32'd0;
        end else begin
            if (emergency_trigger) begin
                state <= S_EMERGENCY;
                timer <= 32'd0;
            end else if (state == S_EMERGENCY && !emergency_trigger) begin
                state <= S_NS_GREEN; // Go back to default state when emergency cleared
                timer <= 32'd0;
            end else begin
                // Check if the current state timer has expired
                case (state)
                    S_NS_GREEN: begin
                        if (timer >= (SEC_NS_GREEN - 1)) begin
                            state <= S_NS_YELLOW;
                            timer <= 32'd0;
                        end else begin
                            timer <= timer + 1'b1;
                        end
                    end
                    
                    S_NS_YELLOW: begin
                        if (timer >= (SEC_NS_YELLOW - 1)) begin
                            if (ped_request_latch) begin
                                state <= S_PED_WALK;
                            end else begin
                                state <= S_EW_GREEN;
                            end
                            timer <= 32'd0;
                        end else begin
                            timer <= timer + 1'b1;
                        end
                    end
                    
                    S_EW_GREEN: begin
                        if (timer >= (SEC_EW_GREEN - 1)) begin
                            state <= S_EW_YELLOW;
                            timer <= 32'd0;
                        end else begin
                            timer <= timer + 1'b1;
                        end
                    end
                    
                    S_EW_YELLOW: begin
                        if (timer >= (SEC_EW_YELLOW - 1)) begin
                            if (ped_request_latch) begin
                                state <= S_PED_WALK;
                            end else begin
                                state <= S_NS_GREEN;
                            end
                            timer <= 32'd0;
                        end else begin
                            timer <= timer + 1'b1;
                        end
                    end
                    
                    S_PED_WALK: begin
                        if (timer >= (SEC_PED_WALK - 1)) begin
                            state <= S_NS_GREEN;
                            timer <= 32'd0;
                        end else begin
                            timer <= timer + 1'b1;
                        end
                    end
                    
                    default: begin
                        state <= S_NS_GREEN;
                        timer <= 32'd0;
                    end
                endcase
            end
        end
    end

    // 3. Output Assignment Logic (Combinational Process)
    always @(*) begin
        // Expose state to output port for debugging / display
        current_state = state;
        
        case (state)
            S_NS_GREEN: begin
                ns_lights  = LIGHT_GREEN;
                ew_lights  = LIGHT_RED;
                ped_lights = PED_DONT_WALK;
            end
            
            S_NS_YELLOW: begin
                ns_lights  = LIGHT_YELLOW;
                ew_lights  = LIGHT_RED;
                ped_lights = PED_DONT_WALK;
            end
            
            S_EW_GREEN: begin
                ns_lights  = LIGHT_RED;
                ew_lights  = LIGHT_GREEN;
                ped_lights = PED_DONT_WALK;
            end
            
            S_EW_YELLOW: begin
                ns_lights  = LIGHT_RED;
                ew_lights  = LIGHT_YELLOW;
                ped_lights = PED_DONT_WALK;
            end
            
            S_PED_WALK: begin
                ns_lights  = LIGHT_RED;
                ew_lights  = LIGHT_RED;
                ped_lights = PED_WALK;
            end
            
            S_EMERGENCY: begin
                // Under emergency override, both roads get Red for safety
                // Pedestrians get Don't Walk to avoid emergency vehicle interference
                ns_lights  = LIGHT_RED;
                ew_lights  = LIGHT_RED;
                ped_lights = PED_DONT_WALK;
            end
            
            default: begin
                ns_lights  = LIGHT_RED;
                ew_lights  = LIGHT_RED;
                ped_lights = PED_DONT_WALK;
            end
        endcase
    end

endmodule
