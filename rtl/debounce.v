// debounce.v
// Cleans up a push button.
// A real button "bounces" (flickers on/off) for a few milliseconds when pressed.
// We only accept a new value after it has stayed the same for 10 ms.

module debounce #(parameter WAIT = 500_000)  // 500,000 clocks = 10 ms at 50 MHz
(
    input      clk,
    input      button_n,   // raw button from the board (0 = pressed)
    output reg pressed     // clean signal (1 = pressed)
);
    reg        sync1, sync2;  // two flip-flops to safely bring the button into the clock domain
    reg [19:0] count;

    initial pressed = 0;
    initial count = 0;

    always @(posedge clk) begin
        sync1 <= ~button_n;   // invert: board buttons are 0 when pressed
        sync2 <= sync1;

        if (sync2 == pressed)
            count <= 0;                 // nothing changed, keep waiting
        else if (count == WAIT) begin
            pressed <= sync2;           // stable for 10 ms: accept new value
            count   <= 0;
        end else
            count <= count + 1;
    end
endmodule
