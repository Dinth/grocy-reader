# Using it

## Modes

Turn the knob to pick what a scan does. The mark behind the knob lights up and the bar at the top
of the screen changes colour:

| Mark | Mode | Colour |
|---|---|---|
| − | Consume | green |
| X | Consume, spoiled | orange |
| + | Purchase | blue |
| one click past + | Stock check | all three white |

The mode is remembered after a restart.

## Scanning

Scan something and it's looked up in Grocy. The screen shows the product, the amount (1 by
default), how many you have in stock now and how many there will be afterwards. While it waits the
mode light pulses. If you don't touch anything it's saved after 4 seconds (the auto-save delay, see
[Settings](#settings)), and all three lights flash green. They flash red if something went wrong,
and the reason is on screen.

Press any key before it saves and the timer stops, so you can change things:

| Key | |
|---|---|
| 0-9 | Amount. Just start typing. |
| `*` | Decimal point (0.5, 1.25 ...) |
| `A` | Price per unit (purchase only) |
| `B` | Purchase: best-before date, see below. Consume: mark it opened instead, see below. |
| `C` | Amount |
| `*` | Purchase, with nothing being typed: where it goes (fridge, freezer, pantry ...) |
| `D` | Delete a digit. With nothing being typed, cancels the item. |
| `#` | Finish the field. Press again to save. |

Best-before dates: `7` is 7 days from today, `2510` is 25 October, `251026` or `25102026` is a
full date, and `*` means it never expires. Leave it empty to use the product's default.

**Opened, not used up.** For milk, jars and sauces: in consume mode press `B` and the screen says
"mark OPENED", and the green consume light blinks. Saving then marks that amount as opened instead of taking it out of stock, and
Grocy starts counting down the product's "use within X days after opening". Press `B` again to
switch back to using it up.

**Where it goes.** When buying, the bottom line shows where the item will be stored: the
product's usual place in Grocy. `*` steps through your Grocy storage places. Putting something in
a freezer that normally lives elsewhere gives it the product's "after freezing" best-before days,
and putting something that normally lives in a freezer anywhere else gives it the "after thawing"
days, unless you typed a date yourself (or the product has no such days set in Grocy).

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

## Undo

Saved the wrong thing, in the wrong mode or the wrong amount? With nothing on screen press `D`. The
screen asks "Undo -1 Milk?"; press `#` (or push the knob) within 6 seconds to undo it. Any other
key or a scan leaves it alone. Grocy reverses the whole save, so stock, dates and prices are as
they were. Only the last save can be undone. A save still waiting for Grocy is simply dropped; if
it's being sent at that moment, the screen says "Undoing..." until Grocy has answered.

## Stock check

Turn the knob one click past + (the three lights go white). Scanning now changes nothing: the
screen shows how many there are, how many are open, the best-before dates of what's in stock, and
where it's kept.

If the count is wrong, type the real number and press `#`. Grocy corrects the stock (its
inventory function) and logs it. `D` or a knob press puts the item away without changing anything,
and so does leaving it for 30 seconds.

## When nothing's happening

15 seconds after the last result the screen switches to an overview: on the left what's due
within the next few days (or already past its date), on the right what's below its minimum stock
in Grocy. It refreshes every 5 minutes and shortly after each save. How many days count as
"soon" is a setting.

## When Grocy can't be reached

The unit keeps working. A scan is still shown and saved, using the product name from a copy of
Grocy's product list it keeps (refreshed every 30 minutes). Saves wait in memory and the top
right corner shows "3 waiting". Every 30 seconds it tries again. Once Grocy answers, the waiting
saves go out one by one, in order, even while you carry on scanning. New saves join the end of the
list until it's empty ("Sending soon"), so everything reaches Grocy in the order you scanned it.
If Grocy refuses one (not enough in stock, say), it's dropped and the reason is shown, once
you've stopped using the unit for a few seconds.

The same happens when Grocy answers with an error that isn't about the save itself: a server
error, a reverse proxy saying Grocy is down (502, 503), a timeout, or the API key being refused.
Those saves wait too, and are sent once Grocy accepts them.

Up to 30 saves can wait (fewer if they have very long names or barcodes). Waiting saves survive
the rocker being switched off, a restart or a crash, but not a power cut. Stock check needs
Grocy, so it says "Grocy unreachable".

## No barcode?

For loose items or boxes where the barcode is missing or won't read:

1. With nothing on screen, press `A` (or tap the screen).
2. Type part of the name, old-phone style: `2` = a b c, press again for the next letter; `0` is a
   space. The key map is on screen.
3. The first three matching products show up, labelled A, B and C. Press the letter to pick one,
   or `#` for the first. Polish (and other) accents don't matter: `zol` finds "Żółty ser". Words
   can be in any order.
4. From there it's the same as a scanned item.

`D` deletes a letter; on an empty search it closes it. Holding the knob closes it too, and so does
scanning a barcode. It only finds products that already exist in Grocy. The search runs on the
unit's own copy of the product list, so it's instant; a product added in the last 30 minutes is
found by asking Grocy instead.

## Turning it off

The rocker on top switches off the scanner. Two seconds later the screen and lights go off and the
ESP goes into deep sleep. Switch it back on and it's ready again in a couple of seconds.

Nothing is lost by switching off straight after a scan. A save that's on its way to Grocy is
finished first. An item still on screen that would have saved itself is kept with the waiting
saves and sent after the next start. An item you were still changing (you'd pressed a key) is
dropped, as if you'd cancelled it.

It has to be on to update the firmware over Wi-Fi or to read its logs.

The screen also goes dark by itself after 2 minutes of nothing (a setting). The mode light stays
on at half brightness. A key, the knob, a touch or a scan wakes it.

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
scanner powers up, writing it again only if it's different. It also checks that the scanner still
sends barcodes over its serial wire (a configuration barcode from the scanner's manual can switch
that to USB) and puts it back if not. Holding the knob for about 8 seconds reruns the full scanner
setup.

## Settings

On the device's web page, remembered after a restart, no reflash needed:

| Setting | Default | |
|---|---|---|
| Auto-save delay | 4 s | 0 = always wait for `#` |
| Screen sleep after | 120 s | |
| Repeat-scan window | 3 s | How long a barcode has to be out of view before it counts again |
| Idle screen: due within | 3 days | What counts as "due soon" on the overview |
| Beeps | on | All sounds (except Test beep) |
| Knob click sound | on | The ticks when turning or pushing the knob |

The defaults come from the `substitutions:` at the top of the firmware.

## Web page and Home Assistant

The device has a small web page at `http://<device-ip>/` (user `admin`, password is the
`grocy_reader__ap_password` secret). From there you can change the settings above and the scanner
mode, run the scanner setup or check the last scan.

If you add it to Home Assistant through the ESPHome integration you get the same things as
entities: Mode, Last barcode, Last product, Last result, Scanner power, Screen backlight, Mode
lights, the settings, Scanner mode, Scanner setup and Test beep.
