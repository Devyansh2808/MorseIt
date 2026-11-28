// morse_decoder.v  (combinational)
// Turns a Morse pattern into a character number.
//
//   len  = how many dots/dashes were entered (1 to 5)
//   bits = the dots/dashes, 0 = dot, 1 = dash, first one on the left
//          e.g. A = .-   -> len = 2, bits = 01
//               B = -... -> len = 4, bits = 1000
//
// Character numbers: 0-9 = digits, 10-35 = A-Z, 62 = not a valid pattern.

module morse_decoder (
    input      [2:0] len,
    input      [4:0] bits,
    output reg [5:0] char
);
    always @(*) begin
        case ({len, bits})
            {3'd2, 5'b00001}: char = 10;  // A .-
            {3'd4, 5'b01000}: char = 11;  // B -...
            {3'd4, 5'b01010}: char = 12;  // C -.-.
            {3'd3, 5'b00100}: char = 13;  // D -..
            {3'd1, 5'b00000}: char = 14;  // E .
            {3'd4, 5'b00010}: char = 15;  // F ..-.
            {3'd3, 5'b00110}: char = 16;  // G --.
            {3'd4, 5'b00000}: char = 17;  // H ....
            {3'd2, 5'b00000}: char = 18;  // I ..
            {3'd4, 5'b00111}: char = 19;  // J .---
            {3'd3, 5'b00101}: char = 20;  // K -.-
            {3'd4, 5'b00100}: char = 21;  // L .-..
            {3'd2, 5'b00011}: char = 22;  // M --
            {3'd2, 5'b00010}: char = 23;  // N -.
            {3'd3, 5'b00111}: char = 24;  // O ---
            {3'd4, 5'b00110}: char = 25;  // P .--.
            {3'd4, 5'b01101}: char = 26;  // Q --.-
            {3'd3, 5'b00010}: char = 27;  // R .-.
            {3'd3, 5'b00000}: char = 28;  // S ...
            {3'd1, 5'b00001}: char = 29;  // T -
            {3'd3, 5'b00001}: char = 30;  // U ..-
            {3'd4, 5'b00001}: char = 31;  // V ...-
            {3'd3, 5'b00011}: char = 32;  // W .--
            {3'd4, 5'b01001}: char = 33;  // X -..-
            {3'd4, 5'b01011}: char = 34;  // Y -.--
            {3'd4, 5'b01100}: char = 35;  // Z --..
            {3'd5, 5'b11111}: char = 0;   // 0 -----
            {3'd5, 5'b01111}: char = 1;   // 1 .----
            {3'd5, 5'b00111}: char = 2;   // 2 ..---
            {3'd5, 5'b00011}: char = 3;   // 3 ...--
            {3'd5, 5'b00001}: char = 4;   // 4 ....-
            {3'd5, 5'b00000}: char = 5;   // 5 .....
            {3'd5, 5'b10000}: char = 6;   // 6 -....
            {3'd5, 5'b11000}: char = 7;   // 7 --...
            {3'd5, 5'b11100}: char = 8;   // 8 ---..
            {3'd5, 5'b11110}: char = 9;   // 9 ----.
            default:          char = 62;  // not a letter or digit
        endcase
    end
endmodule
