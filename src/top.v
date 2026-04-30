module top (
input wire btn,
input wire clk_27,
input wire uart_rx,

	output			LCD_CLK,
	output			LCD_HYNC,
	output			LCD_SYNC,
	output			LCD_DEN,
	output	[4:0]	LCD_R,
	output	[5:0]	LCD_G,
	output	[4:0]	LCD_B,

    output          LCD_PWM,
    output  [5:0]   LED,

    output [0:0]  O_psram_ck,
    output [0:0]  O_psram_ck_n,
    output [0:0]  O_psram_cs_n,
    output [0:0]  O_psram_reset_n,
    inout  [7:0] IO_psram_dq,
    inout  [0:0]  IO_psram_rwds
);
wire n_rst;
assign n_rst = btn;

wire clk_33;
wire clk_99;
wire clk_45;
wire pll_lock;

Gowin_rPLL pll_inst(
        .clkout(clk_99), //output clkout
        .clkoutd(clk_45), //output clkoutd
        .clkoutd3(clk_33), //output clkoutd3
        .clkin(clk_27), //input clkin
        .lock(pll_lock) //output lock
    );

wire rst_n_sync;
assign rst_n_sync = n_rst & pll_lock;



wire psram_clk = clk_27;
wire psram_memory_clk  = clk_99;
wire vin_clk  = clk_33;
wire vout_clk = clk_33;
assign		LCD_CLK		= vout_clk;

wire        vin_vs_n;
wire        vin_de;
wire [15:0] vin_data;
//wire [9:0]  wr_x;
//wire [9:0]  wr_y;

wire fb_fifo_full;
wire psram_init_calib;

linear_shapes_renderer  linear_renderer (
    .clk       (vin_clk),
    .n_rst     (rst_n_sync && psram_init_calib),
    .enable    (1'b1),
    .fifo_full (fb_fifo_full),

    .vin_vs_n  (vin_vs_n),
    .vin_de    (vin_de),
    .vin_data  (vin_data)
);


wire [20:0] psram_addr;
wire psram_cmd;
wire psram_cmd_en;
wire [3:0] psram_data_mask;
wire [31:0] psram_wr_data;
wire [31:0] psram_rd_data;
wire psram_rd_data_valid;
wire psram_cmd_rdy;
wire psram_clk_out;


PSRAM_Memory_Interface_HS_Top frame_buffer_psram(
		.clk(psram_clk), //input clk
		.memory_clk(psram_memory_clk), //input memory_clk
		.pll_lock(pll_lock), //input pll_lock
		.rst_n(rst_n_sync), //input rst_n

		.O_psram_ck(O_psram_ck), //output [1:0] O_psram_ck
		.O_psram_ck_n(O_psram_ck_n), //output [1:0] O_psram_ck_n
		.IO_psram_dq(IO_psram_dq), //inout [15:0] IO_psram_dq
		.IO_psram_rwds(IO_psram_rwds), //inout [1:0] IO_psram_rwds
		.O_psram_cs_n(O_psram_cs_n), //output [1:0] O_psram_cs_n
		.O_psram_reset_n(O_psram_reset_n), //output [1:0] O_psram_reset_n

		.wr_data(psram_wr_data), //input [31:0] wr_data
		.rd_data(psram_rd_data), //output [31:0] rd_data
		.rd_data_valid(psram_rd_data_valid), //output rd_data_valid
		.addr(psram_addr), //input [20:0] addr
		.cmd(psram_cmd), //input cmd
		.cmd_en(psram_cmd_en), //input cmd_en
		.cmd_rdy(psram_cmd_rdy), //output cmd_rdy
		.init_calib(psram_init_calib), //output init_calib
		.data_mask(psram_data_mask), //input [3:0] data_mask
        .clk_out(psram_clk_out)
	);

wire [15:0] fb_rgb;
wire        fb_den;
wire        fb_empty;

//Video_Frame_Buffer_Top your_instance_name(
//		.I_rst_n(I_rst_n), //input I_rst_n
//		.I_dma_clk(I_dma_clk), //input I_dma_clk

//		.I_vin0_clk(I_vin0_clk), //input I_vin0_clk
//		.I_vin0_vs_n(I_vin0_vs_n), //input I_vin0_vs_n
//		.I_vin0_de(I_vin0_de), //input I_vin0_de
//		.I_vin0_data(I_vin0_data), //input [15:0] I_vin0_data
//		.O_vin0_fifo_full(O_vin0_fifo_full), //output O_vin0_fifo_full

//		.I_vout0_clk(I_vout0_clk), //input I_vout0_clk
//		.I_vout0_vs_n(I_vout0_vs_n), //input I_vout0_vs_n
//		.I_vout0_de(I_vout0_de), //input I_vout0_de
//		.O_vout0_den(O_vout0_den), //output O_vout0_den
//		.O_vout0_data(O_vout0_data), //output [15:0] O_vout0_data
//		.O_vout0_fifo_empty(O_vout0_fifo_empty), //output O_vout0_fifo_empty

//		.O_cmd(O_cmd), //output O_cmd
//		.O_cmd_en(O_cmd_en), //output O_cmd_en
//		.O_addr(O_addr), //output [20:0] O_addr
//		.O_wr_data(O_wr_data), //output [63:0] O_wr_data
//		.O_data_mask(O_data_mask), //output [7:0] O_data_mask
//		.I_rd_data_valid(I_rd_data_valid), //input I_rd_data_valid
//		.I_rd_data(I_rd_data), //input [63:0] I_rd_data
//		.I_init_calib(I_init_calib) //input I_init_calib
//	);

Video_Frame_Buffer_Top frame_buffer_inst(
		.I_rst_n(rst_n_sync), //input I_rst_n
		.I_dma_clk(psram_clk_out), //input I_dma_clk

		.I_vin0_clk(vin_clk), //input I_vin0_clk
		.I_vin0_vs_n(vin_vs_n), //input I_vin0_vs_n
		.I_vin0_de(vin_de), //input I_vin0_de
		.I_vin0_data(vin_data), //input [15:0] I_vin0_data
		.O_vin0_fifo_full(fb_fifo_full), //output O_vin0_fifo_full

		.I_vout0_clk(vout_clk), //input I_vout0_clk
		.I_vout0_vs_n(LCD_SYNC), //input I_vout0_vs_n
		.I_vout0_de(LCD_DEN), //input I_vout0_de
		.O_vout0_den(fb_den), //output O_vout0_den
		.O_vout0_data(fb_rgb), //output [15:0] O_vout0_data
		.O_vout0_fifo_empty(fb_empty), //output O_vout0_fifo_empty

		.O_cmd(psram_cmd), //output O_cmd
		.O_cmd_en(psram_cmd_en), //output O_cmd_en
		.O_addr(psram_addr), //output [20:0] O_addr
		.O_wr_data(psram_wr_data), //output [31:0] O_wr_data
		.O_data_mask(psram_data_mask), //output [3:0] O_data_mask
		.I_rd_data_valid(psram_rd_data_valid), //input I_rd_data_valid
		.I_rd_data(psram_rd_data), //input [31:0] I_rd_data
		.I_init_calib(psram_init_calib) //input I_init_calib
	);

assign LED[0] = fb_empty;
assign LED[2] = fb_fifo_full;
assign LED[5] = psram_rd_data_valid;

//logic   [15:0] test_rgb;
//wire [X_W-1:0] pix_x;
//wire [Y_W-1:0] pix_y;

//always @* begin
//    if (pix_x == {X_W{1'b1}} || pix_y == {Y_W{1'b1}})
//        test_rgb = 16'h0000;
//    else if (pix_x < 160)
//        test_rgb = 16'hF800; // red
//    else if (pix_x < 320)
//        test_rgb = 16'h07E0; // green
//    else if (pix_x < 480)
//        test_rgb = 16'h001F; // blue
//    else if (pix_x < 640)
//        test_rgb = 16'hFFFF; // white
//    else
//        test_rgb = 16'hFFE0; // yellow
//end


tft_control tft_control_inst (
    .tft_clock_33(vout_clk),
    .system_reset_n(rst_n_sync && psram_init_calib),
    .glyph_data(fb_rgb),
    .i_den(fb_den),
    .i_fifo_empty(fb_empty),
//    .glyph_data(test_rgb),
//    .i_den(1'b1),
//    .pix_x(pix_x),
//    .pix_y(pix_y),
    .rgb_tft({LCD_R[4:0],LCD_G[5:0],LCD_B[4:0]}),
    .horizontal_sync(LCD_HYNC),
    .vertical_sync(LCD_SYNC),
    .tft_data_enable(LCD_DEN)
);


PWM_Top pwm_inst (
        .fclk(clk_33),                 // основной такт
        .pclk(clk_33),                 // можно тот же
        .pwm(LCD_PWM),                 // выход ШИМ

        .pwm_en(1'b1),             // всегда включен

        .up(1'b0),                 // не используем
        .down(1'b0),               // не используем

        .duty_cycle(8'd0),         // не используется
        .duty_cycle_update(1'b0),  // не используется

        .initial_cycle(8'd255),    // период (максимум)
        .initial_duty_cycle(8'd100), // 50% скважность
        .initial_update(1'b1)      // загрузить при старте
    );


endmodule