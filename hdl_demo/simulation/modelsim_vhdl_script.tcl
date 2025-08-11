# ModelSim TCL Script for VHDL Traffic Light FSM Simulation
# File: modelsim_vhdl_script.tcl
# Description: ModelSim simulation script for VHDL implementation
# Author: Peter Roy Ateshian
# Email: prateshi@gmail.com
# Phone: (415)-988-3465
# Date: 2025-01-22
# Version: 1.0.0
# Copyright (C) 2025 Peter Roy Ateshian. All rights reserved.

# Print script header
echo "========================================================================"
# Script identification
echo "ModelSim VHDL Simulation Script for Traffic Light FSM"
echo "Author: Peter Roy Ateshian - prateshi@gmail.com"
# Script version information
echo "Version: 1.0.0 - Date: 2025-01-22"
echo "========================================================================"

# Clean up any existing work
if {[file exists work]} {
    # Remove existing work library
    vdel -all -lib work
}

# Create work library
echo "Creating work library..."
# VHDL work library creation
vlib work

# Map work library
echo "Mapping work library..."
# Map work to current directory
vmap work work

# Compile VHDL source files
echo "Compiling VHDL source files..."
# Compile DUT first (dependencies)
vcom -2008 -work work ../vhdl/traffic_light_fsm.vhd

# Check compilation status
if {[string equal [runStatus] "ready"]} {
    # DUT compilation successful
    echo "DUT compilation successful"
} else {
    # DUT compilation failed
    echo "ERROR: DUT compilation failed"
    exit 1
}

# Compile testbench
echo "Compiling VHDL testbench..."
# Compile testbench with VHDL-2008
vcom -2008 -work work ../vhdl/traffic_light_fsm_tb.vhd

# Check testbench compilation
if {[string equal [runStatus] "ready"]} {
    # Testbench compilation successful
    echo "Testbench compilation successful"
} else {
    # Testbench compilation failed
    echo "ERROR: Testbench compilation failed"
    exit 1
}

# Start simulation
echo "Starting simulation..."
# Load testbench for simulation
vsim -t ps work.traffic_light_fsm_tb

# Configure waveform display
echo "Configuring waveform display..."
# Add all testbench signals to wave
add wave -divider "Clock and Reset"
add wave -color yellow /traffic_light_fsm_tb/dut/i__clk_r
# Add reset signals to wave
add wave -color red /traffic_light_fsm_tb/dut/i__rst_async
add wave -color orange /traffic_light_fsm_tb/dut/i__rst_sync

# Add control signals
add wave -divider "Control Signals"
# Add enable and emergency signals
add wave -color cyan /traffic_light_fsm_tb/dut/i__enable
add wave -color magenta /traffic_light_fsm_tb/dut/i__emergency

# Add FSM internal signals
add wave -divider "FSM Internal Signals"
# Add state signals with custom formatting
add wave -color green -radix unsigned /traffic_light_fsm_tb/dut/s_current_state
add wave -color lightgreen -radix unsigned /traffic_light_fsm_tb/dut/s_next_state
# Add timer signals
add wave -color blue -radix unsigned /traffic_light_fsm_tb/dut/s_timer_count
add wave -color lightblue -radix unsigned /traffic_light_fsm_tb/dut/s_timer_max
# Add timer timeout signal
add wave -color purple /traffic_light_fsm_tb/dut/s_timer_timeout

# Add output signals
add wave -divider "Traffic Light Outputs"
# Add light outputs with appropriate colors
add wave -color red /traffic_light_fsm_tb/dut/o__red_light
add wave -color yellow /traffic_light_fsm_tb/dut/o__yellow_light
# Add green light output
add wave -color green /traffic_light_fsm_tb/dut/o__green_light

# Add status outputs
add wave -divider "Status Outputs"
# Add state encoding output
add wave -color gray -radix binary /traffic_light_fsm_tb/dut/o__current_state
add wave -color pink /traffic_light_fsm_tb/dut/o__state_changed

# Add testbench control signals
add wave -divider "Testbench Signals"
# Add test result counters
add wave -color darkgreen -radix unsigned /traffic_light_fsm_tb/s_test_pass_count
add wave -color darkred -radix unsigned /traffic_light_fsm_tb/s_test_fail_count
# Add test finished flag
add wave -color brown /traffic_light_fsm_tb/s_test_finished

# Configure wave window properties
configure wave -namecolwidth 250
# Set time column width
configure wave -valuecolwidth 100
configure wave -justifyvalue left
# Set signal name justification
configure wave -signalnamewidth 1
configure wave -snapdistance 10
# Set grid and cursor properties
configure wave -datasetprefix 0
configure wave -rowmargin 4
# Set waveform display properties
configure wave -childrowmargin 2
configure wave -gridoffset 0
# Set time display properties
configure wave -gridperiod 1
configure wave -griddelta 40

# Run simulation
echo "Running simulation..."
# Run for sufficient time to complete all tests
run 50us

# Check for simulation completion
echo "Checking simulation results..."
# Examine test results
examine /traffic_light_fsm_tb/s_test_pass_count
# Check for failed tests
examine /traffic_light_fsm_tb/s_test_fail_count

# Display test summary
if {[examine -radix unsigned /traffic_light_fsm_tb/s_test_fail_count] == 0} {
    # All tests passed
    echo "SUCCESS: All tests passed!"
} else {
    # Some tests failed
    echo "WARNING: Some tests failed - check transcript for details"
}

# Zoom to fit all simulation time
wave zoom full

# Optional: Save waveform configuration
echo "Saving waveform configuration..."
# Save wave configuration for future use
wave export -file traffic_light_fsm_wave.do

# Print completion message
echo "========================================================================"
echo "ModelSim VHDL simulation completed"
# Final status message
echo "Review waveforms and transcript for detailed results"
echo "========================================================================"

# Keep ModelSim open for waveform analysis
# Uncomment next line to close automatically
# quit -sim