# MorseIt — Morse Code Decoder on the DE10-Lite

Furkan Birdal, Devyansh Raj — Lab Section 04

> **Status: beta.** Passes all 36 simulation checks. Board testing in progress.

## How to use it

| Input | What it does |
|---|---|
| **KEY0** | Tap = dot, hold 300 ms or more = dash |
| **KEY1** | Add the keyed letter to the message |
| **KEY1** with nothing keyed | Add the symbol chosen on SW1–SW0: `00` space, `01` `.`, `10` `,`, `11` `?` |
| **SW7** up + KEY1 | Backspace: delete the last character |
| **SW8** up + KEY1 | Delete the whole message |
| **SW9** up | Show the message (scrolls if longer than 6) |
| **SW9** down | Back to typing (the message is kept) |

While typing, HEX5–HEX1 show the message so far and HEX0 previews what KEY1 will add:
the keyed letter (`_` if it isn't a real letter), or the SW1–SW0 symbol if nothing is keyed. LEDR4–0 show the dots/dashes (lit = dash),
LEDR8 means the message is full (32 characters), and LEDR9 is on while KEY0 is held.

## Files

| File | Type | What it does |
|---|---|---|
| `rtl/morse_top.v` | both | Top level: stores the keyed pattern and the message, scrolls, picks what each display shows |
| `rtl/debounce.v` | sequential | Cleans up a bouncy push button |
| `rtl/morse_timer.v` | sequential | Times a KEY0 press → dot or dash |
| `rtl/morse_decoder.v` | combinational | Dot/dash pattern → character number (lookup table) |
| `rtl/seven_seg.v` | combinational | Character number → seven-segment pattern (lookup table) |
| `sim/tb_morse_top.v` | testbench | 36 automatic checks |
| `quartus/` | | Quartus project, pin assignments, timing file |

Character numbers used everywhere: 0–9 digits, 10–35 letters A–Z, 36 space, 37 `.`,
38 `,`, 39 `?`, 62 invalid, 63 blank.

## How a letter goes through the design
1. `debounce` cleans up KEY0.
2. `morse_timer` counts clock cycles while KEY0 is held. When it is released it says
   dot (fewer than 15,000,000 cycles = 300 ms) or dash.
3. `morse_top` shifts each dot (0) or dash (1) into `pattern_bits` and counts them in
   `pattern_len`. Example: `-..` → `pattern_len = 3`, `pattern_bits = 100`.
4. `morse_decoder` turns `pattern_len` + `pattern_bits` into a character number.
5. KEY1 writes that number into `message[message_len]` and adds 1 to `message_len`.
6. For each display, `morse_top` picks a message character and `seven_seg` draws it.
   When scrolling, `scroll_pos` goes up by 1 every 400 ms, and HEX5 shows
   `message[scroll_pos]`.

## Build
Open `quartus/MorseIt.qpf` in Quartus Prime Lite, compile, and program the board.
Check the pin numbers in the `.qsf` against the DE10-Lite manual before the demo.

## Simulate
```bash
cd sim && iverilog -o tb.vvp tb_morse_top.v ../rtl/*.v && vvp tb.vvp
```

## Demo script
1. **Dots and dashes**: tap KEY0 (LEDR0 off = dot), hold KEY0 (LEDR0 on = dash).
2. **Decoding**: `...` KEY1, `---` KEY1, `...` KEY1 → `5 o 5` (SOS).
3. **KEY1 confirms**: HEX0 shows the letter before KEY1; after KEY1 it moves into the message.
4. **Spaces, punctuation and editing**: with nothing keyed, KEY1 adds a space (SW1–0 = `00`)
   or `.` `,` `?`. SW7 up + KEY1 deletes one character; SW8 up + KEY1 deletes everything.
5. **Scrolling**: type more than 6 characters, raise SW9, and watch it scroll. Lower SW9 to keep typing.
