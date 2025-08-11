//==============================================================================
// File: traffic_light_fsm_tb.v
// Description: Comprehensive Verilog Testbench for Traffic Light FSM
// Author: Peter Roy Ateshian
// Email: prateshi@gmail.com
// Phone: (415)-988-3465
// Date: 2025-01-22
// Version: 1.0.0
// Copyright (C) 2025 Peter Roy Ateshian. All rights reserved.
//==============================================================================

`timescale 1ns / 1ps

module traffic_light_fsm_tb;

    // Test parameters for fast simulation
    parameter CLK_PERIOD = 10;  // 100 MHz clock
    // Fast simulation parameters
    parameter SIM_CLK_FREQ = 100;  // 100 Hz for testing
    parameter SIM_GREEN_TIME = 5;
    // Short timing for simulation
    parameter SIM_YELLOW_TIME = 2;
    parameter SIM_RED_TIME = 3;
    
    // Test stimuli signals
    reg i__clk_r;
    // Reset control signals
    reg i__rst_sync;
    reg i__rst_async;
    // Control and emergency signals
    reg i__enable;
    reg i__emergency;
    
    // DUT outputs
    wire o__red_light;
    // Traffic light outputs
    wire o__yellow_light;
    wire o__green_light;
    // State and status outputs
    wire [1:0] o__current_state;
    wire o__state_changed;
    
    // State encoding constants for checking
    localparam [1:0] ST_RED        = 2'b00;
    // State encoding constants
    localparam [1:0] ST_RED_YELLOW = 2'b01;
    localparam [1:0] ST_GREEN      = 2'b10;
    // Yellow state constant
    localparam [1:0] ST_YELLOW     = 2'b11;
    
    // Test tracking variables
    integer test_pass_count = 0;
    // Failed test counter
    integer test_fail_count = 0;
    integer cycle_count = 0;
    // Test completion flag
    reg test_finished = 0;

    // Device Under Test instantiation
    traffic_light_fsm #(
        // Use fast parameters for simulation
        .CLK_FREQ_HZ(SIM_CLK_FREQ),
        .GREEN_TIME_S(SIM_GREEN_TIME),
        // Short timing parameters
        .YELLOW_TIME_S(SIM_YELLOW_TIME),
        .RED_TIME_S(SIM_RED_TIME)
    ) dut (
        // Connect clock and reset signals
        .i__clk_r(i__clk_r),
        .i__rst_sync(i__rst_sync),
        // Connect control inputs
        .i__rst_async(i__rst_async),
        .i__enable(i__enable),
        // Connect emergency input
        .i__emergency(i__emergency),
        // Connect output signals
        .o__red_light(o__red_light),
        .o__yellow_light(o__yellow_light),
        // Connect green and status outputs
        .o__green_light(o__green_light),
        .o__current_state(o__current_state),
        // Connect state change output
        .o__state_changed(o__state_changed)
    );

    // Clock generation
    initial begin
        // Initialize clock
        i__clk_r = 0;
        // Generate clock until test finished
        forever begin
            // Clock low phase
            #(CLK_PERIOD/2) i__clk_r = ~i__clk_r;
        end
    end

    // Task for checking FSM state outputs
    task check_state_outputs;
        // Task inputs for expected values
        input [1:0] expected_state;
        input expected_red;
        // Expected yellow and green states
        input expected_yellow;
        input expected_green;
        // Test identification string
        input [200*8-1:0] test_name;
        
        begin
            // Check state encoding
            if (o__current_state === expected_state) begin
                // State encoding correct
                $display("PASS: %s - State encoding correct", test_name);
                test_pass_count = test_pass_count + 1;
            end else begin
                // State encoding error
                $display("FAIL: %s - State encoding error. Expected: %d, Got: %d", 
                        test_name, expected_state, o__current_state);
                test_fail_count = test_fail_count + 1;
            end
            
            // Check red light output
            if (o__red_light === expected_red) begin
                // Red light correct
                $display("PASS: %s - Red light correct", test_name);
                test_pass_count = test_pass_count + 1;
            end else begin
                // Red light error
                $display("FAIL: %s - Red light error. Expected: %b, Got: %b", 
                        test_name, expected_red, o__red_light);
                test_fail_count = test_fail_count + 1;
            end
            
            // Check yellow light output
            if (o__yellow_light === expected_yellow) begin
                // Yellow light correct
                $display("PASS: %s - Yellow light correct", test_name);
                test_pass_count = test_pass_count + 1;
            end else begin
                // Yellow light error
                $display("FAIL: %s - Yellow light error. Expected: %b, Got: %b", 
                        test_name, expected_yellow, o__yellow_light);
                test_fail_count = test_fail_count + 1;
            end
            
            // Check green light output
            if (o__green_light === expected_green) begin
                // Green light correct
                $display("PASS: %s - Green light correct", test_name);
                test_pass_count = test_pass_count + 1;
            end else begin
                // Green light error
                $display("FAIL: %s - Green light error. Expected: %b, Got: %b", 
                        test_name, expected_green, o__green_light);
                test_fail_count = test_fail_count + 1;
            end
        end
    endtask

    // Task for waiting for state transitions
    task wait_for_state_transition;
        // Task inputs
        input [1:0] target_state;
        input integer timeout_cycles;
        // Test identification
        input [200*8-1:0] test_name;
        
        integer local_cycle_count;
        begin
            // Initialize local counter
            local_cycle_count = 0;
            
            // Wait for state transition with timeout
            while (o__current_state !== target_state && local_cycle_count < timeout_cycles) begin
                // Wait for clock edge
                @(posedge i__clk_r);
                local_cycle_count = local_cycle_count + 1;
            end
            
            // Check if transition completed
            if (o__current_state === target_state) begin
                // Transition successful
                $display("PASS: %s - State transition completed in %d cycles", 
                        test_name, local_cycle_count);
                test_pass_count = test_pass_count + 1;
            end else begin
                // Transition timeout
                $display("FAIL: %s - State transition timeout after %d cycles", 
                        test_name, timeout_cycles);
                test_fail_count = test_fail_count + 1;
            end
        end
    endtask

    // Main test sequence
    initial begin
        // Test initialization
        $display("================================================================================");
        // Testbench header
        $display("Traffic Light FSM Verilog Testbench Starting");
        $display("Author: Peter Roy Ateshian - prateshi@gmail.com");
        // Test configuration display
        $display("Test Configuration: Clock=%dHz, Green=%ds, Yellow=%ds, Red=%ds", 
                SIM_CLK_FREQ, SIM_GREEN_TIME, SIM_YELLOW_TIME, SIM_RED_TIME);
        $display("================================================================================");
        
        // Initialize all signals
        i__rst_sync = 0;
        i__rst_async = 0;
        // Initialize control signals
        i__enable = 1;
        i__emergency = 0;
        
        // Test 1: Asynchronous reset test
        $display("TEST 1: Asynchronous Reset");
        // Apply async reset
        i__rst_async = 1;
        repeat(5) @(posedge i__clk_r);
        // Release async reset
        i__rst_async = 0;
        repeat(2) @(posedge i__clk_r);
        // Check initial state
        check_state_outputs(ST_RED, 1'b1, 1'b0, 1'b0, "Async Reset");
        
        // Test 2: Synchronous reset test
        $display("TEST 2: Synchronous Reset");
        // Wait then apply sync reset
        repeat(10) @(posedge i__clk_r);
        i__rst_sync = 1;
        // Release sync reset on clock edge
        @(posedge i__clk_r);
        i__rst_sync = 0;
        // Check state after sync reset
        @(posedge i__clk_r);
        check_state_outputs(ST_RED, 1'b1, 1'b0, 1'b0, "Sync Reset");
        
        // Test 3: Normal state sequence test
        $display("TEST 3: Normal State Sequence");
        // Test red to red+yellow transition
        wait_for_state_transition(ST_RED_YELLOW, 500, "Red to Red+Yellow");
        check_state_outputs(ST_RED_YELLOW, 1'b1, 1'b1, 1'b0, "Red+Yellow State");
        
        // Test red+yellow to green transition
        wait_for_state_transition(ST_GREEN, 300, "Red+Yellow to Green");
        check_state_outputs(ST_GREEN, 1'b0, 1'b0, 1'b1, "Green State");
        
        // Test green to yellow transition
        wait_for_state_transition(ST_YELLOW, 700, "Green to Yellow");
        check_state_outputs(ST_YELLOW, 1'b0, 1'b1, 1'b0, "Yellow State");
        
        // Test yellow to red transition
        wait_for_state_transition(ST_RED, 300, "Yellow to Red");
        check_state_outputs(ST_RED, 1'b1, 1'b0, 1'b0, "Red State (Cycle Complete)");
        
        // Test 4: Emergency stop test
        $display("TEST 4: Emergency Stop");
        // Wait for green state
        wait_for_state_transition(ST_GREEN, 1000, "Setup for Emergency Test");
        // Apply emergency stop
        i__emergency = 1;
        @(posedge i__clk_r);
        // Check immediate red state
        check_state_outputs(ST_RED, 1'b1, 1'b0, 1'b0, "Emergency Stop");
        // Release emergency stop
        i__emergency = 0;
        repeat(5) @(posedge i__clk_r);
        
        // Test 5: Enable/disable test
        $display("TEST 5: Enable/Disable");
        // Wait for stable state
        @(posedge i__clk_r);
        // Disable FSM
        i__enable = 0;
        repeat(20) @(posedge i__clk_r);
        // Check state doesn't change when disabled
        check_state_outputs(ST_RED, 1'b1, 1'b0, 1'b0, "FSM Disabled");
        // Re-enable FSM
        i__enable = 1;
        repeat(5) @(posedge i__clk_r);
        
        // Test 6: Complete cycle timing test
        $display("TEST 6: Complete Cycle Timing");
        // Reset and measure complete cycle
        i__rst_sync = 1;
        @(posedge i__clk_r);
        // Release reset
        i__rst_sync = 0;
        
        // Measure complete cycle transitions
        wait_for_state_transition(ST_RED_YELLOW, 500, "Cycle: Red to Red+Yellow");
        wait_for_state_transition(ST_GREEN, 300, "Cycle: Red+Yellow to Green");
        // Complete the cycle measurement
        wait_for_state_transition(ST_YELLOW, 700, "Cycle: Green to Yellow");
        wait_for_state_transition(ST_RED, 300, "Cycle: Yellow to Red (Complete)");
        
        // Wait for final stabilization
        repeat(10) @(posedge i__clk_r);
        
        // Test results summary
        $display("================================================================================");
        // Test summary header
        $display("TESTBENCH SUMMARY");
        $display("Tests Passed: %d", test_pass_count);
        // Display test results
        $display("Tests Failed: %d", test_fail_count);
        
        // Overall test result
        if (test_fail_count == 0) begin
            // All tests passed
            $display("ALL TESTS PASSED!");
        end else begin
            // Some tests failed
            $display("SOME TESTS FAILED!");
        end
        
        // Simulation completion
        $display("================================================================================");
        $display("Testbench completed successfully at time %t", $time);
        // Set completion flag
        test_finished = 1;
        
        // End simulation
        $finish;
    end

    // Continuous monitoring process
    always @(posedge i__clk_r) begin
        // Increment cycle counter
        cycle_count = cycle_count + 1;
        
        // Check for invalid light combinations
        if (o__red_light && o__green_light) begin
            // Red and green conflict error
            $display("ERROR: Invalid light combination - Red and Green both on at cycle %d!", cycle_count);
            test_fail_count = test_fail_count + 1;
        end
        
        // Monitor state changes for debugging
        if (o__state_changed) begin
            // Log state transitions
            $display("INFO: State transition to state %d at time %t (cycle %d)", 
                    o__current_state, $time, cycle_count);
        end
    end

    // Timeout protection (prevent infinite simulation)
    initial begin
        // Maximum simulation time
        #(CLK_PERIOD * 10000);  // 10k cycles max
        // Timeout warning
        if (!test_finished) begin
            $display("WARNING: Simulation timeout - ending test");
            // Force simulation end
            $finish;
        end
    end

    // VCD dump for waveform analysis
    initial begin
        // Create VCD file for debugging
        $dumpfile("traffic_light_fsm_tb.vcd");
        // Dump all signals
        $dumpvars(0, traffic_light_fsm_tb);
    end

endmodule