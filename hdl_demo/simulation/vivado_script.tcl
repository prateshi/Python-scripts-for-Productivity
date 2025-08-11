# Vivado 2022.2 TCL Script for Traffic Light FSM Synthesis and Simulation
# File: vivado_script.tcl
# Description: Complete Vivado flow for VHDL/Verilog traffic light FSM
# Author: Peter Roy Ateshian
# Email: prateshi@gmail.com
# Phone: (415)-988-3465
# Date: 2025-01-22
# Version: 1.0.0
# Copyright (C) 2025 Peter Roy Ateshian. All rights reserved.

# Script configuration variables
set project_name "traffic_light_fsm_project"
# Set target device (Zynq UltraScale+ example)
set target_device "xczu7ev-ffvc1156-2-e"
set hdl_language "MIXED"
# Set Vivado version requirement
set vivado_version "2022.2"

# Print script header
puts "========================================================================"
# Script identification
puts "Vivado 2022.2 TCL Script for Traffic Light FSM"
puts "Author: Peter Roy Ateshian - prateshi@gmail.com"
# Script version and device information
puts "Version: 1.0.0 - Date: 2025-01-22"
puts "Target Device: $target_device"
# Print HDL language setting
puts "HDL Language: $hdl_language"
puts "========================================================================"

# Check Vivado version compatibility
if {[version -short] != $vivado_version} {
    # Version warning message
    puts "WARNING: Script designed for Vivado $vivado_version, running on [version -short]"
    puts "Some features may not work as expected"
}

# Create new project
puts "Creating new Vivado project: $project_name"
# Create project with specified settings
create_project $project_name ./$project_name -part $target_device -force

# Set project properties
puts "Configuring project properties..."
# Set language and simulator
set_property target_language $hdl_language [current_project]
set_property simulator_language Mixed [current_project]
# Set default library and top module
set_property default_lib xil_defaultlib [current_project]

# Add VHDL source files
puts "Adding VHDL source files..."
# Add VHDL DUT to project
add_files -norecurse ../vhdl/traffic_light_fsm.vhd
# Set VHDL file properties
set_property file_type {VHDL 2008} [get_files ../vhdl/traffic_light_fsm.vhd]

# Add VHDL testbench
puts "Adding VHDL testbench..."
# Add VHDL testbench to simulation set
add_files -fileset sim_1 -norecurse ../vhdl/traffic_light_fsm_tb.vhd
# Set testbench file properties
set_property file_type {VHDL 2008} [get_files ../vhdl/traffic_light_fsm_tb.vhd]

# Add Verilog source files
puts "Adding Verilog source files..."
# Add Verilog DUT to project
add_files -norecurse ../verilog/traffic_light_fsm.v
# Set Verilog file properties
set_property file_type SystemVerilog [get_files ../verilog/traffic_light_fsm.v]

# Add Verilog testbench
puts "Adding Verilog testbench..."
# Add Verilog testbench to simulation set
add_files -fileset sim_1 -norecurse ../verilog/traffic_light_fsm_tb.v
# Set Verilog testbench properties
set_property file_type SystemVerilog [get_files ../verilog/traffic_light_fsm_tb.v]

# Update compile order
puts "Updating compile order..."
# Update compile order automatically
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# Set top module for synthesis (VHDL version)
puts "Setting top module for synthesis..."
# Set VHDL top module
set_property top traffic_light_fsm [current_fileset]

# Configure simulation settings
puts "Configuring simulation settings..."
# Set simulation top module to testbench
set_property top traffic_light_fsm_tb [get_filesets sim_1]
# Set simulation runtime
set_property -name {xsim.simulate.runtime} -value {50us} -objects [get_filesets sim_1]
# Enable waveform capture
set_property -name {xsim.simulate.wdb} -value {traffic_light_fsm_sim.wdb} -objects [get_filesets sim_1]

# Synthesis flow
puts "========================================================================"
# Starting synthesis
puts "Starting RTL Analysis and Synthesis..."
puts "========================================================================"

# Reset any previous synthesis runs
reset_run synth_1
# Launch synthesis
launch_runs synth_1 -jobs 4
# Wait for synthesis completion
wait_on_run synth_1

# Check synthesis results
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    # Synthesis failed
    puts "ERROR: Synthesis failed!"
    puts [get_property STATUS [get_runs synth_1]]
    # Exit on synthesis failure
    exit 1
} else {
    # Synthesis successful
    puts "SUCCESS: Synthesis completed successfully"
}

# Open synthesized design for analysis
puts "Opening synthesized design..."
# Open synthesized design
open_run synth_1 -name synth_1

# Generate synthesis reports
puts "Generating synthesis reports..."
# Create reports directory
file mkdir ./reports

# Generate utilization report
report_utilization -file ./reports/utilization.rpt
# Generate timing summary
report_timing_summary -file ./reports/timing_summary.rpt
# Generate power analysis
report_power -file ./reports/power.rpt

# Generate clock analysis
if {[llength [get_clocks]] > 0} {
    # Generate clock report if clocks exist
    report_clocks -file ./reports/clocks.rpt
}

# DRC (Design Rule Check)
puts "Running Design Rule Checks..."
# Run design rule check
report_drc -file ./reports/drc.rpt

# Print synthesis summary
puts "========================================================================"
# Synthesis results summary
puts "SYNTHESIS SUMMARY"
puts "========================================================================"

# Get and display utilization statistics
set lut_used [get_property USED [get_property PARENT [get_cells -filter {REF_NAME=~LUT*}]]]
# Get flip-flop utilization
set ff_used [get_property USED [get_property PARENT [get_cells -filter {REF_NAME=~FD*}]]]

# Display resource utilization
puts "LUTs Used: $lut_used"
puts "Flip-Flops Used: $ff_used"

# Calculate estimated power (if available)
if {[catch {get_property POWER [current_design]} power_estimate]} {
    # Power estimation not available
    puts "Power Estimate: Not available in this flow"
} else {
    # Display power estimate
    puts "Power Estimate: $power_estimate W"
}

# BLE (Basic Logic Element) estimation for reference
set ble_estimate [expr {$lut_used + $ff_used}]
# Display BLE count estimate
puts "Estimated BLE Count: $ble_estimate"

# Simulation flow
puts "========================================================================"
# Starting simulation
puts "Starting Behavioral Simulation..."
puts "========================================================================"

# Launch simulation
launch_simulation -mode behavioral

# Add simulation commands
puts "Configuring simulation waveforms..."
# Add all signals to waveform
add_wave {{/traffic_light_fsm_tb}}

# Run simulation for specified time
puts "Running simulation..."
# Run simulation to completion
run all

# Save waveform database
puts "Saving waveform database..."
# Save current waveform configuration
save_wave_config traffic_light_fsm_waves.wcfg

# Simulation result analysis
puts "Analyzing simulation results..."
# Check for simulation completion (implementation dependent)

# Implementation flow (optional - can be resource intensive)
set run_implementation [expr {[info exists ::env(RUN_IMPLEMENTATION)] ? $::env(RUN_IMPLEMENTATION) : "no"}]

if {$run_implementation == "yes"} {
    # Implementation flow requested
    puts "========================================================================"
    puts "Starting Implementation Flow..."
    # Implementation warning
    puts "WARNING: This may take significant time and resources"
    puts "========================================================================"
    
    # Reset implementation run
    reset_run impl_1
    # Launch implementation
    launch_runs impl_1 -jobs 4
    # Wait for implementation completion
    wait_on_run impl_1
    
    # Check implementation results
    if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
        # Implementation failed
        puts "ERROR: Implementation failed!"
        puts [get_property STATUS [get_runs impl_1]]
    } else {
        # Implementation successful
        puts "SUCCESS: Implementation completed successfully"
        
        # Generate implementation reports
        open_run impl_1
        # Generate final reports
        report_utilization -file ./reports/post_impl_utilization.rpt
        report_timing_summary -file ./reports/post_impl_timing.rpt
        # Generate final power report
        report_power -file ./reports/post_impl_power.rpt
    end
}

# Generate project summary
puts "========================================================================"
# Project completion summary
puts "VIVADO PROJECT SUMMARY"
puts "========================================================================"
puts "Project Name: $project_name"
# Display target device
puts "Target Device: $target_device"
puts "HDL Language: $hdl_language"
# Display file counts
puts "VHDL Files: [llength [get_files -filter {FILE_TYPE == {VHDL 2008}}]]"
puts "Verilog Files: [llength [get_files -filter {FILE_TYPE == SystemVerilog}]]"

# Display project location
puts "Project Location: [get_property DIRECTORY [current_project]]"
puts "Reports Location: ./reports/"

# Completion message
puts "========================================================================"
puts "Vivado script completed successfully"
# Final instructions
puts "Review reports in ./reports/ directory"
puts "Simulation waveforms available in traffic_light_fsm_waves.wcfg"
# Project access information
puts "Reopen project with: open_project $project_name/$project_name.xpr"
puts "========================================================================"

# Optional: Close project (uncomment to close automatically)
# close_project