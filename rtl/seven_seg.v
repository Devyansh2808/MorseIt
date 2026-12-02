// Character number -> seven-segment pattern.
// Table is {dp,g,f,e,d,c,b,a} with 1 = on; inverted at the end (board segments are active-low).

module seven_seg (
    input  [5:0] char,
    output [7:0] hex
);
    reg [7:0] on;

    always @(*) begin
        case (char)
            0:  on = 8'b00111111;
            1:  on = 8'b00000110;
            2:  on = 8'b01011011;
            3:  on = 8'b01001111;
            4:  on = 8'b01100110;
            5:  on = 8'b01101101;
            6:  on = 8'b01111101;
            7:  on = 8'b00000111;
            8:  on = 8'b01111111;
            9:  on = 8'b01101111;
            10: on = 8'b01110111; // A
            11: on = 8'b01111100; // b
            12: on = 8'b00111001; // C
            13: on = 8'b01011110; // d
            14: on = 8'b01111001; // E
            15: on = 8'b01110001; // F
            16: on = 8'b00111101; // G
            17: on = 8'b01110110; // H
            18: on = 8'b00110000; // I
            19: on = 8'b00011110; // J
            20: on = 8'b01110101; // K
            21: on = 8'b00111000; // L
            22: on = 8'b00110111; // M
            23: on = 8'b01010100; // n
            24: on = 8'b01011100; // o
            25: on = 8'b01110011; // P
            26: on = 8'b01100111; // q
            27: on = 8'b01010000; // r
            28: on = 8'b01101101; // S
            29: on = 8'b01111000; // t
            30: on = 8'b00111110; // U
            31: on = 8'b00011100; // v
            32: on = 8'b00101010; // W
            33: on = 8'b01100100; // X
            34: on = 8'b01101110; // y
            35: on = 8'b01011011; // Z
            36: on = 8'b00000000; // space
            37: on = 8'b10000000; // .
            38: on = 8'b10000100; // ,
            39: on = 8'b01010011; // ?
            62: on = 8'b00001000; // _
            default: on = 8'b00000000; // blank
        endcase
    end

    assign hex = ~on;
endmodule
