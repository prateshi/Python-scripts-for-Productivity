--------------------------------------------------------------------------------
-- File: traffic_light_fsm_tb.vhd
-- Description: Comprehensive VHDL Testbench for Traffic Light FSM
-- Author: Peter Roy Ateshian
-- Email: prateshi@gmail.com
-- Phone: (415)-988-3465
-- Date: 2025-01-22
-- Version: 1.0.0
-- Copyright (C) 2025 Peter Roy Ateshian. All rights reserved.
--------------------------------------------------------------------------------

library ieee;
-- Standard IEEE libraries for testbench
use ieee.std_logic_1164.all;
-- Numeric operations for testbench
use ieee.numeric_std.all;
-- Standard environment for finish procedure
use std.env.all;

entity traffic_light_fsm_tb is
    -- Testbench has no ports
end entity traffic_light_fsm_tb;

architecture behavioral of traffic_light_fsm_tb is
    
    -- Component declaration for Device Under Test (DUT)
    component traffic_light_fsm is
        -- Generic parameters for testing
        generic (
            -- Clock frequency for simulation
            g_clk_freq_hz : positive := 100_000_000;
            -- Timing parameters in seconds
            g_green_time_s : positive := 30;
            g_yellow_time_s : positive := 5;
            -- Red timing parameter
            g_red_time_s : positive := 25
        );
        -- Port mapping for DUT
        port (
            -- Clock and reset inputs
            i__clk_r : in std_logic;
            i__rst_sync : in std_logic;
            -- Asynchronous reset input
            i__rst_async : in std_logic;
            i__enable : in std_logic;
            -- Emergency stop input
            i__emergency : in std_logic;
            -- Traffic light outputs
            o__red_light : out std_logic;
            o__yellow_light : out std_logic;
            -- Green light output
            o__green_light : out std_logic;
            o__current_state : out std_logic_vector(1 downto 0);
            -- State change indicator
            o__state_changed : out std_logic
        );
    end component traffic_light_fsm;
    
    -- Clock period for simulation (fast for testing)
    constant c_clk_period : time := 10 ns;  -- 100 MHz
    -- Simulation timing parameters (shortened for testing)
    constant c_sim_clk_freq : positive := 100;  -- 100 Hz for fast sim
    -- Shortened timing for simulation
    constant c_sim_green_time : positive := 5;
    constant c_sim_yellow_time : positive := 2;
    -- Shortened red time for testing
    constant c_sim_red_time : positive := 3;
    
    -- Test stimuli signals
    signal s_clk_r : std_logic := '0';
    -- Reset control signals
    signal s_rst_sync : std_logic := '0';
    signal s_rst_async : std_logic := '0';
    -- Control signals for testing
    signal s_enable : std_logic := '1';
    signal s_emergency : std_logic := '0';
    
    -- DUT output signals
    signal s_red_light : std_logic;
    -- Traffic light outputs from DUT
    signal s_yellow_light : std_logic;
    signal s_green_light : std_logic;
    -- State encoding from DUT
    signal s_current_state : std_logic_vector(1 downto 0);
    signal s_state_changed : std_logic;
    
    -- Testbench control signals
    signal s_test_finished : boolean := false;
    -- Clock enable for testbench control
    signal s_clk_enable : boolean := true;
    
    -- State encoding constants for checking
    constant c_ST_RED : std_logic_vector(1 downto 0) := "00";
    -- State encoding for red+yellow
    constant c_ST_RED_YELLOW : std_logic_vector(1 downto 0) := "01";
    -- State encoding for green
    constant c_ST_GREEN : std_logic_vector(1 downto 0) := "10";
    -- State encoding for yellow
    constant c_ST_YELLOW : std_logic_vector(1 downto 0) := "11";
    
    -- Test result tracking
    signal s_test_pass_count : integer := 0;
    -- Failed test counter
    signal s_test_fail_count : integer := 0;

begin

    -- Device Under Test instantiation
    dut : traffic_light_fsm
        -- Generic map for fast simulation
        generic map (
            -- Use fast clock for simulation
            g_clk_freq_hz => c_sim_clk_freq,
            g_green_time_s => c_sim_green_time,
            -- Use shortened timing parameters
            g_yellow_time_s => c_sim_yellow_time,
            g_red_time_s => c_sim_red_time
        )
        -- Port map to testbench signals
        port map (
            -- Connect clock and resets
            i__clk_r => s_clk_r,
            i__rst_sync => s_rst_sync,
            -- Connect control inputs
            i__rst_async => s_rst_async,
            i__enable => s_enable,
            -- Connect emergency input
            i__emergency => s_emergency,
            -- Connect traffic light outputs
            o__red_light => s_red_light,
            o__yellow_light => s_yellow_light,
            -- Connect green light output
            o__green_light => s_green_light,
            o__current_state => s_current_state,
            -- Connect state change output
            o__state_changed => s_state_changed
        );

    -- Clock generation process
    proc_clock : process
    begin
        -- Continue clock while enabled
        while s_clk_enable loop
            -- Clock low phase
            s_clk_r <= '0';
            wait for c_clk_period / 2;
            -- Clock high phase
            s_clk_r <= '1';
            wait for c_clk_period / 2;
        end loop;
        -- Stop clock when disabled
        wait;
    end process proc_clock;

    -- Main test stimulus process
    proc_stimulus : process
        -- Procedure to check FSM outputs for given state
        procedure check_state_outputs(
            -- Expected state encoding
            expected_state : in std_logic_vector(1 downto 0);
            -- Expected red light state
            expected_red : in std_logic;
            expected_yellow : in std_logic;
            -- Expected green light state
            expected_green : in std_logic;
            test_name : in string
        ) is
        begin
            -- Check state encoding
            if s_current_state = expected_state then
                -- State encoding correct
                report "PASS: " & test_name & " - State encoding correct" severity note;
                s_test_pass_count <= s_test_pass_count + 1;
            else
                -- State encoding error
                report "FAIL: " & test_name & " - State encoding error. Expected: " & 
                       integer'image(to_integer(unsigned(expected_state))) & 
                       -- Actual state value
                       ", Got: " & integer'image(to_integer(unsigned(s_current_state))) severity error;
                s_test_fail_count <= s_test_fail_count + 1;
            end if;
            
            -- Check red light output
            if s_red_light = expected_red then
                -- Red light correct
                report "PASS: " & test_name & " - Red light correct" severity note;
                s_test_pass_count <= s_test_pass_count + 1;
            else
                -- Red light error
                report "FAIL: " & test_name & " - Red light error. Expected: " & 
                       std_logic'image(expected_red) & ", Got: " & std_logic'image(s_red_light) severity error;
                s_test_fail_count <= s_test_fail_count + 1;
            end if;
            
            -- Check yellow light output
            if s_yellow_light = expected_yellow then
                -- Yellow light correct
                report "PASS: " & test_name & " - Yellow light correct" severity note;
                s_test_pass_count <= s_test_pass_count + 1;
            else
                -- Yellow light error
                report "FAIL: " & test_name & " - Yellow light error. Expected: " & 
                       std_logic'image(expected_yellow) & ", Got: " & std_logic'image(s_yellow_light) severity error;
                s_test_fail_count <= s_test_fail_count + 1;
            end if;
            
            -- Check green light output
            if s_green_light = expected_green then
                -- Green light correct
                report "PASS: " & test_name & " - Green light correct" severity note;
                s_test_pass_count <= s_test_pass_count + 1;
            else
                -- Green light error
                report "FAIL: " & test_name & " - Green light error. Expected: " & 
                       std_logic'image(expected_green) & ", Got: " & std_logic'image(s_green_light) severity error;
                s_test_fail_count <= s_test_fail_count + 1;
            end if;
        end procedure check_state_outputs;
        
        -- Procedure to wait for state transition
        procedure wait_for_state_transition(
            -- Expected target state
            target_state : in std_logic_vector(1 downto 0);
            timeout_cycles : in integer;
            -- Test identification
            test_name : in string
        ) is
            variable cycle_count : integer := 0;
        begin
            -- Wait for state transition with timeout
            while s_current_state /= target_state and cycle_count < timeout_cycles loop
                -- Wait for clock edge
                wait until rising_edge(s_clk_r);
                cycle_count := cycle_count + 1;
            end loop;
            
            -- Check if transition completed successfully
            if s_current_state = target_state then
                -- Transition successful
                report "PASS: " & test_name & " - State transition completed in " & 
                       integer'image(cycle_count) & " cycles" severity note;
                s_test_pass_count <= s_test_pass_count + 1;
            else
                -- Transition timeout
                report "FAIL: " & test_name & " - State transition timeout after " & 
                       integer'image(timeout_cycles) & " cycles" severity error;
                s_test_fail_count <= s_test_fail_count + 1;
            end if;
        end procedure wait_for_state_transition;
        
    begin
        -- Test header
        report "========================================" severity note;
        -- Testbench identification
        report "Traffic Light FSM Testbench Starting" severity note;
        report "Author: Peter Roy Ateshian" severity note;
        -- Print test parameters
        report "Test Configuration: Clock=" & integer'image(c_sim_clk_freq) & "Hz" severity note;
        report "========================================" severity note;
        
        -- Test 1: Asynchronous reset test
        report "TEST 1: Asynchronous Reset" severity note;
        -- Apply async reset
        s_rst_async <= '1';
        wait for 5 * c_clk_period;
        -- Release async reset
        s_rst_async <= '0';
        wait for 2 * c_clk_period;
        -- Check initial state after reset
        check_state_outputs(c_ST_RED, '1', '0', '0', "Async Reset");
        
        -- Test 2: Synchronous reset test
        report "TEST 2: Synchronous Reset" severity note;
        -- Wait for a few cycles then apply sync reset
        wait for 10 * c_clk_period;
        s_rst_sync <= '1';
        -- Release sync reset on clock edge
        wait until rising_edge(s_clk_r);
        s_rst_sync <= '0';
        -- Check state after sync reset
        wait until rising_edge(s_clk_r);
        check_state_outputs(c_ST_RED, '1', '0', '0', "Sync Reset");
        
        -- Test 3: Normal state sequence test
        report "TEST 3: Normal State Sequence" severity note;
        -- Wait for red state timeout and transition to red+yellow
        wait_for_state_transition(c_ST_RED_YELLOW, 500, "Red to Red+Yellow");
        check_state_outputs(c_ST_RED_YELLOW, '1', '1', '0', "Red+Yellow State");
        
        -- Wait for red+yellow timeout and transition to green
        wait_for_state_transition(c_ST_GREEN, 300, "Red+Yellow to Green");
        check_state_outputs(c_ST_GREEN, '0', '0', '1', "Green State");
        
        -- Wait for green timeout and transition to yellow
        wait_for_state_transition(c_ST_YELLOW, 700, "Green to Yellow");
        check_state_outputs(c_ST_YELLOW, '0', '1', '0', "Yellow State");
        
        -- Wait for yellow timeout and transition back to red
        wait_for_state_transition(c_ST_RED, 300, "Yellow to Red");
        check_state_outputs(c_ST_RED, '1', '0', '0', "Red State (Cycle Complete)");
        
        -- Test 4: Emergency stop test
        report "TEST 4: Emergency Stop" severity note;
        -- Wait until we're in green state
        wait_for_state_transition(c_ST_GREEN, 1000, "Setup for Emergency Test");
        -- Apply emergency stop
        s_emergency <= '1';
        wait until rising_edge(s_clk_r);
        -- Check immediate transition to red
        check_state_outputs(c_ST_RED, '1', '0', '0', "Emergency Stop");
        -- Release emergency stop
        s_emergency <= '0';
        wait for 5 * c_clk_period;
        
        -- Test 5: Enable/disable test
        report "TEST 5: Enable/Disable" severity note;
        -- Record current state
        wait until rising_edge(s_clk_r);
        -- Disable FSM
        s_enable <= '0';
        wait for 20 * c_clk_period;
        -- FSM should not change state when disabled
        check_state_outputs(c_ST_RED, '1', '0', '0', "FSM Disabled");
        -- Re-enable FSM
        s_enable <= '1';
        wait for 5 * c_clk_period;
        
        -- Test 6: Complete cycle timing test
        report "TEST 6: Complete Cycle Timing" severity note;
        -- Reset and run complete cycle
        s_rst_sync <= '1';
        wait until rising_edge(s_clk_r);
        -- Release reset
        s_rst_sync <= '0';
        
        -- Measure complete cycle time
        wait_for_state_transition(c_ST_RED_YELLOW, 500, "Cycle: Red to Red+Yellow");
        wait_for_state_transition(c_ST_GREEN, 300, "Cycle: Red+Yellow to Green");
        -- Continue cycle measurement
        wait_for_state_transition(c_ST_YELLOW, 700, "Cycle: Green to Yellow");
        wait_for_state_transition(c_ST_RED, 300, "Cycle: Yellow to Red (Complete)");
        
        -- Test summary and completion
        wait for 10 * c_clk_period;
        
        -- Print test results summary
        report "========================================" severity note;
        report "TESTBENCH SUMMARY" severity note;
        -- Print pass/fail counts
        report "Tests Passed: " & integer'image(s_test_pass_count) severity note;
        report "Tests Failed: " & integer'image(s_test_fail_count) severity note;
        
        -- Overall result
        if s_test_fail_count = 0 then
            -- All tests passed
            report "ALL TESTS PASSED!" severity note;
        else
            -- Some tests failed
            report "SOME TESTS FAILED!" severity error;
        end if;
        
        -- End simulation
        report "========================================" severity note;
        report "Testbench completed successfully" severity note;
        -- Stop clock and finish simulation
        s_clk_enable <= false;
        s_test_finished <= true;
        -- Finish simulation (VHDL-2008)
        finish;
        
    end process proc_stimulus;

    -- Monitor process for continuous output checking
    proc_monitor : process(s_clk_r)
    begin
        -- Monitor on rising edge only
        if rising_edge(s_clk_r) then
            -- Check for invalid light combinations
            if (s_red_light = '1' and s_green_light = '1') then
                -- Red and green should never be on together
                report "ERROR: Invalid light combination - Red and Green both on!" severity error;
                s_test_fail_count <= s_test_fail_count + 1;
            end if;
            
            -- Monitor state changes
            if s_state_changed = '1' then
                -- Log state transitions for debugging
                report "State transition detected to state " & 
                       integer'image(to_integer(unsigned(s_current_state))) & 
                       " at time " & time'image(now) severity note;
            end if;
        end if;
    end process proc_monitor;

end architecture behavioral;