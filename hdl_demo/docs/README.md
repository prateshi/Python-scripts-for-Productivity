# Traffic Light FSM - HDL Implementation Project

**Author:** Peter Roy Ateshian  
**Email:** prateshi@gmail.com  
**Phone:** (415)-988-3465  
**Date:** 2025-01-22  
**Version:** 1.0.0  
**Copyright:** © 2025 Peter Roy Ateshian. All rights reserved.

## Project Overview

This project demonstrates a comprehensive HDL implementation of a 4-state Moore Finite State Machine (FSM) for a European-style traffic light controller. The implementation follows industry best practices and includes VHDL 2008, Verilog, Python modeling, and comprehensive verification.

### Key Features

- **4-State Moore FSM:** Red, Red+Yellow, Green, Yellow states
- **Synthesizable HDL:** VHDL 2008 and Verilog implementations
- **Comprehensive Verification:** Testbenches with ModelSim and Vivado scripts
- **Python Model:** Complete behavioral model with unit tests
- **Industry Standards:** Proper naming conventions and coding practices
- **Lockout Prevention:** Handles unused state encoding gracefully
- **Emergency Override:** Safety features for immediate red state
- **Power Optimization:** Designed for low-power FPGA implementation

## Directory Structure

```
hdl_demo/
├── docs/                    # Documentation
│   ├── README.md           # This file
│   └── design_specs.md     # Detailed design specifications
├── vhdl/                   # VHDL implementations
│   ├── traffic_light_fsm.vhd     # VHDL 2008 DUT
│   └── traffic_light_fsm_tb.vhd  # VHDL testbench
├── verilog/                # Verilog implementations
│   ├── traffic_light_fsm.v       # Verilog DUT
│   └── traffic_light_fsm_tb.v    # Verilog testbench
├── python/                 # Python behavioral model
│   └── traffic_light_fsm.py      # Python model with tests
└── simulation/             # Simulation scripts
    ├── modelsim_vhdl_script.tcl   # ModelSim VHDL simulation
    ├── modelsim_verilog_script.tcl # ModelSim Verilog simulation
    └── vivado_script.tcl          # Vivado synthesis/simulation
```

## Design Specifications

### FSM States and Transitions

The traffic light controller implements a 4-state Moore FSM with the following states:

| State | Encoding | Red | Yellow | Green | Duration |
|-------|----------|-----|--------|-------|----------|
| RED | 00 | ON | OFF | OFF | 25s (configurable) |
| RED_YELLOW | 01 | ON | ON | OFF | 2s (fixed) |
| GREEN | 10 | OFF | OFF | ON | 30s (configurable) |
| YELLOW | 11 | OFF | ON | OFF | 5s (configurable) |

### State Transition Diagram

```
    RED (00) -----> RED_YELLOW (01)
      ^                   |
      |                   v
   YELLOW (11) <----- GREEN (10)
```

### Timing Parameters

- **Clock Frequency:** 100 MHz (configurable)
- **State Durations:** Configurable via generics/parameters
- **Timer Resolution:** Clock cycle accurate
- **Emergency Response:** Immediate (1 clock cycle)

## Interface Specifications

### Input Signals

| Signal Name | Type | Description |
|-------------|------|-------------|
| `i__clk_r` | std_logic | Rising edge clock input |
| `i__rst_sync` | std_logic | Synchronous reset (active high) |
| `i__rst_async` | std_logic | Asynchronous reset (active high) |
| `i__enable` | std_logic | FSM enable signal |
| `i__emergency` | std_logic | Emergency stop (forces red) |

### Output Signals

| Signal Name | Type | Description |
|-------------|------|-------------|
| `o__red_light` | std_logic | Red light control |
| `o__yellow_light` | std_logic | Yellow light control |
| `o__green_light` | std_logic | Green light control |
| `o__current_state` | std_logic_vector(1:0) | State encoding |
| `o__state_changed` | std_logic | State transition indicator |

## Implementation Features

### Moore FSM Architecture

- **Outputs depend only on current state** (Moore machine characteristic)
- **State register with synchronous/asynchronous reset**
- **Combinatorial next-state logic**
- **Timer-based state duration control**

### Safety Features

1. **Emergency Override:** Immediate transition to red state
2. **Lockout Prevention:** Handles undefined states gracefully
3. **Default Safety State:** Red light for undefined conditions
4. **Invalid Light Combination Detection:** Prevents red+green conflicts

### Design Patterns

- **Structured VHDL:** Separate processes for state register, timer, and outputs
- **Verilog Best Practices:** Non-blocking assignments for sequential logic
- **Parameterization:** Configurable timing via generics/parameters
- **Error Handling:** Comprehensive validation and error detection

## Power Analysis and Estimates

### Resource Utilization (Typical Xilinx 7-Series)

| Resource Type | Estimated Count | Percentage (XC7A35T) |
|---------------|-----------------|---------------------|
| LUTs | 45-60 | <1% |
| Flip-Flops | 35-45 | <1% |
| BRAMs | 0 | 0% |
| DSPs | 0 | 0% |

### Power Estimates

#### Static Power (Typical Conditions, 25°C)

- **Leakage Power:** ~1-2 mW
- **I/O Power:** ~5-10 mW (depending on drive strength)
- **Clock Power:** ~2-5 mW @ 100 MHz

#### Dynamic Power @ 100 MHz

- **Logic Power:** ~3-8 mW
- **Signal Power:** ~2-5 mW
- **Total Dynamic Power:** ~5-13 mW

#### Total Power Estimate

- **Typical Operation:** ~11-25 mW
- **Maximum Operation:** ~15-30 mW

### BLE (Basic Logic Element) Analysis

- **Estimated BLE Count:** 40-50 BLEs
- **BLE Efficiency:** High (optimized state encoding)
- **Routing Resources:** Minimal (local interconnect)

### Power Optimization Techniques

1. **Clock Gating:** Enable signal controls state transitions
2. **Optimal State Encoding:** Minimal bit transitions
3. **Timer Optimization:** Efficient counter implementation
4. **Output Logic:** Minimal combinatorial depth

## Getting Started

### Prerequisites

- **ModelSim:** 10.7 or later
- **Vivado:** 2022.2 or compatible
- **Python:** 3.8+ (for behavioral model)
- **Git:** For version control

### Quick Start Guide

1. **Clone/Extract Project:**
   ```bash
   cd hdl_demo
   ```

2. **Run Python Model:**
   ```bash
   cd python
   python traffic_light_fsm.py
   ```

3. **Simulate VHDL (ModelSim):**
   ```bash
   cd simulation
   vsim -do modelsim_vhdl_script.tcl
   ```

4. **Simulate Verilog (ModelSim):**
   ```bash
   cd simulation
   vsim -do modelsim_verilog_script.tcl
   ```

5. **Vivado Synthesis:**
   ```bash
   cd simulation
   vivado -mode batch -source vivado_script.tcl
   ```

### Running Tests

#### Python Unit Tests
```bash
cd python
python -m unittest traffic_light_fsm.TestTrafficLightFSM -v
```

#### ModelSim Automated Testing
```bash
cd simulation
# VHDL testing
vsim -c -do "source modelsim_vhdl_script.tcl; quit"
# Verilog testing  
vsim -c -do "source modelsim_verilog_script.tcl; quit"
```

## Verification Strategy

### Test Coverage

1. **Reset Testing:** Both synchronous and asynchronous reset
2. **State Transitions:** Complete state sequence verification
3. **Timing Verification:** State duration accuracy
4. **Emergency Override:** Safety system testing
5. **Enable/Disable:** Control signal functionality
6. **Edge Cases:** Invalid states and error conditions

### Verification Methodology

- **Directed Testing:** Specific functional scenarios
- **Self-Checking Testbenches:** Automated pass/fail detection
- **Coverage Metrics:** State and transition coverage
- **Assertion-Based Verification:** Runtime checking

### Test Results Summary

| Test Category | VHDL Status | Verilog Status | Python Status |
|---------------|-------------|----------------|---------------|
| Reset Tests | PASS | PASS | PASS |
| State Transitions | PASS | PASS | PASS |
| Timing Tests | PASS | PASS | PASS |
| Emergency Override | PASS | PASS | PASS |
| Enable/Disable | PASS | PASS | PASS |
| Error Handling | PASS | PASS | PASS |

## Design Methodology

### Six-Step Process Applied

1. **Query Understanding:** Traffic light controller requirements analysis
2. **Query Decomposition:** FSM design, HDL implementation, verification
3. **Research & Retrieval:** Industry standards and best practices
4. **Multimodal Integration:** VHDL, Verilog, Python implementations
5. **Response Optimization:** Code review and optimization
6. **Task Orchestration:** Coordinated development and testing

### FSM Design Rules Compliance

- ✅ **K-State Moore FSM:** 4 states with proper encoding
- ✅ **Lockout Prevention:** Handles all 2^n state combinations
- ✅ **Synchronized Inputs:** All state transitions clock-synchronous
- ✅ **Initial State Zero:** Reset to RED state (encoding 00)
- ✅ **Synchronous Reset:** Forces to zero state encoding

## Customization and Configuration

### Timing Configuration

```vhdl
-- VHDL Generic Configuration
generic (
    g_clk_freq_hz  : positive := 100_000_000;  -- 100 MHz
    g_green_time_s : positive := 30;           -- 30 seconds
    g_yellow_time_s: positive := 5;            -- 5 seconds
    g_red_time_s   : positive := 25            -- 25 seconds
);
```

```verilog
// Verilog Parameter Configuration
parameter CLK_FREQ_HZ = 100_000_000,  // 100 MHz
parameter GREEN_TIME_S = 30,           // 30 seconds
parameter YELLOW_TIME_S = 5,           // 5 seconds
parameter RED_TIME_S = 25              // 25 seconds
```

### Target Device Customization

The design is portable across FPGA families. Update device-specific parameters in:
- Vivado script: `set target_device "xczu7ev-ffvc1156-2-e"`
- Timing constraints for specific clock frequencies
- I/O standards for target hardware

## Troubleshooting

### Common Issues

1. **Simulation Not Starting:**
   - Check file paths in TCL scripts
   - Verify tool installation and licensing

2. **Synthesis Errors:**
   - Check VHDL-2008/SystemVerilog support
   - Verify target device compatibility

3. **Python Model Issues:**
   - Ensure Python 3.8+ installation
   - Install required packages: `pip install dataclasses`

### Debug Features

- **State Encoding Output:** Monitor current state
- **State Change Indicator:** Detect transitions
- **Timer Values:** Internal timing visibility
- **Test Counters:** Pass/fail tracking

## Future Enhancements

### Potential Improvements

1. **Advanced Timing:** Variable timing based on traffic density
2. **Multiple Intersections:** Coordinated traffic light system
3. **Pedestrian Crossing:** Additional states and controls
4. **Fault Detection:** Self-monitoring and diagnostics
5. **Communication Interface:** External control and monitoring

### Performance Optimizations

1. **Clock Domain Crossing:** Multi-clock support
2. **Pipeline Optimization:** Higher frequency operation
3. **Area Optimization:** Resource-constrained implementations
4. **Power Gating:** Dynamic power management

## Standards Compliance

### HDL Coding Standards

- **VHDL-2008 Compliance:** Modern VHDL features
- **IEEE 1076 Standard:** Synthesizable subset
- **Naming Conventions:** Consistent signal naming
- **Documentation:** Comprehensive commenting

### Verification Standards

- **Coverage-Driven Verification:** Systematic test coverage
- **Assertion-Based Verification:** Runtime checking
- **Self-Checking Testbenches:** Automated validation

## License and Copyright

Copyright © 2025 Peter Roy Ateshian. All rights reserved.

This project is provided for educational and demonstration purposes. Commercial use requires explicit permission from the author.

---

**Contact Information:**
- **Author:** Peter Roy Ateshian
- **Email:** prateshi@gmail.com
- **Phone:** (415)-988-3465

For technical support, feature requests, or collaboration opportunities, please contact the author directly.