# ModelSim TCL Script for Verilog Traffic Light FSM Simulation
# File: modelsim_verilog_script.tcl
# Description: ModelSim simulation script for Verilog implementation
# Author: Peter Roy Ateshian
# Email: prateshi@gmail.com
# Phone: (415)-988-3465
# Date: 2025-01-22
# Version: 1.0.0
# Copyright (C) 2025 Peter Roy Ateshian. All rights reserved.

# Print script header
echo "========================================================================"
# Script identification
echo "ModelSim Verilog Simulation Script for Traffic Light FSM"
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
# Verilog work library creation
vlib work

# Map work library
echo "Mapping work library..."
# Map work to current directory
vmap work work

# Compile Verilog source files
echo "Compiling Verilog source files..."
# Compile DUT first (SystemVerilog features)
vlog -sv -work work ../verilog/traffic_light_fsm.v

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
echo "Compiling Verilog testbench..."
# Compile testbench with SystemVerilog
vlog -sv -work work ../verilog/traffic_light_fsm_tb.v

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
# Load testbench for simulation with timescale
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
add wave -color green -radix unsigned /traffic_light_fsm_tb/dut/current_state
add wave -color lightgreen -radix unsigned /traffic_light_fsm_tb/dut/next_state
# Add timer signals
add wave -color blue -radix unsigned /traffic_light_fsm_tb/dut/timer_count
add wave -color lightblue -radix unsigned /traffic_light_fsm_tb/dut/timer_max
# Add timer timeout signal
add wave -color purple /traffic_light_fsm_tb/dut/timer_timeout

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
add wave -color darkgreen -radix unsigned /traffic_light_fsm_tb/test_pass_count
add wave -color darkred -radix unsigned /traffic_light_fsm_tb/test_fail_count
# Add test finished flag
add wave -color brown /traffic_light_fsm_tb/test_finished
# Add cycle counter
add wave -color gray -radix unsigned /traffic_light_fsm_tb/cycle_count

# Add state parameter displays for reference
add wave -divider "State Constants"
# Add state constant values for debugging
add wave -color lightgray -radix binary /traffic_light_fsm_tb/ST_RED
add wave -color lightgray -radix binary /traffic_light_fsm_tb/ST_RED_YELLOW
# Add remaining state constants
add wave -color lightgray -radix binary /traffic_light_fsm_tb/ST_GREEN
add wave -color lightgray -radix binary /traffic_light_fsm_tb/ST_YELLOW

# Configure wave window properties
configure wave -namecolwidth 300
# Set time column width
configure wave -valuecolwidth 120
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

# Set up time format
configure wave -timelineunits ns

# Run simulation
echo "Running simulation..."
# Run for sufficient time to complete all tests
run 50us

# Check for simulation completion
echo "Checking simulation results..."
# Examine test results (Verilog integer format)
set pass_count [examine -radix unsigned /traffic_light_fsm_tb/test_pass_count]
# Check for failed tests
set fail_count [examine -radix unsigned /traffic_light_fsm_tb/test_fail_count]

# Display test summary with results
echo "Test Results Summary:"
echo "Tests Passed: $pass_count"
# Display fail count
echo "Tests Failed: $fail_count"

# Display final result
if {$fail_count == 0} {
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
wave export -file traffic_light_fsm_verilog_wave.do

# Generate VCD file analysis summary
echo "VCD file generated: traffic_light_fsm_tb.vcd"
# VCD usage information
echo "Use: gtkwave traffic_light_fsm_tb.vcd for external waveform analysis"

# Print completion message
echo "========================================================================"
echo "ModelSim Verilog simulation completed"
# Final status message
echo "Review waveforms and transcript for detailed results"
echo "Simulation time: [examine -time]"
# Print cycle information
echo "Total cycles simulated: [examine -radix unsigned /traffic_light_fsm_tb/cycle_count]"
echo "========================================================================"

# Keep ModelSim open for waveform analysis
# Uncomment next line to close automatically
# quit -sim