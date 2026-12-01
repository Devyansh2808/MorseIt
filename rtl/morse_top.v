// morse_top.v
// MorseIt - Morse Code Decoder on the DE10-Lite
// Furkan Birdal, Devyansh Raj - Lab Section 04
//
// How to use it:
//   KEY0       tap = dot, hold (300 ms or more) = dash
//   KEY1       add the letter you just keyed to the message
//   KEY1 again with nothing keyed: add the symbol chosen on SW1-SW0
//              00 = space, 01 = '.', 10 = ',', 11 = '?'
//   SW7 up     KEY1 deletes the last character (backspace)
//   SW8 up     KEY1 deletes the whole message
//   SW9 up     show the message (scrolls if longer than 6)
//   SW9 down   back to typing (the message is kept)
//
// Displays while typing: HEX5-HEX1 = message so far, HEX0 = letter being keyed
// LEDs: LEDR4-0 = dots/dashes keyed so far (lit = dash), LEDR8 = message full,
//       LEDR9 = KEY0 is being held

module morse_top #(
    parameter DEBOUNCE_TIME = 500_000,     // 10 ms
    parameter DASH_TIME     = 15_000_000,  // 300 ms
    parameter SCROLL_TIME   = 20_000_000   // 400 ms per scroll step
)(
    input        MAX10_CLK1_50,
    input  [1:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [7:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
    wire clk = MAX10_CLK1_50;

    localparam BLANK   = 6'd63;   // character number for an empty display
    localparam INVALID = 6'd62;   // character number for a bad pattern
    localparam MAX_LEN = 32;      // longest message we can store

    // ------------------------------------------------------------
    // 1. Buttons
    // ------------------------------------------------------------
    wire key0_pressed, key1_pressed;
    debounce #(DEBOUNCE_TIME) clean0 (.clk(clk), .button_n(KEY[0]), .pressed(key0_pressed));
    debounce #(DEBOUNCE_TIME) clean1 (.clk(clk), .button_n(KEY[1]), .pressed(key1_pressed));

    // KEY0: how long was it held? -> dot or dash
    wire got_symbol, is_dash;
    morse_timer #(DASH_TIME) timer (.clk(clk), .pressed(key0_pressed),
                                    .got_symbol(got_symbol), .is_dash(is_dash));

    // KEY1: we only want ONE pulse per press, so catch the moment it goes down
    reg  key1_before = 0;
    always @(posedge clk) key1_before <= key1_pressed;
    wire confirm = key1_pressed & ~key1_before;

    // ------------------------------------------------------------
    // 2. Switches
    // ------------------------------------------------------------
    reg sw9 = 0;
    always @(posedge clk) sw9 <= SW[9];     // copy into a register (SW9 changes any time)
    wire finished = sw9;                    // SW9 up = show / scroll the message

    wire       backspace_mode = SW[7];              // SW7 up: KEY1 deletes the last character
    wire       delete_mode    = SW[8];              // SW8 up: KEY1 deletes everything
    wire [5:0] symbol         = 6'd36 + SW[1:0];    // 36 space, 37 '.', 38 ',', 39 '?'

    // ------------------------------------------------------------
    // 3. The letter being keyed (dots and dashes so far)
    // ------------------------------------------------------------
    reg [2:0] pattern_len  = 0;   // how many dots/dashes so far
    reg [4:0] pattern_bits = 0;   // 0 = dot, 1 = dash, newest on the right

    wire [5:0] letter;            // what the pattern decodes to right now
    morse_decoder decoder (.len(pattern_len), .bits(pattern_bits), .char(letter));

    // ------------------------------------------------------------
    // 4. The message: up to 32 characters stored in registers
    // ------------------------------------------------------------
    reg [5:0] message [0:MAX_LEN-1];
    reg [5:0] message_len = 0;
    wire      full = (message_len == MAX_LEN);

    always @(posedge clk) begin
        if (!finished) begin
            // a new dot or dash: shift it in on the right
            // (more than 5 makes the pattern invalid; we stop counting at 7)
            if (got_symbol && pattern_len != 7) begin
                pattern_bits <= {pattern_bits[3:0], is_dash};
                pattern_len  <= pattern_len + 1;
            end

            // KEY1 pressed
            if (confirm) begin
                if (delete_mode) begin
                    // delete the whole message
                    message_len  <= 0;
                    pattern_len  <= 0;
                    pattern_bits <= 0;
                end
                else if (backspace_mode) begin
                    // delete the last character (and any dots/dashes keyed so far)
                    if (message_len != 0)
                        message_len <= message_len - 1;
                    pattern_len  <= 0;
                    pattern_bits <= 0;
                end
                else if (pattern_len != 0) begin
                    // add the decoded letter (if it is a real letter)
                    if (letter != INVALID && !full) begin
                        message[message_len] <= letter;
                        message_len <= message_len + 1;
                    end
                    // start a new letter either way
                    pattern_len  <= 0;
                    pattern_bits <= 0;
                end
                else begin
                    // nothing keyed: add the space / punctuation chosen on SW1-SW0
                    if (!full) begin
                        message[message_len] <= symbol;
                        message_len <= message_len + 1;
                    end
                end
            end
        end
    end

    // ------------------------------------------------------------
    // 5. Scrolling: move one character left every 400 ms
    // ------------------------------------------------------------
    reg [24:0] scroll_timer = 0;
    reg [5:0]  scroll_pos   = 0;    // index of the character on HEX5

    always @(posedge clk) begin
        if (finished && message_len > 6) begin
            if (scroll_timer == SCROLL_TIME - 1) begin
                scroll_timer <= 0;
                if (scroll_pos == message_len - 1)
                    scroll_pos <= 0;              // back to the start
                else
                    scroll_pos <= scroll_pos + 1;
            end else
                scroll_timer <= scroll_timer + 1;
        end else begin
            scroll_timer <= 0;
            scroll_pos   <= 0;
        end
    end

    // ------------------------------------------------------------
    // 6. What each display shows
    // ------------------------------------------------------------
    // 'first' = index of the message character shown on HEX5 (the left end)
    //   finished -> follow the scroll position
    //   typing   -> show the last 5 characters on HEX5-HEX1
    wire [5:0] first = finished          ? scroll_pos :
                       (message_len > 5) ? message_len - 5 : 0;

    wire [5:0] i5 = first,     i4 = first + 1, i3 = first + 2,
               i2 = first + 3, i1 = first + 4, i0 = first + 5;

    // past the end of the message -> blank
    wire [5:0] c5 = (i5 < message_len) ? message[i5] : BLANK;
    wire [5:0] c4 = (i4 < message_len) ? message[i4] : BLANK;
    wire [5:0] c3 = (i3 < message_len) ? message[i3] : BLANK;
    wire [5:0] c2 = (i2 < message_len) ? message[i2] : BLANK;
    wire [5:0] c1 = (i1 < message_len) ? message[i1] : BLANK;

    // HEX0: part of the message when shown, otherwise a live preview of what
    // KEY1 would add (the keyed letter, or the SW1-SW0 symbol if nothing is keyed)
    wire [5:0] c0 = finished           ? ((i0 < message_len) ? message[i0] : BLANK) :
                    (pattern_len == 0) ? symbol : letter;

    seven_seg d5 (.char(c5), .hex(HEX5));
    seven_seg d4 (.char(c4), .hex(HEX4));
    seven_seg d3 (.char(c3), .hex(HEX3));
    seven_seg d2 (.char(c2), .hex(HEX2));
    seven_seg d1 (.char(c1), .hex(HEX1));
    seven_seg d0 (.char(c0), .hex(HEX0));

    // ------------------------------------------------------------
    // 7. LEDs
    // ------------------------------------------------------------
    assign LEDR[4:0] = pattern_bits;
    assign LEDR[7:5] = 0;
    assign LEDR[8]   = full;
    assign LEDR[9]   = key0_pressed;
endmodule
