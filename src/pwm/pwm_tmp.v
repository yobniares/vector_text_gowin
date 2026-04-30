//Copyright (C)2014-2026 Gowin Semiconductor Corporation.
//All rights reserved.
//File Title: Template file for instantiation
//Tool Version: V1.9.12.02_SP2 (64-bit)
//IP Version: 1.0
//Part Number: GW1NR-UV9QN88PC6/I5
//Device: GW1NR-9
//Device Version: C
//Created Time: Fri Apr 24 20:23:59 2026

//Change the instance name and port connections to the signal names
//--------Copy here to design--------

	PWM_Top your_instance_name(
		.fclk(fclk), //input fclk
		.pclk(pclk), //input pclk
		.pwm(pwm), //output pwm
		.pwm_en(pwm_en), //input pwm_en
		.up(up), //input up
		.down(down), //input down
		.duty_cycle(duty_cycle), //input [7:0] duty_cycle
		.duty_cycle_update(duty_cycle_update), //input duty_cycle_update
		.initial_cycle(initial_cycle), //input [7:0] initial_cycle
		.initial_duty_cycle(initial_duty_cycle), //input [7:0] initial_duty_cycle
		.initial_update(initial_update) //input initial_update
	);

//--------Copy end-------------------
