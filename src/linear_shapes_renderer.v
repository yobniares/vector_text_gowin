import lcd_timing_pkg::*;
module linear_shapes_renderer (
    input  wire        clk,
    input  wire        n_rst,
    input  wire        enable,
    input  wire        fifo_full,

    output wire        vin_vs_n,
    output reg         vin_de,
    output reg [15:0]  vin_data,

    output wire [X_W-1:0] pix_x,
    output wire [Y_W-1:0] pix_y
//    output reg write_halt = 0
);

reg [15:0] fifo_data_in = 16'd0;
reg fifo_data_in_en = 0;
wire [15:0] fifo_data_out;
reg fifo_data_out_en = 0;
wire my_fifo_empty;
wire my_fifo_full;
wire fifo_completed;
reg fifo_is_reading = 0;

fifo_sc_top your_instance_name(
		.Data(fifo_data_in), //input [15:0] Data
		.Clk(clk), //input Clk
		.WrEn(fifo_data_in_en), //input WrEn
		.RdEn(fifo_data_out_en), //input RdEn
		.Reset(!n_rst), //input Reset
		.Almost_Full(fifo_completed), //output Almost_Full
		.Q(fifo_data_out), //output [15:0] Q
		.Empty(my_fifo_empty), //output Empty
		.Full(my_fifo_full) //output Full
	);

always_ff @(posedge clk or negedge n_rst) begin
    if (!n_rst) begin
        fifo_data_in = 16'd0;
        fifo_data_in_en = 0;
        fifo_is_reading = 0;
        fifo_data_out_en = 0;
    end else begin
        
    end
end

/// ------ Логика вывода в фрейм буфер



localparam [15:0] BACKGROUND_COLOR = {5'd0,6'd40,5'd10};
localparam [15:0] SHAPE_COLOR      = {5'd31,6'd0,5'd0};

wire video_active;

reg [X_W-1:0] h_cnt;
reg [Y_W-1:0] v_cnt;

reg done = 0;
//reg [4:0] done_cnt = 0;
//localparam [4:0] DONE_END = 5'd10;


always @(posedge clk or negedge n_rst) begin
    if (!n_rst || done) begin
        h_cnt    <= '0;
        v_cnt    <= '0;
    end else begin
        if (h_cnt == H_FB_PERIOD-1) begin
            h_cnt <= 0;
            if (v_cnt == V_FB_PERIOD-1)
                v_cnt <= 0;
//                done <= 1; // Закончили
            else
                v_cnt <= v_cnt + 1;
        end else begin
            h_cnt <= h_cnt + 1;
        end

    end
    
end

//always @(posedge clk) begin
//    if (done) begin
//        if (done_cnt < 5'd10)
//            done_cnt <= done_cnt + 1;
//        else
//            write_halt <= 1;
//    end
//end

//assign vin_vs_n = ((v_cnt < V_FB_PULSE && !done) || (done && done_cnt < DONE_END)) ? 1'b0 : 1'b1;
assign vin_vs_n = (v_cnt < V_FB_PULSE) ? 1'b0 : 1'b1;

// Active video area. This is the equivalent of VGAMod LCD_DE, but constrained
// to exactly H_ACTIVE x V_ACTIVE pixels.
assign video_active =
    (h_cnt >= H_FB_PULSE) &&
    (h_cnt <  H_FB_PULSE + H_ACTIVE) &&
    (v_cnt >= V_FB_PULSE) &&
    (v_cnt <  V_FB_PULSE + V_ACTIVE);

assign pix_x = video_active ? h_cnt - H_FB_PULSE : 0;
assign pix_y = video_active ? v_cnt - V_FB_PULSE : 0;

wire hit_shape =
    (pix_x + pix_y) < X_W'(400);

always_ff @(posedge clk or negedge n_rst) begin
    if (!n_rst || done) begin
        vin_de   <= 1'b0;
        vin_data <= BACKGROUND_COLOR;
    end else begin
        vin_de <= video_active;
        vin_data <= hit_shape ? SHAPE_COLOR : BACKGROUND_COLOR;
    end
end

endmodule