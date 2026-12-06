# Parts list

Prices change too much to be worth listing. Everything here is easy to find on Amazon, eBay or
AliExpress.

## Electronics

| Qty | Part | Notes |
|---|---|---|
| 1 | ESP32-S3-DevKitC-1, N16R8 | 16 MB flash, 8 MB PSRAM. I used a clone with two USB-C ports (COM and USB). Board is 57 × 28.1 mm plus a 6.8 mm antenna. Some clones need the IN-OUT solder jumper bridged before the 5Vin pin carries 5 V; check with a meter. |
| 1 | GROW GM861 barcode scanner, threaded housing, UART | The case is drawn for the version in a stainless tube with a 28 mm flange and M25 thread. The GM861-LED (with a fill light) is the same size and reads much more reliably. 3.3 V only. Comes with a 6-pin SH1.0 cable. |
| 1 | 3.5" IPS SPI screen, ST7796 + FT6336U capacitive touch, 480 × 320 | Board 98 × 55.5 mm. It has its own 3.3 V regulator, so it runs from 5 V. |
| 1 | 4x4 hard plastic keypad, about 68 × 66 × 10 mm | The membrane ones won't fit the frame. |
| 1 | PCF8574 I/O expander board | The common blue one with A0-A2 jumpers. Address 0x20. |
| 1 | KY-040 rotary encoder with push button | Plus a knob about 25 mm across. |
| 3 | WS2812B on 10 mm round PCBs | The mode lights. |
| 1 | 1N4007 diode | Optional, drops the LED supply to ~4.3 V. Mine work without it. |
| 1 | 12 mm passive buzzer | |
| 1 | KCD1 rocker switch, 2-pin | Cutout 12.9 × 19.2 mm. |
| 1 | I²C bus board, 4 rows × 8 pins (SDA, SCL, VCC, GND) | Mine is 35.2 × 22.3 mm with 3 mm holes. Any small breakout that splits the four lines works. |
| 1 | USB-C panel-mount extension, male to female, ~30 cm | The female end screws to the left wall. The slots take ear spacings from 17 to 28 mm. |
| 1 | 100 Ω resistor | Buzzer. |
| 1 | 1 kΩ resistor | In the line from the ESP to the scanner's RX. |
| 1 | 10 kΩ resistor | Rocker sense. |
| 1 | 470 µF electrolytic, 10 V or more | Across 3.3 V and GND on the bus board. Stops the rail dipping when the scanner switches on. |
| | Dupont jumper wires, heatshrink, thin silicone wire for the LEDs | |

## Hardware

| Qty | Part | Where |
|---|---|---|
| 5 | M3 heat-set inserts, 4.6 mm OD, up to 5.7 mm long | 4 in the panel ribs, 1 in the lock boss |
| 4 | M3 × 8 countersunk | Panel to housing, through the side walls |
| 1 | M3 × 12 countersunk | Lock screw, up through the wall plate ledge |
| 6 | M2.5 × 8 self-tapping, pan head | 4 for the screen, 2 for the ESP holder |
| 4 | M2.5 × 6 self-tapping, pan head | Bus board |
| 4 | M2.5 × 14 countersunk self-tapping | Keypad frame |
| 3 | 4 mm countersunk wood screws + wall plugs | Wall plate (skip if you use magnets) |
| 4 or 6 | 12 × 2.5 mm disc magnets | Optional, for mounting on a fridge or other steel surface |

## Printed parts

All in PETG except the lenses. See [build.md](build.md) for orientation.

| Part | File |
|---|---|
| Housing | `housing.stl` |
| Front panel | `panel.stl` |
| Keypad frame | `keypad_frame.stl` |
| Wall plate | `wallplate.stl` |
| ESP holder | `esp_holder.stl` |
| LED lenses (3) | `lenses.stl`, in clear or natural filament |
| Magnet fit test | `magnet_test.stl`, optional |
