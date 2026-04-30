(* keep_hierarchy = "yes" *)
module Glyph_Renderer #(
    parameter MAX_NAME_LENGTH = 10
)
(
    input  wire tft_clock_9m,
    input  wire system_reset_n,

    input  wire [(8 * MAX_NAME_LENGTH) - 1:0] name_buffer,
    input  wire [5:0] name_length,
    input  wire [1:0] font_size,

    input  wire [9:0] pix_x,
    input  wire [9:0] pix_y,

    output reg  [15:0] glyph_data
);

localparam FONT_WIDTH  = 8;
localparam FONT_HEIGHT = 16;
localparam BACK_GROUND_COLOR = 16'h0000;
localparam FONT_COLOR        = 16'hFFFF;

parameter HORIZONTAL_VALID = 10'd800;
parameter VERTICAL_VALID   = 10'd480;

// -----------------------------------------------------------------------------
// Character table mapping. Must match the original ROM order:
//   0: space, 1: '+', 2: '-', 3..28: 'A'..'Z', 29..54: 'a'..'z'
// -----------------------------------------------------------------------------
function [5:0] ascii2index;
    input [7:0] ascii_code;
    begin
        if (ascii_code == 8'd32)
            ascii2index = 6'd0;
        else if (ascii_code == 8'd43)
            ascii2index = 6'd1;
        else if (ascii_code == 8'd45)
            ascii2index = 6'd2;
        else if ((ascii_code >= 8'd65) && (ascii_code <= 8'd90))
            ascii2index = ascii_code - 8'd62;
        else if ((ascii_code >= 8'd97) && (ascii_code <= 8'd122))
            ascii2index = ascii_code - 8'd68;
        else
            ascii2index = 6'd0;
    end
endfunction

// pix_x / 24, but only for visible text area. No divider is inferred.
function [5:0] div24_index;
    input [9:0] x;
    begin
        if      (x < 10'd24)  div24_index = 6'd0;
        else if (x < 10'd48)  div24_index = 6'd1;
        else if (x < 10'd72)  div24_index = 6'd2;
        else if (x < 10'd96)  div24_index = 6'd3;
        else if (x < 10'd120) div24_index = 6'd4;
        else if (x < 10'd144) div24_index = 6'd5;
        else if (x < 10'd168) div24_index = 6'd6;
        else if (x < 10'd192) div24_index = 6'd7;
        else if (x < 10'd216) div24_index = 6'd8;
        else if (x < 10'd240) div24_index = 6'd9;
        else                  div24_index = 6'd63;
    end
endfunction

// pix_x % 24, but only the low 0..23 range is needed for scale x3.
function [4:0] mod24_x;
    input [9:0] x;
    begin
        if      (x < 10'd24)  mod24_x = x[4:0];
        else if (x < 10'd48)  mod24_x = x - 10'd24;
        else if (x < 10'd72)  mod24_x = x - 10'd48;
        else if (x < 10'd96)  mod24_x = x - 10'd72;
        else if (x < 10'd120) mod24_x = x - 10'd96;
        else if (x < 10'd144) mod24_x = x - 10'd120;
        else if (x < 10'd168) mod24_x = x - 10'd144;
        else if (x < 10'd192) mod24_x = x - 10'd168;
        else if (x < 10'd216) mod24_x = x - 10'd192;
        else if (x < 10'd240) mod24_x = x - 10'd216;
        else                  mod24_x = 5'd0;
    end
endfunction

// value / 3 for ranges used by scale x3. No divider is inferred.
function [3:0] div3_0_47;
    input [5:0] v;
    begin
        if      (v < 6'd3)  div3_0_47 = 4'd0;
        else if (v < 6'd6)  div3_0_47 = 4'd1;
        else if (v < 6'd9)  div3_0_47 = 4'd2;
        else if (v < 6'd12) div3_0_47 = 4'd3;
        else if (v < 6'd15) div3_0_47 = 4'd4;
        else if (v < 6'd18) div3_0_47 = 4'd5;
        else if (v < 6'd21) div3_0_47 = 4'd6;
        else if (v < 6'd24) div3_0_47 = 4'd7;
        else if (v < 6'd27) div3_0_47 = 4'd8;
        else if (v < 6'd30) div3_0_47 = 4'd9;
        else if (v < 6'd33) div3_0_47 = 4'd10;
        else if (v < 6'd36) div3_0_47 = 4'd11;
        else if (v < 6'd39) div3_0_47 = 4'd12;
        else if (v < 6'd42) div3_0_47 = 4'd13;
        else if (v < 6'd45) div3_0_47 = 4'd14;
        else                div3_0_47 = 4'd15;
    end
endfunction

function [2:0] div3_0_23;
    input [4:0] v;
    begin
        if      (v < 5'd3)  div3_0_23 = 3'd0;
        else if (v < 5'd6)  div3_0_23 = 3'd1;
        else if (v < 5'd9)  div3_0_23 = 3'd2;
        else if (v < 5'd12) div3_0_23 = 3'd3;
        else if (v < 5'd15) div3_0_23 = 3'd4;
        else if (v < 5'd18) div3_0_23 = 3'd5;
        else if (v < 5'd21) div3_0_23 = 3'd6;
        else                div3_0_23 = 3'd7;
    end
endfunction

// -----------------------------------------------------------------------------
// Combinational coordinate decode. This replaces / and % from the old version.
// Important: font_size in the original code means scale = font_size + 1:
//   0 => 8x16, 1 => 16x32, 2 => 24x48, 3 => 32x64
// It is NOT 1,2,4,8 scaling.
// -----------------------------------------------------------------------------
reg [5:0] column_comb;
reg [3:0] row_comb;
reg [2:0] bit_comb;
reg       y_valid_comb;

wire [4:0] x_mod24 = mod24_x(pix_x);

always @(*) begin
    column_comb  = 6'd63;
    row_comb     = 4'd0;
    bit_comb     = 3'd0;
    y_valid_comb = 1'b0;

    case (font_size)
        2'd0: begin
            // scale x1: cell 8x16
            column_comb  = pix_x[9:3];
            row_comb     = pix_y[3:0];
            bit_comb     = pix_x[2:0];
            y_valid_comb = (pix_y < 10'd16);
        end

        2'd1: begin
            // scale x2: cell 16x32
            column_comb  = pix_x[9:4];
            row_comb     = pix_y[4:1];
            bit_comb     = pix_x[3:1];
            y_valid_comb = (pix_y < 10'd32);
        end

        2'd2: begin
            // scale x3: cell 24x48
            column_comb  = div24_index(pix_x);
            row_comb     = div3_0_47(pix_y[5:0]);
            bit_comb     = div3_0_23(x_mod24);
            y_valid_comb = (pix_y < 10'd48);
        end

        2'd3: begin
            // scale x4: cell 32x64
            column_comb  = pix_x[9:5];
            row_comb     = pix_y[5:2];
            bit_comb     = pix_x[4:2];
            y_valid_comb = (pix_y < 10'd64);
        end
    endcase
end

wire text_area_valid = (pix_x < HORIZONTAL_VALID) &&
                       (pix_y < VERTICAL_VALID) &&
                       y_valid_comb &&
                       (column_comb < name_length) &&
                       (column_comb < MAX_NAME_LENGTH);

wire [7:0] selected_char = text_area_valid ?
                           name_buffer[(8 * column_comb) +: 8] :
                           8'd32;

wire [5:0] glyph_index = ascii2index(selected_char);
wire [9:0] rom_address = {glyph_index, 4'b0000} + row_comb;
wire [7:0] rom_row_data;

// -----------------------------------------------------------------------------
// Gowin ROM. Keep it in the same read mode as the currently working version.
// The two delay registers below match the old renderer's alignment.
// -----------------------------------------------------------------------------
Gowin_ROM font_rom (
    .dout  (rom_row_data),
    .clk   (tft_clock_9m),
    .oce   (1'b1),
    .ce    (1'b1),
    .reset (1'b0),
    .ad    (rom_address)
);

reg       valid_d1;
reg       valid_d2;
reg [2:0] bit_d1;
reg [2:0] bit_d2;

always @(posedge tft_clock_9m or negedge system_reset_n) begin
    if (!system_reset_n) begin
        valid_d1 <= 1'b0;
        valid_d2 <= 1'b0;
        bit_d1   <= 3'd0;
        bit_d2   <= 3'd0;
    end else begin
        valid_d1 <= text_area_valid;
        valid_d2 <= valid_d1;
        bit_d1   <= bit_comb;
        bit_d2   <= bit_d1;
    end
end

always @(posedge tft_clock_9m or negedge system_reset_n) begin
    if (!system_reset_n) begin
        glyph_data <= BACK_GROUND_COLOR;
    end else begin
        if (!valid_d2)
            glyph_data <= BACK_GROUND_COLOR;
        else if (rom_row_data[3'd7 - bit_d2])
            glyph_data <= FONT_COLOR;
        else
            glyph_data <= BACK_GROUND_COLOR;
    end
end

endmodule
