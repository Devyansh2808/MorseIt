// seven_seg.v  (combinational)
// Turns a character number into the pattern for one seven-segment display.
//
// Segment names:     --a--
//                   f     b
//                    --g--
//                   e     c
//                    --d--   .dp
//
// The table below uses 1 = segment ON, written as {dp,g,f,e,d,c,b,a}.
// The DE10-Lite displays turn ON with a 0, so the output is inverted at the end.
// Some letters can't be drawn perfectly (S looks like 5, Z looks like 2).

module seven_seg (
    input  [5:0] char,
    output [7:0] hex      // goes straight to HEX0..HEX5
);
    reg [7:0] on;

    always @(*) begin
        case (char)
            0:  on = 8'b00111111; // 0
            1:  on = 8'b00000110; // 1
            2:  on = 8'b01011011; // 2
            3:  on = 8'b01001111; // 3
            4:  on = 8'b01100110; // 4
            5:  on = 8'b01101101; // 5
            6:  on = 8'b01111101; // 6
            7:  on = 8'b00000111; // 7
            8:  on = 8'b01111111; // 8
            9:  on = 8'b01101111; // 9
            10: on = 8'b01110111; // A
            11: on = 8'b01111100; // b
            12: on = 8'b00111001; // C
            13: on = 8'b01011110; // d
            14: on = 8'b01111001; // E
            15: on = 8'b01110001; // F
            16: on = 8'b00111101; // G
            17: on = 8'b01110110; // H
            18: on = 8'b00110000; // I (left side, so it is different from 1)
            19: on = 8'b00011110; // J
            20: on = 8'b01110101; // K (close enough)
            21: on = 8'b00111000; // L
            22: on = 8'b00110111; // M (close enough)
            23: on = 8'b01010100; // n
            24: on = 8'b01011100; // o (small, so it is different from 0)
            25: on = 8'b01110011; // P
            26: on = 8'b01100111; // q
            27: on = 8'b01010000; // r
            28: on = 8'b01101101; // S
            29: on = 8'b01111000; // t
            30: on = 8'b00111110; // U
            31: on = 8'b00011100; // v
            32: on = 8'b00101010; // W (close enough)
            33: on = 8'b01100100; // X (close enough)
            34: on = 8'b01101110; // y
            35: on = 8'b01011011; // Z
            36: on = 8'b00000000; // space
            37: on = 8'b10000000; // .  (decimal point only)
            38: on = 8'b10000100; // ,
            39: on = 8'b01010011; // ?
            62: on = 8'b00001000; // _  (invalid pattern)
            default: on = 8'b00000000; // blank
        endcase
    end

    assign hex = ~on;   // invert: 0 turns a segment on
endmodule
