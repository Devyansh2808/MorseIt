// Times a KEY0 press. On release, pulses got_symbol with is_dash = 1 for a long press.

module morse_timer #(parameter DASH_TIME = 15_000_000)   // 300 ms at 50 MHz
(
    input      clk,
    input      pressed,
    output reg got_symbol,
    output reg is_dash
);
    reg [24:0] count;
    reg        was_pressed;

    initial count = 0;
    initial was_pressed = 0;
    initial got_symbol = 0;
    initial is_dash = 0;

    always @(posedge clk) begin
        was_pressed <= pressed;
        got_symbol  <= 0;

        if (pressed) begin
            if (count < DASH_TIME)   // saturate so it never overflows
                count <= count + 1;
        end else if (was_pressed) begin
            got_symbol <= 1;
            is_dash    <= (count >= DASH_TIME);
            count      <= 0;
        end
    end
endmodule
