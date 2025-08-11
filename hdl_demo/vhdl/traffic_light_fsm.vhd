--------------------------------------------------------------------------------
-- File: traffic_light_fsm.vhd
-- Description: 4-State Moore FSM Traffic Light Controller
-- Author: Peter Roy Ateshian
-- Email: prateshi@gmail.com
-- Phone: (415)-988-3465
-- Date: 2025-01-22
-- Version: 1.0.0
-- Copyright (C) 2025 Peter Roy Ateshian. All rights reserved.
--------------------------------------------------------------------------------

library ieee;
-- Standard IEEE libraries for synthesis
use ieee.std_logic_1164.all;
-- Numeric standard for arithmetic operations
use ieee.numeric_std.all;

entity traffic_light_fsm is
    -- Generic parameters for timing configuration
    generic (
        -- Clock frequency in Hz (default 100MHz)
        g_clk_freq_hz : positive := 100_000_000;
        -- Green light duration in seconds
        g_green_time_s : positive := 30;
        -- Yellow light duration in seconds  
        g_yellow_time_s : positive := 5;
        -- Red light duration in seconds
        g_red_time_s : positive := 25
    );
    -- Entity port declarations following naming conventions
    port (
        -- Clock input: rising edge active
        i__clk_r : in std_logic;
        -- Synchronous reset: active high
        i__rst_sync : in std_logic;
        -- Asynchronous reset: active high
        i__rst_async : in std_logic;
        -- Enable signal for FSM operation
        i__enable : in std_logic;
        -- Emergency stop input (forces red)
        i__emergency : in std_logic;
        -- Traffic light outputs (3-bit RGB)
        o__red_light : out std_logic;
        -- Green light output
        o__yellow_light : out std_logic;
        -- Yellow light output  
        o__green_light : out std_logic;
        -- Current state output for debugging
        o__current_state : out std_logic_vector(1 downto 0);
        -- State transition indicator
        o__state_changed : out std_logic
    );
end entity traffic_light_fsm;

architecture rtl of traffic_light_fsm is
    
    -- State type definition for Moore FSM (4 states = 2^2)
    type t_state is (ST_RED, ST_RED_YELLOW, ST_GREEN, ST_YELLOW);
    -- Current state register
    signal s_current_state : t_state := ST_RED;
    -- Next state combinatorial signal  
    signal s_next_state : t_state;
    
    -- Timer counter for state duration control
    signal s_timer_count : unsigned(31 downto 0) := (others => '0');
    -- Maximum count value for current state
    signal s_timer_max : unsigned(31 downto 0);
    -- Timer timeout flag
    signal s_timer_timeout : std_logic;
    -- Previous state for change detection
    signal s_prev_state : t_state := ST_RED;
    
    -- Constants for timer calculations
    constant c_red_cycles : unsigned(31 downto 0) := 
        -- Red state duration in clock cycles
        to_unsigned(g_red_time_s * g_clk_freq_hz, 32);
    constant c_red_yellow_cycles : unsigned(31 downto 0) := 
        -- Red+Yellow state duration in clock cycles (2 seconds)
        to_unsigned(2 * g_clk_freq_hz, 32);
    constant c_green_cycles : unsigned(31 downto 0) := 
        -- Green state duration in clock cycles
        to_unsigned(g_green_time_s * g_clk_freq_hz, 32);
    constant c_yellow_cycles : unsigned(31 downto 0) := 
        -- Yellow state duration in clock cycles
        to_unsigned(g_yellow_time_s * g_clk_freq_hz, 32);

begin

    -- State register process: synchronous reset and asynchronous reset
    proc_state_reg : process(i__clk_r, i__rst_async)
    begin
        -- Asynchronous reset takes priority
        if i__rst_async = '1' then
            -- Force to initial state on async reset
            s_current_state <= ST_RED;
            -- Reset previous state tracking
            s_prev_state <= ST_RED;
        -- Rising edge clock with synchronous operations
        elsif rising_edge(i__clk_r) then
            -- Synchronous reset check
            if i__rst_sync = '1' then
                -- Force to initial state on sync reset
                s_current_state <= ST_RED;
                -- Reset previous state tracking
                s_prev_state <= ST_RED;
            -- Normal operation when enabled
            elsif i__enable = '1' then
                -- Update current state from next state
                s_current_state <= s_next_state;
                -- Track previous state for change detection
                s_prev_state <= s_current_state;
            end if;
        end if;
    end process proc_state_reg;

    -- Timer process: counts clock cycles for state timing
    proc_timer : process(i__clk_r, i__rst_async)
    begin
        -- Asynchronous reset clears timer
        if i__rst_async = '1' then
            -- Clear timer counter on async reset
            s_timer_count <= (others => '0');
        -- Rising edge clock operations
        elsif rising_edge(i__clk_r) then
            -- Synchronous reset clears timer
            if i__rst_sync = '1' then
                -- Clear timer counter on sync reset
                s_timer_count <= (others => '0');
            -- Timer operation when enabled
            elsif i__enable = '1' then
                -- Check for state change to reset timer
                if s_current_state /= s_prev_state then
                    -- Reset timer on state transition
                    s_timer_count <= (others => '0');
                -- Normal timer increment
                elsif s_timer_timeout = '0' then
                    -- Increment timer until timeout
                    s_timer_count <= s_timer_count + 1;
                end if;
            end if;
        end if;
    end process proc_timer;

    -- Timer max value selection based on current state
    proc_timer_max : process(s_current_state)
    begin
        -- Default timer max value
        s_timer_max <= c_red_cycles;
        -- State-dependent timer maximum values
        case s_current_state is
            -- Red state timing
            when ST_RED =>
                -- Set timer max for red duration
                s_timer_max <= c_red_cycles;
            -- Red+Yellow state timing  
            when ST_RED_YELLOW =>
                -- Set timer max for red+yellow duration
                s_timer_max <= c_red_yellow_cycles;
            -- Green state timing
            when ST_GREEN =>
                -- Set timer max for green duration
                s_timer_max <= c_green_cycles;
            -- Yellow state timing
            when ST_YELLOW =>
                -- Set timer max for yellow duration
                s_timer_max <= c_yellow_cycles;
            -- Default case for unused states (lockout prevention)
            when others =>
                -- Force to red state duration for safety
                s_timer_max <= c_red_cycles;
        end case;
    end process proc_timer_max;

    -- Timer timeout detection
    s_timer_timeout <= '1' when s_timer_count >= s_timer_max else '0';

    -- Next state logic: Moore FSM combinatorial logic
    proc_next_state : process(s_current_state, s_timer_timeout, i__emergency)
    begin
        -- Default next state assignment
        s_next_state <= s_current_state;
        -- Emergency override: force to red state
        if i__emergency = '1' then
            -- Emergency condition forces red state
            s_next_state <= ST_RED;
        -- Normal state transitions on timeout
        elsif s_timer_timeout = '1' then
            -- State transition logic
            case s_current_state is
                -- Red to Red+Yellow transition
                when ST_RED =>
                    -- Transition to red+yellow state
                    s_next_state <= ST_RED_YELLOW;
                -- Red+Yellow to Green transition
                when ST_RED_YELLOW =>
                    -- Transition to green state
                    s_next_state <= ST_GREEN;
                -- Green to Yellow transition
                when ST_GREEN =>
                    -- Transition to yellow state
                    s_next_state <= ST_YELLOW;
                -- Yellow to Red transition (cycle complete)
                when ST_YELLOW =>
                    -- Transition back to red state
                    s_next_state <= ST_RED;
                -- Unused state handling (lockout prevention)
                when others =>
                    -- Force to red state for safety
                    s_next_state <= ST_RED;
            end case;
        end if;
    end process proc_next_state;

    -- Output logic: Moore FSM outputs depend only on current state
    proc_outputs : process(s_current_state)
    begin
        -- Default output assignments (all lights off)
        o__red_light <= '0';
        o__yellow_light <= '0';
        -- Default green light off
        o__green_light <= '0';
        
        -- State-dependent output assignments
        case s_current_state is
            -- Red state: only red light on
            when ST_RED =>
                -- Red light active
                o__red_light <= '1';
                o__yellow_light <= '0';
                -- Green light inactive
                o__green_light <= '0';
            -- Red+Yellow state: red and yellow lights on  
            when ST_RED_YELLOW =>
                -- Red light active
                o__red_light <= '1';
                -- Yellow light active
                o__yellow_light <= '1';
                o__green_light <= '0';
            -- Green state: only green light on
            when ST_GREEN =>
                o__red_light <= '0';
                -- Yellow light inactive
                o__yellow_light <= '0';
                -- Green light active
                o__green_light <= '1';
            -- Yellow state: only yellow light on
            when ST_YELLOW =>
                o__red_light <= '0';
                -- Yellow light active
                o__yellow_light <= '1';
                o__green_light <= '0';
            -- Unused state handling (safety default)
            when others =>
                -- All lights off for undefined states
                o__red_light <= '1';  -- Default to red for safety
                o__yellow_light <= '0';
                -- Green light off for safety
                o__green_light <= '0';
        end case;
    end process proc_outputs;

    -- State encoding for debugging output (2-bit encoding)
    proc_state_encoding : process(s_current_state)
    begin
        -- Default state encoding
        o__current_state <= "00";
        -- State-to-binary encoding
        case s_current_state is
            -- Red state encoded as 00
            when ST_RED =>
                -- Binary encoding for red state
                o__current_state <= "00";
            -- Red+Yellow state encoded as 01  
            when ST_RED_YELLOW =>
                -- Binary encoding for red+yellow state
                o__current_state <= "01";
            -- Green state encoded as 10
            when ST_GREEN =>
                -- Binary encoding for green state
                o__current_state <= "10";
            -- Yellow state encoded as 11
            when ST_YELLOW =>
                -- Binary encoding for yellow state
                o__current_state <= "11";
            -- Unused state safety encoding
            when others =>
                -- Default encoding for safety
                o__current_state <= "00";
        end case;
    end process proc_state_encoding;

    -- State change detection output
    o__state_changed <= '1' when s_current_state /= s_prev_state else '0';

end architecture rtl;