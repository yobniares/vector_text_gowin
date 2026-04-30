module Name_Manipulation #(
    parameter MAX_NAME_LENGTH = 10,
    parameter MAX_FONT_SIZE = 3,
    parameter MIN_FONT_SIZE = 0
) 
(
    input wire system_clock,
    input wire system_reset_n,
    input wire [7:0] data_received,
    input wire received_flag,

    output reg [(8 * MAX_NAME_LENGTH) - 1:0] name_buffer,
    output reg [5:0] name_length,
    output reg [1:0] font_size,
    output reg name_ready
);

localparam [7:0] PLUS  = 8'h2B; // '+'
localparam [7:0] MINUS = 8'h2D; // '-'
localparam [7:0] CLEAR = 8'h23; // '#'
localparam [7:0] ENTER = 8'h0D; // '\r'
localparam [7:0] LF    = 8'h0A; // '\n'

wire is_plus  = (data_received == PLUS);
wire is_minus = (data_received == MINUS);
wire is_clear = (data_received == CLEAR);
wire is_enter = (data_received == ENTER) || (data_received == LF);

wire is_command = is_plus || is_minus || is_clear || is_enter;

always @(posedge system_clock or negedge system_reset_n) begin
    if (!system_reset_n) begin
        name_buffer <= 'd0;
        name_length <= 'd0;
        font_size   <= MIN_FONT_SIZE[1:0];
        name_ready  <= 1'b0;
    end
    else if (received_flag) begin
        if (is_clear) begin
            name_buffer <= 'd0;
            name_length <= 'd0;
            font_size   <= MIN_FONT_SIZE[1:0];
            name_ready  <= 1'b0;
        end
        else if (is_plus) begin
            if (font_size < MAX_FONT_SIZE[1:0])
                font_size <= font_size + 1'b1;
        end
        else if (is_minus) begin
            if (font_size > MIN_FONT_SIZE[1:0])
                font_size <= font_size - 1'b1;
        end
        else if (is_enter) begin
            name_ready <= 1'b1;
        end
        else if (name_length < MAX_NAME_LENGTH) begin
            name_buffer[(8 * name_length) +: 8] <= data_received;
            name_length <= name_length + 1'b1;

            if (name_length == MAX_NAME_LENGTH - 1)
                name_ready <= 1'b1;
        end
    end
end

endmodule