// MorseIt - Morse Code Decoder on the DE10-Lite
// Furkan Birdal, Devyansh Raj - Lab Section 04
//
// KEY0: tap = dot, hold >= 300 ms = dash
// KEY1: add keyed letter; with nothing keyed, add SW1-SW0 symbol (space . , ?)
// SW7 + KEY1: backspace    SW8 + KEY1: delete all    SW9: show / scroll message

module morse_top #(
    parameter DEBOUNCE_TIME = 500_000,     // 10 ms
    parameter DASH_TIME     = 15_000_000,  // 300 ms
    parameter SCROLL_TIME   = 20_000_000   // 400 ms
)(
    input        MAX10_CLK1_50,
    input  [1:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [7:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
    wire clk = MAX10_CLK1_50;

    localparam BLANK   = 6'd63;
    localparam INVALID = 6'd62;
    localparam MAX_LEN = 32;

    // ---------------- Buttons ----------------
    wire key0_pressed, key1_pressed;
    debounce #(DEBOUNCE_TIME) clean0 (.clk(clk), .button_n(KEY[0]), .pressed(key0_pressed));
    debounce #(DEBOUNCE_TIME) clean1 (.clk(clk), .button_n(KEY[1]), .pressed(key1_pressed));

    wire got_symbol, is_dash;
    morse_timer #(DASH_TIME) timer (.clk(clk), .pressed(key0_pressed),
                                    .got_symbol(got_symbol), .is_dash(is_dash));

    // one-clock pulse when KEY1 goes down
    reg  key1_before = 0;
    always @(posedge clk) key1_before <= key1_pressed;
    wire confirm = key1_pressed & ~key1_before;

    // ---------------- Switches ----------------
    reg sw9 = 0;
    always @(posedge clk) sw9 <= SW[9];
    wire finished = sw9;

    wire       backspace_mode = SW[7];
    wire       delete_mode    = SW[8];
    wire [5:0] symbol         = 6'd36 + SW[1:0];   // 36 space, 37 '.', 38 ',', 39 '?'

    // ---------------- Letter being keyed ----------------
    reg [2:0] pattern_len  = 0;
    reg [4:0] pattern_bits = 0;   // 0 = dot, 1 = dash, newest on the right

    wire [5:0] letter;
    morse_decoder decoder (.len(pattern_len), .bits(pattern_bits), .char(letter));

    // ---------------- Message ----------------
    reg [5:0] message [0:MAX_LEN-1];
    reg [5:0] message_len = 0;
    wire      full = (message_len == MAX_LEN);

    always @(posedge clk) begin
        if (!finished) begin
            // more than 5 symbols is invalid; stop counting at 7
            if (got_symbol && pattern_len != 7) begin
                pattern_bits <= {pattern_bits[3:0], is_dash};
                pattern_len  <= pattern_len + 1;
            end

            if (confirm) begin
                if (delete_mode) begin
                    message_len  <= 0;
                    pattern_len  <= 0;
                    pattern_bits <= 0;
                end
                else if (backspace_mode) begin
                    if (message_len != 0)
                        message_len <= message_len - 1;
                    pattern_len  <= 0;
                    pattern_bits <= 0;
                end
                else if (pattern_len != 0) begin
                    if (letter != INVALID && !full) begin
                        message[message_len] <= letter;
                        message_len <= message_len + 1;
                    end
                    pattern_len  <= 0;
                    pattern_bits <= 0;
                end
                else if (!full) begin
                    message[message_len] <= symbol;
                    message_len <= message_len + 1;
                end
            end
        end
    end

    // ---------------- Scrolling ----------------
    reg [24:0] scroll_timer = 0;
    reg [5:0]  scroll_pos   = 0;   // message index shown on HEX5

    always @(posedge clk) begin
        if (finished && message_len > 6) begin
            if (scroll_timer == SCROLL_TIME - 1) begin
                scroll_timer <= 0;
                if (scroll_pos == message_len - 1)
                    scroll_pos <= 0;
                else
                    scroll_pos <= scroll_pos + 1;
            end else
                scroll_timer <= scroll_timer + 1;
        end else begin
            scroll_timer <= 0;
            scroll_pos   <= 0;
        end
    end

    // ---------------- Displays ----------------
    // first = message index on HEX5: scroll position, or the last 5 chars while typing
    wire [5:0] first = finished          ? scroll_pos :
                       (message_len > 5) ? message_len - 5 : 0;

    wire [5:0] i5 = first,     i4 = first + 1, i3 = first + 2,
               i2 = first + 3, i1 = first + 4, i0 = first + 5;

    wire [5:0] c5 = (i5 < message_len) ? message[i5] : BLANK;
    wire [5:0] c4 = (i4 < message_len) ? message[i4] : BLANK;
    wire [5:0] c3 = (i3 < message_len) ? message[i3] : BLANK;
    wire [5:0] c2 = (i2 < message_len) ? message[i2] : BLANK;
    wire [5:0] c1 = (i1 < message_len) ? message[i1] : BLANK;

    // while typing, HEX0 previews what KEY1 will add
    wire [5:0] c0 = finished           ? ((i0 < message_len) ? message[i0] : BLANK) :
                    (pattern_len == 0) ? symbol : letter;

    seven_seg d5 (.char(c5), .hex(HEX5));
    seven_seg d4 (.char(c4), .hex(HEX4));
    seven_seg d3 (.char(c3), .hex(HEX3));
    seven_seg d2 (.char(c2), .hex(HEX2));
    seven_seg d1 (.char(c1), .hex(HEX1));
    seven_seg d0 (.char(c0), .hex(HEX0));

    // ---------------- LEDs ----------------
    assign LEDR[4:0] = pattern_bits;
    assign LEDR[7:5] = 0;
    assign LEDR[8]   = full;
    assign LEDR[9]   = key0_pressed;
endmodule
