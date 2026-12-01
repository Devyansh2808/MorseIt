// tb_morse_top.v - testbench for MorseIt (Morse decoder)
// The times are made very short so the simulation finishes quickly.
// Run:  cd sim && iverilog -o tb.vvp tb_morse_top.v ../rtl/*.v && vvp tb.vvp
`timescale 1ns/1ns

module tb_morse_top;
    // short times for simulation (in clock cycles)
    localparam DEBOUNCE = 4, DASH = 60, SCROLL = 30;

    reg        clk = 0;
    reg  [1:0] KEY = 2'b11;      // buttons not pressed (they are 0 when pressed)
    reg  [9:0] SW  = 0;
    wire [9:0] LEDR;
    wire [7:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

    morse_top #(DEBOUNCE, DASH, SCROLL) dut (
        .MAX10_CLK1_50(clk), .KEY(KEY), .SW(SW), .LEDR(LEDR),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5));

    always #10 clk = ~clk;       // 50 MHz clock

    integer errors = 0;
    integer i;

    // ---------- helpers that press buttons ----------
    task wait_clocks(input integer n);
        begin repeat (n) @(posedge clk); @(negedge clk); end
    endtask

    task dot;   begin KEY[0] = 0; wait_clocks(DASH / 3);  KEY[0] = 1; wait_clocks(20); end endtask
    task dash;  begin KEY[0] = 0; wait_clocks(DASH + 20); KEY[0] = 1; wait_clocks(20); end endtask
    task press_key1; begin KEY[1] = 0; wait_clocks(20); KEY[1] = 1; wait_clocks(20); end endtask

    // ---------- helper that checks a value ----------
    task check(input [8*40-1:0] name, input integer got, input integer expected);
        begin
            if (got == expected) $display("pass: %0s", name);
            else begin
                $display("FAIL: %0s (got %0d, expected %0d)", name, got, expected);
                errors = errors + 1;
            end
        end
    endtask

    // what a display should look like for a character number
    reg  [5:0] ref_char;
    wire [7:0] ref_hex;
    seven_seg reference (.char(ref_char), .hex(ref_hex));
    task check_display(input [8*40-1:0] name, input [7:0] hex, input [5:0] char);
        begin
            ref_char = char; #1;
            check(name, hex, ref_hex);
        end
    endtask

    initial begin
        wait_clocks(10);

        // 1. short press = dot, long press = dash
        dot;  check("short press is a dot",  dut.pattern_bits[0], 0);
        dash; check("long press is a dash",  dut.pattern_bits[0], 1);
        check("two symbols keyed",           dut.pattern_len, 2);
        check_display("HEX0 previews A", HEX0, 10);

        // 2. KEY1 adds the letter
        press_key1;
        check("A added to message",          dut.message[0], 10);
        check("pattern cleared",             dut.pattern_len, 0);

        // 3. SOS
        dot; dot; dot;    press_key1;
        dash; dash; dash; press_key1;
        dot; dot; dot;    press_key1;
        check("message[1] = S", dut.message[1], 28);
        check("message[2] = O", dut.message[2], 24);
        check("message[3] = S", dut.message[3], 28);
        check("length = 4",     dut.message_len, 4);
        check_display("HEX5 shows A", HEX5, 10);
        check_display("HEX2 shows S", HEX2, 28);

        // 4. an invalid pattern (6 dots) is not added
        for (i = 0; i < 6; i = i + 1) dot;
        press_key1;
        check("invalid pattern ignored", dut.message_len, 4);

        // 5. KEY1 with nothing keyed adds the SW1-SW0 symbol
        SW[1:0] = 2'b00; wait_clocks(2); press_key1;              // space
        SW[1:0] = 2'b11; wait_clocks(2);
        check_display("HEX0 previews ?", HEX0, 39);
        press_key1;                                               // ?
        SW[1:0] = 0;     wait_clocks(2);
        check("message[4] = space", dut.message[4], 36);
        check("message[5] = ?",     dut.message[5], 39);

        // a digit too: 1 = .----
        dot; dash; dash; dash; dash; press_key1;
        check("message[6] = 1", dut.message[6], 1);
        check("length = 7",     dut.message_len, 7);

        // backspace: SW7 up + KEY1 deletes the last character
        dash;                                    // a half-keyed letter
        SW[7] = 1; wait_clocks(2); press_key1;
        check("backspace removes last char", dut.message_len, 6);
        check("backspace clears keyed dots", dut.pattern_len, 0);
        check_display("HEX1 now shows ?", HEX1, 39);
        SW[7] = 0; wait_clocks(2);
        dot; dash; dash; dash; dash; press_key1;  // type the 1 again
        check("1 typed again, length = 7", dut.message_len, 7);

        // 6. SW9 up: finished, keys ignored, message scrolls
        SW[9] = 1; wait_clocks(2);
        dot; press_key1;
        check("keys ignored when finished", dut.message_len, 7);

        wait (dut.scroll_pos == 0 && dut.scroll_timer == 0); wait_clocks(1);
        check_display("scroll 0: HEX5 = A", HEX5, 10);
        check_display("scroll 0: HEX0 = ?", HEX0, 39);
        wait_clocks(SCROLL);
        check_display("scroll 1: HEX5 = S", HEX5, 28);
        check_display("scroll 1: HEX0 = 1", HEX0, 1);
        wait_clocks(SCROLL * 5);
        check_display("scroll 6: HEX5 = 1", HEX5, 1);
        wait_clocks(SCROLL);
        check("scroll goes back to start", dut.scroll_pos, 0);

        // 7. SW9 down keeps the message; SW8 up + KEY1 deletes it all
        SW[9] = 0; wait_clocks(3);
        check("SW9 down keeps message", dut.message_len, 7);
        SW[8] = 1; wait_clocks(2); press_key1;
        SW[8] = 0; wait_clocks(2);
        check("SW8 + KEY1 deletes all", dut.message_len, 0);

        // 8. a short message does not scroll
        dot; dot; dot; dot; press_key1;     // H
        dot; dot;           press_key1;     // I
        SW[9] = 1; wait_clocks(SCROLL * 3);
        check_display("HI: HEX5 = H", HEX5, 17);
        check_display("HI: HEX4 = I", HEX4, 18);
        check_display("HI: HEX3 blank", HEX3, 63);
        SW[9] = 0; wait_clocks(3);

        // 9. the message stops at 32 characters
        for (i = 0; i < 34; i = i + 1) begin dot; press_key1; end
        check("message stops at 32", dut.message_len, 32);
        check("LEDR8 shows full", LEDR[8], 1);

        $display("\n%0d error(s)", errors);
        $finish;
    end
endmodule
