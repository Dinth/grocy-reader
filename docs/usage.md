# Using it

## Modes

Turn the knob to pick what a scan does. The mark behind the knob lights up and the bar at the top
of the screen changes colour:

| Mark | Mode | Colour |
|---|---|---|
| − | Consume | green |
| X | Consume, spoiled | orange |
| + | Purchase | blue |

The mode is remembered after a restart.

## Scanning

Scan something and it's looked up in Grocy. The screen shows the product, the amount (1 by
default), how many you have in stock now and how many there will be afterwards. While it waits the
mode light pulses. If you don't touch anything it's saved after 4 seconds (`auto_save_s`), and all
three lights flash green. They flash red if something went wrong, and the reason is on screen.

Press any key before it saves and the timer stops, so you can change things:

| Key | |
|---|---|
| 0-9 | Amount. Just start typing. |
| `*` | Decimal point (0.5, 1.25 ...) |
| `A` | Price per unit (purchase only) |
| `B` | Best-before date (purchase only), see below |
| `C` | Amount |
| `D` | Delete a digit. With nothing being typed, cancels the item. |
| `#` | Finish the field. Press again to save. |

Best-before dates: `7` is 7 days from today, `2510` is 25 October, `251026` or `25102026` is a
full date, and `*` means it never expires. Leave it empty to use the product's default.

The knob works while an item is on screen too:
- turning it with a field open changes the value: amount ±1, price ±0.10, date ±1 day
- turning it otherwise switches the mode for this item
- a short press is the same as `#`
- holding it for a second cancels the item

If you scan the next thing before the first one is saved, the first one is saved straight away
and the next one comes up. If you've already pressed a key for the first one, it asks you to
save (`#`) or cancel (`D`) it first.

Holding the same barcode in front of the scanner doesn't add it twice. A repeat is ignored until
the barcode has been out of view for 3 seconds (`dedupe_ms`).

## No barcode?

For loose items or boxes where the barcode is missing or won't read:

1. With nothing on screen, press `A` (or tap the screen).
2. Type part of the name, old-phone style: `2` = a b c, press again for the next letter; `0` is a
   space. The key map is on screen.
3. After a short pause the first three matching products show up, labelled A, B and C. Press the
   letter to pick one, or `#` for the first.
4. From there it's the same as a scanned item.

`D` deletes a letter; on an empty search it closes it. Holding the knob closes it too, and so does
scanning a barcode. It only finds products that already exist in Grocy.

## Turning it off

The rocker on top switches off the scanner. Two seconds later the screen and lights go off and the
ESP goes into deep sleep. Switch it back on and it's ready again in a couple of seconds.

It has to be on to update the firmware over Wi-Fi or to read its logs.

The screen also goes dark by itself after 2 minutes of nothing (`sleep_after_s`). The mode light
stays on at half brightness. A key, the knob, a touch or a scan wakes it.

## Scanner settings

Four combinations of scan mode and lamp:

| Setting | |
|---|---|
| Detection, lamp while reading | Default. Idles until something moves in front of it. |
| Detection, lamp always on | Triggers more easily in a dark corner |
| Continuous, lamp while reading | Always reading; the lamp blinks |
| Continuous, lamp always on | Always reading, steady lamp |

Change it on the device's web page, or hold the knob for 2-6 seconds with nothing on screen to step
through them. The setting is saved in the scanner itself, and the firmware checks it each time the
scanner powers up, writing it again only if it's different. Holding the knob for about 8 seconds
reruns the full scanner setup.

## Web page and Home Assistant

The device has a small web page at `http://<device-ip>/` (user `admin`, password is the
`grocy_reader__ap_password` secret). From there you can change the scanner mode, turn the knob
click sound off, run the scanner setup or check the last scan.

If you add it to Home Assistant through the ESPHome integration you get the same things as
entities: Mode, Last barcode, Last product, Last result, Scanner power, Screen backlight, Mode
lights, Knob click sound, Scanner mode, Scanner setup and Test beep.
