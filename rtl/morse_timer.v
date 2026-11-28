// morse_timer.v
// Measures how long KEY0 is held.
// When the key is released it outputs a one-clock pulse on 'got_symbol',
// with 'is_dash' = 1 for a long press and 0 for a short press (dot).

module morse_timer #(parameter DASH_TIME = 15_000_000)  // 15,000,000 clocks = 300 ms
(
    input      clk,
    input      pressed,       // clean KEY0 (1 = held down)
    output reg got_symbol,    // 1 for one clock when a dot or dash is finished
    output reg is_dash        // 1 = dash, 0 = dot
);
    reg [24:0] count;         // how long the key has been held
    reg        was_pressed;   // value of 'pressed' one clock ago

    initial count = 0;
    initial was_pressed = 0;
    initial got_symbol = 0;
    initial is_dash = 0;

    always @(posedge clk) begin
        was_pressed <= pressed;
        got_symbol  <= 0;

        if (pressed) begin
            // count while held, but stop at DASH_TIME so it never overflows
            if (count < DASH_TIME)
                count <= count + 1;
        end else if (was_pressed) begin
            // key was just released: decide dot or dash
            got_symbol <= 1;
            is_dash    <= (count >= DASH_TIME);
            count      <= 0;
        end
    end
endmodule
