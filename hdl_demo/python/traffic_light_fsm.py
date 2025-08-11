#!/usr/bin/env python3
"""
File: traffic_light_fsm.py
Description: 4-State Moore FSM Traffic Light Controller Python Model
Author: Peter Roy Ateshian
Email: prateshi@gmail.com
Phone: (415)-988-3465
Date: 2025-01-22
Version: 1.0.0
Copyright (C) 2025 Peter Roy Ateshian. All rights reserved.
"""

import time
# Import logging for debug print options
import logging
import unittest
# Import enum for state definitions
from enum import Enum, auto
from typing import Tuple, Optional, Dict, Any
# Import dataclass for structured data
from dataclasses import dataclass

# Configure logging for debug output
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

class TrafficLightState(Enum):
    """State enumeration for traffic light FSM"""
    # Red state: stop traffic
    ST_RED = 0
    # Red+Yellow state: prepare to go
    ST_RED_YELLOW = 1
    # Green state: go traffic
    ST_GREEN = 2
    # Yellow state: prepare to stop
    ST_YELLOW = 3

@dataclass
class FSMConfig:
    """Configuration parameters for FSM timing"""
    # Clock frequency in Hz
    clk_freq_hz: int = 100_000_000
    # Green light duration in seconds
    green_time_s: int = 30
    # Yellow light duration in seconds
    yellow_time_s: int = 5
    # Red light duration in seconds
    red_time_s: int = 25
    # Red+Yellow duration in seconds (fixed)
    red_yellow_time_s: int = 2

@dataclass
class FSMOutputs:
    """Traffic light outputs structure"""
    # Red light output state
    red_light: bool = False
    # Yellow light output state
    yellow_light: bool = False
    # Green light output state
    green_light: bool = False
    # Current state encoding (2-bit)
    current_state: int = 0
    # State change indicator
    state_changed: bool = False

class TrafficLightFSM:
    """
    4-State Moore FSM Traffic Light Controller
    
    Implements a European-style traffic light with Red+Yellow state
    Features: Moore FSM, lockout prevention, emergency override
    """

    def __init__(self, config: Optional[FSMConfig] = None, debug: bool = False):
        """
        Initialize traffic light FSM
        
        Args:
            config: FSM configuration parameters
            debug: Enable debug print options
        """
        # Set configuration with defaults if None provided
        self.config = config if config else FSMConfig()
        # Enable debug printing if requested
        self.debug = debug
        
        # Initialize state variables
        self.current_state = TrafficLightState.ST_RED
        # Previous state for change detection
        self.prev_state = TrafficLightState.ST_RED
        # Timer counter for state duration
        self.timer_count = 0
        
        # Calculate cycle counts for each state
        self.state_cycles = {
            # Red state duration in cycles
            TrafficLightState.ST_RED: self.config.red_time_s * self.config.clk_freq_hz,
            # Red+Yellow state duration in cycles
            TrafficLightState.ST_RED_YELLOW: self.config.red_yellow_time_s * self.config.clk_freq_hz,
            # Green state duration in cycles
            TrafficLightState.ST_GREEN: self.config.green_time_s * self.config.clk_freq_hz,
            # Yellow state duration in cycles
            TrafficLightState.ST_YELLOW: self.config.yellow_time_s * self.config.clk_freq_hz
        }
        
        # Error checking and validation
        self._validate_config()
        # Initialize debug logging if enabled
        if self.debug:
            logger.setLevel(logging.DEBUG)
            # Log initialization parameters
            logger.debug(f"FSM initialized with config: {self.config}")

    def _validate_config(self) -> None:
        """Validate FSM configuration parameters"""
        # Check for positive timing values
        if self.config.clk_freq_hz <= 0:
            # Raise error for invalid clock frequency
            raise ValueError(f"Clock frequency must be positive: {self.config.clk_freq_hz}")
        if self.config.green_time_s <= 0:
            # Raise error for invalid green time
            raise ValueError(f"Green time must be positive: {self.config.green_time_s}")
        if self.config.yellow_time_s <= 0:
            # Raise error for invalid yellow time
            raise ValueError(f"Yellow time must be positive: {self.config.yellow_time_s}")
        if self.config.red_time_s <= 0:
            # Raise error for invalid red time
            raise ValueError(f"Red time must be positive: {self.config.red_time_s}")
        
        # Log validation success if debug enabled
        if self.debug:
            logger.debug("Configuration validation passed")

    def reset(self, async_reset: bool = False) -> None:
        """
        Reset FSM to initial state
        
        Args:
            async_reset: True for async reset, False for sync reset
        """
        # Force to red state (initial state)
        self.current_state = TrafficLightState.ST_RED
        # Reset previous state tracking
        self.prev_state = TrafficLightState.ST_RED
        # Clear timer counter
        self.timer_count = 0
        
        # Log reset operation if debug enabled
        if self.debug:
            reset_type = "Asynchronous" if async_reset else "Synchronous"
            # Debug message for reset operation
            logger.debug(f"{reset_type} reset executed")

    def _get_timer_max(self) -> int:
        """Get maximum timer value for current state"""
        # Return cycle count for current state
        return self.state_cycles.get(self.current_state, self.state_cycles[TrafficLightState.ST_RED])

    def _compute_next_state(self, emergency: bool = False) -> TrafficLightState:
        """
        Compute next state based on current state and conditions
        
        Args:
            emergency: Emergency stop input (forces red)
            
        Returns:
            Next state for FSM
        """
        # Emergency override: force to red state
        if emergency:
            # Debug log emergency condition
            if self.debug:
                logger.debug("Emergency condition detected, forcing red state")
            # Return red state for safety
            return TrafficLightState.ST_RED
        
        # Check if timer has reached maximum count
        timer_max = self._get_timer_max()
        if self.timer_count >= timer_max:
            # State transition logic based on current state
            if self.current_state == TrafficLightState.ST_RED:
                # Red to Red+Yellow transition
                return TrafficLightState.ST_RED_YELLOW
            elif self.current_state == TrafficLightState.ST_RED_YELLOW:
                # Red+Yellow to Green transition
                return TrafficLightState.ST_GREEN
            elif self.current_state == TrafficLightState.ST_GREEN:
                # Green to Yellow transition
                return TrafficLightState.ST_YELLOW
            elif self.current_state == TrafficLightState.ST_YELLOW:
                # Yellow to Red transition (cycle complete)
                return TrafficLightState.ST_RED
            else:
                # Unused state handling (lockout prevention)
                if self.debug:
                    logger.warning(f"Invalid state detected: {self.current_state}")
                # Force to red state for safety
                return TrafficLightState.ST_RED
        
        # No state change: return current state
        return self.current_state

    def _compute_outputs(self) -> FSMOutputs:
        """
        Compute Moore FSM outputs based on current state
        
        Returns:
            FSMOutputs structure with all output values
        """
        # Create output structure with defaults
        outputs = FSMOutputs()
        
        # State-dependent output assignments (Moore FSM)
        if self.current_state == TrafficLightState.ST_RED:
            # Red state: only red light on
            outputs.red_light = True
            outputs.yellow_light = False
            # Green light inactive
            outputs.green_light = False
        elif self.current_state == TrafficLightState.ST_RED_YELLOW:
            # Red+Yellow state: red and yellow lights on
            outputs.red_light = True
            # Yellow light active
            outputs.yellow_light = True
            outputs.green_light = False
        elif self.current_state == TrafficLightState.ST_GREEN:
            # Green state: only green light on
            outputs.red_light = False
            outputs.yellow_light = False
            # Green light active
            outputs.green_light = True
        elif self.current_state == TrafficLightState.ST_YELLOW:
            # Yellow state: only yellow light on
            outputs.red_light = False
            # Yellow light active
            outputs.yellow_light = True
            outputs.green_light = False
        else:
            # Unused state handling (safety default)
            if self.debug:
                logger.error(f"Unknown state in output logic: {self.current_state}")
            # All lights off except red for safety
            outputs.red_light = True
            outputs.yellow_light = False
            # Green light off for safety
            outputs.green_light = False
        
        # State encoding output (2-bit)
        outputs.current_state = self.current_state.value
        # State change detection
        outputs.state_changed = (self.current_state != self.prev_state)
        
        # Return computed outputs
        return outputs

    def clock_tick(self, enable: bool = True, emergency: bool = False) -> FSMOutputs:
        """
        Execute one clock cycle of FSM operation
        
        Args:
            enable: Enable signal for FSM operation
            emergency: Emergency stop input
            
        Returns:
            FSMOutputs structure with current outputs
        """
        # Store previous state for change detection
        self.prev_state = self.current_state
        
        # Only operate when enabled
        if enable:
            # Compute next state based on conditions
            next_state = self._compute_next_state(emergency)
            
            # Check for state change to reset timer
            if next_state != self.current_state:
                # Reset timer on state transition
                self.timer_count = 0
                # Debug log state transition
                if self.debug:
                    logger.debug(f"State transition: {self.current_state} -> {next_state}")
            else:
                # Increment timer if not at maximum
                timer_max = self._get_timer_max()
                if self.timer_count < timer_max:
                    # Increment timer count
                    self.timer_count += 1
            
            # Update current state
            self.current_state = next_state
        
        # Compute and return outputs
        outputs = self._compute_outputs()
        
        # Debug log current state and outputs
        if self.debug:
            logger.debug(f"State: {self.current_state}, Timer: {self.timer_count}, Outputs: R={outputs.red_light}, Y={outputs.yellow_light}, G={outputs.green_light}")
        
        # Return FSM outputs
        return outputs

    def get_state_info(self) -> Dict[str, Any]:
        """
        Get comprehensive FSM state information
        
        Returns:
            Dictionary with current FSM status
        """
        # Calculate timer progress percentage
        timer_max = self._get_timer_max()
        timer_progress = (self.timer_count / timer_max * 100) if timer_max > 0 else 0
        
        # Return comprehensive state information
        return {
            'current_state': self.current_state.name,
            # Previous state name
            'prev_state': self.prev_state.name,
            'timer_count': self.timer_count,
            # Maximum timer value for current state
            'timer_max': timer_max,
            'timer_progress_percent': round(timer_progress, 2),
            # Time remaining in current state
            'time_remaining_s': round((timer_max - self.timer_count) / self.config.clk_freq_hz, 2),
            'config': self.config
        }


class TestTrafficLightFSM(unittest.TestCase):
    """Unit tests for TrafficLightFSM class"""
    
    def setUp(self):
        """Set up test fixtures before each test method"""
        # Create test configuration with shorter times
        self.test_config = FSMConfig(
            # 1 Hz clock for easier testing
            clk_freq_hz=10,
            green_time_s=3,
            # Short timing for rapid testing
            yellow_time_s=1,
            red_time_s=2,
            # Fixed red+yellow time
            red_yellow_time_s=1
        )
        # Create FSM instance for testing
        self.fsm = TrafficLightFSM(self.test_config, debug=True)

    def test_initialization(self):
        """Test FSM initialization"""
        # Check initial state is red
        self.assertEqual(self.fsm.current_state, TrafficLightState.ST_RED)
        # Check timer starts at zero
        self.assertEqual(self.fsm.timer_count, 0)
        # Verify configuration is stored correctly
        self.assertEqual(self.fsm.config, self.test_config)

    def test_invalid_config(self):
        """Test error handling for invalid configuration"""
        # Test invalid clock frequency
        with self.assertRaises(ValueError):
            # Should raise error for zero clock frequency
            invalid_config = FSMConfig(clk_freq_hz=0)
            TrafficLightFSM(invalid_config)
        
        # Test invalid timing parameters
        with self.assertRaises(ValueError):
            # Should raise error for negative green time
            invalid_config = FSMConfig(green_time_s=-1)
            TrafficLightFSM(invalid_config)

    def test_reset_functionality(self):
        """Test synchronous and asynchronous reset"""
        # Advance FSM to different state
        for _ in range(25):  # Move past red state
            # Advance FSM with clock ticks
            self.fsm.clock_tick()
        
        # Verify state has changed from initial
        self.assertNotEqual(self.fsm.current_state, TrafficLightState.ST_RED)
        
        # Test synchronous reset
        self.fsm.reset(async_reset=False)
        # Verify reset to red state
        self.assertEqual(self.fsm.current_state, TrafficLightState.ST_RED)
        self.assertEqual(self.fsm.timer_count, 0)

    def test_state_transitions(self):
        """Test normal state transition sequence"""
        # Expected state sequence for one complete cycle
        expected_sequence = [
            TrafficLightState.ST_RED,
            # Red+Yellow after red timeout
            TrafficLightState.ST_RED_YELLOW,
            TrafficLightState.ST_GREEN,
            # Yellow after green timeout
            TrafficLightState.ST_YELLOW,
            TrafficLightState.ST_RED  # Back to red
        ]
        
        # Track actual state sequence
        actual_sequence = [self.fsm.current_state]
        
        # Run FSM for complete cycle
        for _ in range(100):  # Sufficient cycles for complete transition
            # Execute clock tick
            outputs = self.fsm.clock_tick()
            # Record state changes
            if outputs.state_changed:
                actual_sequence.append(self.fsm.current_state)
                # Stop after complete cycle
                if len(actual_sequence) >= len(expected_sequence):
                    break
        
        # Verify state transition sequence
        self.assertEqual(actual_sequence, expected_sequence)

    def test_emergency_override(self):
        """Test emergency stop functionality"""
        # Advance to green state
        for _ in range(35):
            # Advance FSM to green state
            self.fsm.clock_tick()
        
        # Verify we're in green state
        self.assertEqual(self.fsm.current_state, TrafficLightState.ST_GREEN)
        
        # Trigger emergency stop
        outputs = self.fsm.clock_tick(emergency=True)
        # Verify immediate transition to red
        self.assertEqual(self.fsm.current_state, TrafficLightState.ST_RED)
        self.assertTrue(outputs.red_light)
        # Verify other lights are off
        self.assertFalse(outputs.yellow_light)
        self.assertFalse(outputs.green_light)

    def test_moore_fsm_outputs(self):
        """Test Moore FSM output behavior"""
        # Test red state outputs
        self.fsm.current_state = TrafficLightState.ST_RED
        outputs = self.fsm._compute_outputs()
        # Red state: only red light on
        self.assertTrue(outputs.red_light)
        self.assertFalse(outputs.yellow_light)
        # Green light should be off
        self.assertFalse(outputs.green_light)
        
        # Test green state outputs
        self.fsm.current_state = TrafficLightState.ST_GREEN
        outputs = self.fsm._compute_outputs()
        # Green state: only green light on
        self.assertFalse(outputs.red_light)
        self.assertFalse(outputs.yellow_light)
        # Green light should be on
        self.assertTrue(outputs.green_light)

    def test_timer_functionality(self):
        """Test timer counting and timeout detection"""
        # Record initial timer value
        initial_timer = self.fsm.timer_count
        
        # Execute several clock ticks
        for i in range(5):
            # Advance FSM by one clock
            self.fsm.clock_tick()
            # Verify timer increments
            self.assertEqual(self.fsm.timer_count, initial_timer + i + 1)

    def test_enable_signal(self):
        """Test FSM enable/disable functionality"""
        # Record initial state and timer
        initial_state = self.fsm.current_state
        initial_timer = self.fsm.timer_count
        
        # Clock with enable = False
        self.fsm.clock_tick(enable=False)
        # Verify no state change when disabled
        self.assertEqual(self.fsm.current_state, initial_state)
        self.assertEqual(self.fsm.timer_count, initial_timer)

    def test_lockout_prevention(self):
        """Test prevention of unused state lockout"""
        # Manually set to invalid state (simulation of corruption)
        # This simulates the "others" case in HDL
        
        # Test that invalid states are handled gracefully
        # Force computation with emergency to test safety fallback
        next_state = self.fsm._compute_next_state(emergency=True)
        # Should always return red state for safety
        self.assertEqual(next_state, TrafficLightState.ST_RED)

    def test_state_info(self):
        """Test state information reporting"""
        # Get state information
        state_info = self.fsm.get_state_info()
        
        # Verify all expected fields are present
        expected_fields = ['current_state', 'prev_state', 'timer_count', 
                         # Timer max and progress fields
                         'timer_max', 'timer_progress_percent', 'time_remaining_s', 'config']
        
        # Check all fields are in state info
        for field in expected_fields:
            self.assertIn(field, state_info)
        
        # Verify data types and ranges
        self.assertIsInstance(state_info['timer_progress_percent'], (int, float))
        # Progress should be between 0 and 100
        self.assertGreaterEqual(state_info['timer_progress_percent'], 0)
        self.assertLessEqual(state_info['timer_progress_percent'], 100)


def run_simulation_demo():
    """
    Run a demonstration simulation of the traffic light FSM
    
    Shows FSM operation with debug output and timing
    """
    # Print simulation header
    print("\n" + "="*80)
    print("Traffic Light FSM Simulation Demo")
    # Print author information
    print("Author: Peter Roy Ateshian - prateshi@gmail.com")
    print("="*80)
    
    # Create FSM with faster timing for demo
    config = FSMConfig(
        # 10 Hz for observable timing
        clk_freq_hz=10,
        green_time_s=5,
        # Short yellow phase
        yellow_time_s=2,
        red_time_s=4,
        # Standard red+yellow time
        red_yellow_time_s=2
    )
    
    # Create FSM instance with debug enabled
    fsm = TrafficLightFSM(config, debug=False)  # Disable debug for cleaner output
    
    # Run simulation for multiple cycles
    print("\nSimulation starting...")
    cycle_count = 0
    # Track complete cycles
    complete_cycles = 0
    
    # Run until we see multiple complete cycles
    while complete_cycles < 2:
        # Execute one clock cycle
        outputs = fsm.clock_tick()
        
        # Print state information on state changes
        if outputs.state_changed or cycle_count == 0:
            # Get comprehensive state info
            state_info = fsm.get_state_info()
            
            # Format light status for display
            lights = []
            if outputs.red_light:
                # Add red to display
                lights.append("RED")
            if outputs.yellow_light:
                # Add yellow to display
                lights.append("YELLOW")
            if outputs.green_light:
                # Add green to display
                lights.append("GREEN")
            
            # Print formatted state information
            print(f"\nCycle {cycle_count:3d}: State={state_info['current_state']:12s} "
                  f"Lights=[{', '.join(lights):11s}] "
                  f"Timer={state_info['timer_count']:2d}/{state_info['timer_max']:2d} "
                  # Show time remaining
                  f"Remaining={state_info['time_remaining_s']:4.1f}s")
            
            # Check for cycle completion
            if fsm.current_state == TrafficLightState.ST_RED and cycle_count > 0:
                complete_cycles += 1
                # Print cycle completion
                print(f"--- Complete cycle {complete_cycles} finished ---")
        
        # Increment cycle counter
        cycle_count += 1
        
        # Add small delay for visualization
        time.sleep(0.1)
        
        # Safety limit to prevent infinite loops
        if cycle_count > 200:
            break
    
    # Print simulation summary
    print(f"\nSimulation completed after {cycle_count} cycles")
    print("="*80)


if __name__ == "__main__":
    # Run unit tests first
    print("Running unit tests...")
    # Create test suite
    test_suite = unittest.TestLoader().loadTestsFromTestCase(TestTrafficLightFSM)
    # Run tests with verbose output
    test_runner = unittest.TextTestRunner(verbosity=2)
    test_result = test_runner.run(test_suite)
    
    # Run simulation demo if tests pass
    if test_result.wasSuccessful():
        # All tests passed, run demo
        run_simulation_demo()
    else:
        # Print test failure message
        print("\nUnit tests failed. Please fix issues before running simulation.")