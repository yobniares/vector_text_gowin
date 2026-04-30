//Copyright (C)2014-2026 GOWIN Semiconductor Corporation.
//All rights reserved.
//File Title: Timing Constraints file
//Tool Version: V1.9.12.02_SP2 (64-bit) 
//Created Time: 2026-04-28 22:20:27
create_clock -name clk_27 -period 37.037 -waveform {0 18.518} [get_ports {clk_27}]
create_generated_clock -name clk_99 -source [get_ports {clk_27}] -master_clock clk_27 -divide_by 3 -multiply_by 11 [get_nets {clk_99}]
//create_generated_clock -name clk_45 -source [get_nets {clk_99}] -master_clock clk_99 -divide_by 2 [get_nets {clk_45}]
create_generated_clock -name clk_33 -source [get_nets {clk_99}] -master_clock clk_99 -divide_by 3 [get_nets {LCD_CLK}]
create_generated_clock -name psram_clk -source [get_nets {clk_99}] -master_clock clk_99 -divide_by 2 [get_nets {psram_clk_out}]