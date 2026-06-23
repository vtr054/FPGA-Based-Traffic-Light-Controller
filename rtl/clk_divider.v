// =============================================================================
// Module Name: clk_divider
// Project:     FPGA-Based Traffic Light Controller
// Description: Divides the high-frequency FPGA system clock to a slower clock 
//              (typically 1 Hz) suitable for human-readable traffic light states.
//              Includes a simulation speedup parameter to run fast simulation.
// =============================================================================

`timescale 1ns / 1ps

module clk_divider #(
    parameter CLK_IN_FREQ  = 100_000_000, // 100 MHz default input clock
    parameter CLK_OUT_FREQ = 1,           // 1 Hz default output clock
    parameter SIM_SPEEDUP  = 0            // Set to 1 for fast simulation
)(
    input  wire clk,                      // FPGA system clock input
    input  wire rst,                      // Active-high reset
    output reg  clk_out                   // Divided clock output
);

    // Calculate the division counter limit
    // division_factor = CLK_IN_FREQ / (2 * CLK_OUT_FREQ)
    // For 100 MHz to 1 Hz, factor = 50,000,000. Counter counts from 0 to 49,999,999.
    localparam REAL_DIV_LIMIT = (CLK_IN_FREQ / (2 * CLK_OUT_FREQ)) - 1;
    localparam SIM_DIV_LIMIT  = 4 - 1;    // Small division limit for fast simulation
    
    // Choose limit based on simulation flag
    wire [31:0] div_limit = (SIM_SPEEDUP) ? SIM_DIV_LIMIT : REAL_DIV_LIMIT;
    
    reg [31:0] counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 32'd0;
            clk_out <= 1'b0;
        end else begin
            if (counter >= div_limit) begin
                counter <= 32'd0;
                clk_out <= ~clk_out;      // Toggle the output clock
            end else begin
                counter <= counter + 1'b1;
            end
        end
    end

endmodule
