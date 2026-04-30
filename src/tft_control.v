import lcd_timing_pkg::*;
module tft_control (
    input  wire        tft_clock_33,
    input  wire        system_reset_n,
    input  wire [15:0] glyph_data,
    input  wire        i_den,
    input  wire        i_fifo_empty,
    output wire [15:0] rgb_tft,
    output wire        horizontal_sync,
    output wire        vertical_sync,
    output wire        tft_data_enable,
    output wire [X_W:0]  pix_x,
    output wire [Y_W:0]  pix_y
);


wire reset_n = system_reset_n;



wire video_active;
wire pixel_request;

reg [X_W-1:0] h_cnt;
reg [Y_W-1:0] v_cnt;

always @(posedge tft_clock_33) begin
    if (h_cnt == H_PERIOD-1) begin
        h_cnt <= 0;
        if (v_cnt == V_PERIOD-1)
            v_cnt <= 0;
        else
            v_cnt <= v_cnt + 1;
    end else begin
        h_cnt <= h_cnt + 1;
    end
end

// Negative-polarity syncs, copied from VGAMod.
assign horizontal_sync = (h_cnt < H_PULSE) ? 1'b0 : 1'b1;

assign vertical_sync = (v_cnt < V_PULSE) ? 1'b0 : 1'b1;

// Active video area. This is the equivalent of VGAMod LCD_DE, but constrained
// to exactly H_ACTIVE x V_ACTIVE pixels.
assign video_active = (h_cnt >= H_START && h_cnt < H_END) &&
                        (v_cnt >= V_START && v_cnt < V_END);

assign tft_data_enable = video_active;

// The old tft_control generated pix_x one cycle before rgb_valid so the renderer
// could prepare data. Keep the same convention horizontally.
assign pixel_request =
    (h_cnt >= H_START) && (h_cnt < H_END) &&
    (v_cnt >= V_START) && (v_cnt < V_END);

assign pix_x = pixel_request ? (h_cnt - H_START) : {X_W{1'b1}};
assign pix_y = pixel_request ? (v_cnt - V_START) : {Y_W{1'b1}};

assign rgb_tft = (video_active && i_den && !i_fifo_empty) ? glyph_data : 16'd0;

endmodule
