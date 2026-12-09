# Grocy Reader

A wall-mounted barcode scanner for [Grocy](https://grocy.info). Scan something and it gets
consumed, marked as spoiled or added as a purchase, straight into Grocy. No phone, no app.

It runs [ESPHome](https://esphome.io) on an ESP32-S3 and lives in a 3D-printed box on the
kitchen wall: a 3.5" screen, a 4x4 keypad for amounts, prices and dates, a knob to pick the
mode, and a GROW GM861 scanner pointing down from the bottom edge.

![Front view](docs/img/render-front.png)

## What it does

- **Three modes**, picked with the knob: consume, spoiled, purchase. A coloured light behind
  the knob shows which one you're in (green, orange, blue). One more click gives **stock
  check**: see the stock and best-before dates without changing anything, or correct the count.
- **Scan and forget.** The product is looked up and shown with its current stock. If you don't
  touch anything it's saved after a few seconds.
- **Or change the details first** on the keypad: amount, price per unit, best-before date
  (`7` = in 7 days, `2510` = 25 Oct, `*` = never). It still saves by itself a few seconds after
  your last key. Scanning the same item again adds one; the amount can also go first (`3`, scan).
- **Buying starts from what Grocy knows**: the pack size stored with the barcode (or the
  product's purchase unit) and the price paid last time.
- **Mark as opened** instead of using it up (milk, jars), **pick the storage place** when buying
  (freezer gets the "after freezing" date), and **undo** the last save with one key.
- **Items without a usable barcode** can be found by name. Press the key each letter is on,
  once (`6455` = milk), and pick from the matches. Accents don't matter: `965` finds "Żółty ser".
- **Idle screen** shows the time, what's due in the next few days and what's below its minimum
  stock.
- **Grocy down?** Scans aren't lost: saves wait on the unit and go out when Grocy is back,
  even after a power cut. A save that got no answer is checked against Grocy's stock journal
  first, so a slow Grocy doesn't count it twice.
- **Rocker switch on top** turns the whole thing off. The scanner loses power and the ESP goes
  into deep sleep; flick it back on and it's ready in a couple of seconds.
- **Scanner mode** (detection or continuous, lamp on or only while reading) can be changed from
  the device's web page or by holding the knob.
- **Settings on the web page**: auto-save delay, screen sleep and idle brightness, beeps, repeat-scan window.
- Shows up in Home Assistant through the ESPHome API (last barcode, last product, mode, the
  settings), but doesn't need it.

## What's in here

| Folder | |
|---|---|
| [`firmware/`](firmware/) | ESPHome config, a small C++ helper, example secrets, and a debug build for troubleshooting wiring |
| [`hardware/stl/`](hardware/stl/) | Print-ready STLs |
| [`hardware/cad/`](hardware/cad/) | OpenSCAD source for the whole enclosure |
| [`hardware/schematic/`](hardware/schematic/) | Interactive wiring diagram (open the HTML in a browser) |
| [`docs/`](docs/) | Parts list, wiring, build notes, how to use it |

## Getting started

1. Get the parts: [docs/bom.md](docs/bom.md)
2. Print the case: [docs/build.md](docs/build.md)
3. Wire it up: [docs/wiring.md](docs/wiring.md)
4. Flash the firmware: [firmware/README.md](firmware/README.md)
5. Learn the keys: [docs/usage.md](docs/usage.md)

![Wiring](docs/img/wiring.png)

## Status

It's been on my wall and in daily use. A few things are specific to my build and are called out
where they matter: the order my keypad cable landed on the PCF8574, and a KY-040 whose push
button switches to 3.3 V instead of ground. Both are one-line changes in the firmware.

The touch screen is wired and working, but it's mainly used to wake the screen. If you want to
lean on touch more, check that taps line up with the picture first (the firmware logs every
touch with its coordinates).

## Credits

Built on [ESPHome](https://esphome.io) and the [Grocy](https://grocy.info) REST API. Scanner
commands come from GROW's GM861 user manual (V1.2.4).
