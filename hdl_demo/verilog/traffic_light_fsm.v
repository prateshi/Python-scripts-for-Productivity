//==============================================================================
// File: traffic_light_fsm.v
// Description: 4-State Moore FSM Traffic Light Controller (Verilog)
// Author: Peter Roy Ateshian
// Email: prateshi@gmail.com
// Phone: (415)-988-3465
// Date: 2025-01-22
// Version: 1.0.0
// Copyright (C) 2025 Peter Roy Ateshian. All rights reserved.
//==============================================================================

module traffic_light_fsm #(
    // Clock frequency in Hz (default 100MHz)
    parameter CLK_FREQ_HZ = 100_000_000,
    // Green light duration in seconds
    parameter GREEN_TIME_S = 30,
    // Yellow light duration in seconds
    parameter YELLOW_TIME_S = 5,
    // Red light duration in seconds
    parameter RED_TIME_S = 25
) (
    // Clock input: rising edge active
    input wire i__clk_r,
    // Synchronous reset: active high
    input wire i__rst_sync,
    // Asynchronous reset: active high
    input wire i__rst_async,
    // Enable signal for FSM operation
    input wire i__enable,
    // Emergency stop input (forces red)
    input wire i__emergency,
    // Red light output
    output reg o__red_light,
    // Yellow light output
    output reg o__yellow_light,
    // Green light output
    output reg o__green_light,
    // Current state output for debugging (2-bit)
    output reg [1:0] o__current_state,
    // State transition indicator
    output reg o__state_changed
);

    // State encoding for 4-state Moore FSM
    localparam [1:0] ST_RED        = 2'b00;
    // Red+Yellow state encoding
    localparam [1:0] ST_RED_YELLOW = 2'b01;
    // Green state encoding
    localparam [1:0] ST_GREEN      = 2'b10;
    // Yellow state encoding
    localparam [1:0] ST_YELLOW     = 2'b11;
    
    // Current state register (2-bit encoding)
    reg [1:0] current_state;
    // Next state combinatorial signal
    reg [1:0] next_state;
    // Previous state for change detection
    reg [1:0] prev_state;
    
    // Timer counter for state duration control (32-bit)
    reg [31:0] timer_count;
    // Maximum count value for current state
    reg [31:0] timer_max;
    // Timer timeout flag
    wire timer_timeout;
    
    // Constants for timer calculations
    localparam [31:0] RED_CYCLES = RED_TIME_S * CLK_FREQ_HZ;
    // Red+Yellow state duration (2 seconds)
    localparam [31:0] RED_YELLOW_CYCLES = 2 * CLK_FREQ_HZ;
    // Green state duration in clock cycles
    localparam [31:0] GREEN_CYCLES = GREEN_TIME_S * CLK_FREQ_HZ;
    // Yellow state duration in clock cycles
    localparam [31:0] YELLOW_CYCLES = YELLOW_TIME_S * CLK_FREQ_HZ;

    // Timer timeout detection logic
    assign timer_timeout = (timer_count >= timer_max);

    // State register process: handles both sync and async reset
    always @(posedge i__clk_r or posedge i__rst_async) begin
        // Asynchronous reset takes priority
        if (i__rst_async) begin
            // Force to initial state on async reset
            current_state <= ST_RED;
            // Reset previous state tracking
            prev_state <= ST_RED;
        // Rising edge clock with synchronous operations
        end else begin
            // Synchronous reset check
            if (i__rst_sync) begin
                // Force to initial state on sync reset
                current_state <= ST_RED;
                // Reset previous state tracking
                prev_state <= ST_RED;
            // Normal operation when enabled
            end else if (i__enable) begin
                // Update current state from next state
                current_state <= next_state;
                // Track previous state for change detection
                prev_state <= current_state;
            end
        end
    end

    // Timer counter process: manages state timing
    always @(posedge i__clk_r or posedge i__rst_async) begin
        // Asynchronous reset clears timer
        if (i__rst_async) begin
            // Clear timer counter on async reset
            timer_count <= 32'h00000000;
        // Rising edge clock operations
        end else begin
            // Synchronous reset clears timer
            if (i__rst_sync) begin
                // Clear timer counter on sync reset
                timer_count <= 32'h00000000;
            // Timer operation when enabled
            end else if (i__enable) begin
                // Check for state change to reset timer
                if (current_state != prev_state) begin
                    // Reset timer on state transition
                    timer_count <= 32'h00000000;
                // Normal timer increment when not timed out
                end else if (!timer_timeout) begin
                    // Increment timer until timeout
                    timer_count <= timer_count + 1;
                end
            end
        end
    end

    // Timer max value selection: state-dependent timing
    always @(*) begin
        // Default timer max value (red state)
        timer_max = RED_CYCLES;
        // State-dependent timer maximum values
        case (current_state)
            // Red state timing
            ST_RED: begin
                // Set timer max for red duration
                timer_max = RED_CYCLES;
            end
            // Red+Yellow state timing
            ST_RED_YELLOW: begin
                // Set timer max for red+yellow duration
                timer_max = RED_YELLOW_CYCLES;
            end
            // Green state timing
            ST_GREEN: begin
                // Set timer max for green duration
                timer_max = GREEN_CYCLES;
            end
            // Yellow state timing
            ST_YELLOW: begin
                // Set timer max for yellow duration
                timer_max = YELLOW_CYCLES;
            end
            // Default case for unused states (lockout prevention)
            default: begin
                // Force to red state duration for safety
                timer_max = RED_CYCLES;
            end
        endcase
    end

    // Next state logic: Moore FSM combinatorial logic
    always @(*) begin
        // Default next state assignment (stay in current)
        next_state = current_state;
        // Emergency override: force to red state
        if (i__emergency) begin
            // Emergency condition forces red state
            next_state = ST_RED;
        // Normal state transitions on timeout
        end else if (timer_timeout) begin
            // State transition logic based on current state
            case (current_state)
                // Red to Red+Yellow transition
                ST_RED: begin
                    // Transition to red+yellow state
                    next_state = ST_RED_YELLOW;
                end
                // Red+Yellow to Green transition
                ST_RED_YELLOW: begin
                    // Transition to green state
                    next_state = ST_GREEN;
                end
                // Green to Yellow transition
                ST_GREEN: begin
                    // Transition to yellow state
                    next_state = ST_YELLOW;
                end
                // Yellow to Red transition (cycle complete)
                ST_YELLOW: begin
                    // Transition back to red state
                    next_state = ST_RED;
                end
                // Unused state handling (lockout prevention)
                default: begin
                    // Force to red state for safety
                    next_state = ST_RED;
                end
            endcase
        end
    end

    // Output logic: Moore FSM outputs depend only on current state
    always @(*) begin
        // Default output assignments (all lights off)
        o__red_light = 1'b0;
        o__yellow_light = 1'b0;
        // Default green light off
        o__green_light = 1'b0;
        
        // State-dependent output assignments
        case (current_state)
            // Red state: only red light on
            ST_RED: begin
                // Red light active
                o__red_light = 1'b1;
                o__yellow_light = 1'b0;
                // Green light inactive
                o__green_light = 1'b0;
            end
            // Red+Yellow state: red and yellow lights on
            ST_RED_YELLOW: begin
                // Red light active
                o__red_light = 1'b1;
                // Yellow light active
                o__yellow_light = 1'b1;
                o__green_light = 1'b0;
            end
            // Green state: only green light on
            ST_GREEN: begin
                o__red_light = 1'b0;
                // Yellow light inactive
                o__yellow_light = 1'b0;
                // Green light active
                o__green_light = 1'b1;
            end
            // Yellow state: only yellow light on
            ST_YELLOW: begin
                o__red_light = 1'b0;
                // Yellow light active
                o__yellow_light = 1'b1;
                o__green_light = 1'b0;
            end
            // Unused state handling (safety default)
            default: begin
                // Red light on for safety (default state)
                o__red_light = 1'b1;
                o__yellow_light = 1'b0;
                // Green light off for safety
                o__green_light = 1'b0;
            end
        endcase
    end

    // State encoding output and change detection
    always @(*) begin
        // Direct assignment of current state encoding
        o__current_state = current_state;
        // State change detection logic
        o__state_changed = (current_state != prev_state);
    end

endmodule