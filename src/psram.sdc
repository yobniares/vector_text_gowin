//Copyright (C)2014-2026 GOWIN Semiconductor Corporation.
//All rights reserved.
//File Title: Timing Constraints file
//Tool Version: V1.9.12.02 (64-bit) 
//Created Time: 2026-03-09 10:44:40
create_clock -name clk -period 20 -waveform {0 10} [get_ports {clk}]
create_clock -name clk_x1 -period 12.048 -waveform {0 6.024} [get_nets {clk_x1}]
create_clock -name clk_x2 -period 6.024 -waveform {0 3.012} [get_nets {memory_clk}]
set_clock_groups -asynchronous -group [get_clocks {clk_x1}] -group [get_clocks {clk_x2}]
