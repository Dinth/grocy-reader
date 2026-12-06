# Wiring

![Wiring schematic](img/wiring.svg)

There's an interactive version in [`hardware/schematic/wiring.html`](../hardware/schematic/wiring.html).
Download it and open it in a browser: click a wire or a part to highlight it, and there's a
checklist of every connection.

## Layout

Everything goes to one edge of the ESP, the edge next to the port marked **USB**. From the USB end
it reads: GND, 5Vin, 14, 13, 12, 11, 10, 9, 46, 3, 8, 18, 17, 16, 15, 7, 6, 5, 4, RST, 3V3, 3V3.
Nothing goes to the other edge.

Power and I²C are shared through a small bus board with four rows: **SDA**, **SCL**, **VCC** and
**GND**. VCC is 3.3 V, fed from the ESP's 3V3 pin. Put a 470 µF capacitor across VCC and GND
(stripe to GND).

5 V is only needed by the screen and the LEDs. Those two and the ESP's 5Vin pin are soldered
together; 5 V doesn't go on the bus board.

## Connections

| From | To |
|---|---|
| **ESP** 3V3 / GND / 18 / 17 | Bus board VCC / GND / SDA / SCL |
| **Screen** VCC | 5V joint |
| Screen GND | GND |
| Screen LCD_CS | ESP 14 |
| Screen LCD_RS (DC) | ESP 13 |
| Screen SDI (MOSI) | ESP 12 |
| Screen SCK | ESP 11 |
| Screen LED (backlight) | ESP 10 |
| Screen LCD_RST + CTP_RST | joined, to VCC row |
| Screen CTP_SDA / CTP_SCL | SDA row / SCL row |
| Screen SDO, CTP_INT, SD_CS | not connected |
| **PCF8574** VCC / GND / SDA / SCL | the four bus board rows (A0-A2 to GND, address 0x20) |
| **Keypad** rows 1-4 (top to bottom) | PCF8574 P3, P2, P1, P0 |
| Keypad columns 1-4 (left to right) | PCF8574 P7, P5, P6, P4 |
| **Knob** CLK / DT / SW | ESP 16 / 15 / 7 |
| Knob + / GND | VCC row / GND row |
| **LEDs** data in (first LED, the "−" mark) | ESP 9 |
| LEDs 5V | 5V joint, optionally through a 1N4007 (stripe towards the LEDs) |
| LEDs GND | GND row |
| LED chain | DOUT of each to DIN of the next: −, X, + |
| **Buzzer** | ESP 8 through 100 Ω; other leg to GND |
| **Scanner** pin 2 TXD (black) | ESP 6 |
| Scanner pin 3 RXD (yellow) | 1 kΩ, then ESP 5 |
| Scanner pin 4 GND (green) | GND row |
| Scanner pin 1 VCC (red) | Rocker, scanner side |
| **Rocker** other side | VCC row |
| Rocker, scanner side | also 10 kΩ to ESP 4 |

Scanner pins 5 and 6 (USB D− and D+) aren't used; insulate them. On the GROW cable black is
**not** ground.

## Things to know

- **Pins left free on purpose:** 46 and 3 are strapping pins, 0 is the BOOT button, 19/20 are the
  native USB, 35-37 belong to the octal PSRAM, 43/44 are wired to the COM port's USB chip, 48 is the
  on-board RGB LED.
- **Keypad order.** Rows and columns can go to any PCF8574 pins; the pin lists in the firmware just
  have to match. The table above is what the firmware expects. Keypad pad numbering differs between
  keypads, so find the rows and columns with a meter. Some PCF8574 boards have an INT pin at the
  end of the P0-P7 header; don't put a keypad line on it.
- **Knob push button.** On a normal KY-040 a press connects SW to GND. On mine it connects to
  3.3 V, so the firmware uses a pull-down. If yours is normal, change the `knob_button` pin to
  `pullup: true` and `inverted: true`.
- **The 1 kΩ in the scanner's RX line** keeps the ESP from back-powering the scanner through its
  data pin while the rocker is off.
- **The 10 kΩ on GPIO4** lets the ESP see whether the rocker is on. It's also the pin that wakes
  the ESP from deep sleep.
- **LED diode.** WS2812Bs on 5 V officially want a 3.5 V data signal and the ESP gives 3.3 V. The
  diode lowers their supply so 3.3 V is enough. Plenty of LEDs work without it; add it if you see
  flicker or wrong colours.
- **5Vin on DevKitC clones.** Check it reads about 5 V with USB plugged in before you build it in.
  On some clones it doesn't until the IN-OUT solder jumper on the back is bridged.

A [debug build](../firmware/extras/grocy-reader-debug.yaml) can check most of this without opening
anything: it tests every PCF8574 pin, shows which pins a keypad key joins, and what the knob's push
button connects to.
