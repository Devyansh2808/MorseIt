// Debounces a push button: accepts a new value only after it is stable for WAIT clocks.

module debounce #(parameter WAIT = 500_000)   // 10 ms at 50 MHz
(
    input      clk,
    input      button_n,   // active-low board button
    output reg pressed
);
    reg        sync1, sync2;   // synchroniser
    reg [19:0] count;

    initial pressed = 0;
    initial count = 0;

    always @(posedge clk) begin
        sync1 <= ~button_n;
        sync2 <= sync1;

        if (sync2 == pressed)
            count <= 0;
        else if (count == WAIT) begin
            pressed <= sync2;
            count   <= 0;
        end else
            count <= count + 1;
    end
endmodule
