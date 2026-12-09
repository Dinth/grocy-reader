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

Press a key before it saves to change things. Every key starts the countdown again, and from the
first key on it's twice the auto-save delay and at least 8 seconds, so there's time to type.
When it ends, the item is saved with what you typed: scan, `3`, walk away saves 3. The countdown
is on screen the whole time. It waits while a field you opened is still empty, so you can read the
date off the packet first. `#` saves at once.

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

**Buying.** In purchase mode the amount and price start from what Grocy knows, as on Grocy's own
purchase page:

- the amount is the one stored with that barcode in Grocy (a 6-pack's barcode with amount 6 adds
  6). If the barcode has no amount, it's one of the product's purchase unit: with "1 pack = 10
  pieces" a scan adds 10. The screen always shows stock units ("x10"), and a number you type is
  in stock units too.
- the price is what the product cost last time, per stock unit. `A` changes it.

Scanning the same barcode again adds one more pack, and `3` typed before the scan means three of
them. Products weighed with their container (tare weight) start at 1, as before.

**Opened, not used up.** For milk, jars and sauces: in consume mode press `B` and the screen says
"mark OPENED", and the green consume light blinks. Saving then marks that amount as opened instead of taking it out of stock, and
Grocy starts counting down the product's "use within X days after opening". Press `B` again to
switch back to using it up.

**Where it goes.** When buying, the bottom line shows where the item will be stored: the
product's usual place in Grocy. `*` steps through your Grocy storage places. Putting something in
a freezer that normally lives elsewhere gives it the product's "after freezing" best-before days,
and putting something that normally lives in a freezer anywhere else gives it the "after thawing"
days, unless you typed a date yourself. A product with no such days set in Grocy keeps its usual
best-before days. The screen shows the date it will get ("BB +7d").

Three things don't save by themselves and wait for a key instead: what you typed isn't valid (a
date that doesn't exist), you're using more than Grocy has in stock (see below), or the auto-save
delay is set to 0. Left like that for 2 minutes, the item is dropped, with a beep, as if you'd
cancelled it.

**Amount first.** With nothing on screen, type the amount and then scan: `3`, scan, and the item
comes up as 3. `*` is the decimal point, `D` deletes. The amount is forgotten if no scan follows
within 15 seconds.

**More than there is.** If you use up (or mark as spoiled or opened) more than Grocy has in stock,
Grocy would refuse the save. So the unit beeps, doesn't count down, and says "Only 2 in stock
# = use 2": press `#` to use what there is, type another amount, turn the knob to another mode, or
cancel with `D`. With nothing in stock at all it says "Not in stock"; `#` then sends it to Grocy
anyway, which gives its own answer. (Products that Grocy weighs with their container, "tare
weight", are left to Grocy.)

The knob works while an item is on screen too:
- turning it with a field open changes the value: amount ±1, price ±0.10, date ±1 day
- turning it otherwise switches the mode for this item
- a short press is the same as `#`
- holding it for a second cancels the item

If you scan the next thing before the first one is saved, the first one is saved straight away,
with whatever you typed for it, and the next one comes up. Scan several quickly and they're taken
one after the other. Only if the first one can't be saved as it stands (a date that doesn't exist)
does it stay, and the unit asks you to save (`#`) or cancel (`D`) it first. One that asks for more
than there is in stock is skipped with an error beep, and the next one comes up.

Scanning the item that's on screen again adds 1 to it. Holding the same barcode in front of the
scanner doesn't: a repeat is ignored until the barcode has been out of view for 3 seconds (the
repeat-scan window, see [Settings](#settings)). After a save the same barcode counts as a new scan.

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
in Grocy. It stays on screen, dimmed, for as long as nobody uses the unit (see
[Turning it off](#turning-it-off)). It refreshes when something changes in Grocy (the unit asks once a minute), shortly
after each save, and when the day changes. How many days count as "soon" is a setting. The time
is in the top left corner. While Grocy can't be reached, a line at the bottom says so and from
when the two lists are ("Grocy unreachable: this is from 14:05").

## When Grocy can't be reached

The unit keeps working. A scan is still shown and saved, using the product name from a copy of
Grocy's product list it keeps (copied again when Grocy's data has changed, at most every 30
minutes). Saves wait on the unit and the top right corner shows "3 waiting". While nobody's using
it, the unit asks Grocy whether it's back: after 30 seconds, then less often, up to every 2
minutes. A scan asks too. Once Grocy answers, the waiting saves go out one by one, in order, even
while you carry on scanning. New saves join the end of the list until it's empty ("Sending
soon"), so everything reaches Grocy in the order you scanned it. The counter in the corner goes
down as they go, and when the last one has gone there's one beep and "Sent 5 waiting saves".
If Grocy refuses one (not enough in stock, say), it's dropped and the reason is shown, once
you've stopped using the unit for a few seconds.

The same happens when Grocy answers with an error that isn't about the save itself: a server
error, a reverse proxy saying Grocy is down (502, 503), a timeout, or the API key being refused.
Those saves wait too, and are sent once Grocy accepts them.

Up to 30 saves can wait (fewer if they have very long names or barcodes). Waiting saves survive
the rocker being switched off, a restart, a crash and a power cut. Stock check needs Grocy, so it
says "Grocy unreachable".

A save waits up to 8 seconds for Grocy's answer (`save_timeout`) before it's kept for later. No
answer doesn't have to mean it didn't arrive: Grocy may only have been slow. So before that save
is sent again, the unit looks in Grocy's stock journal for it (same product, kind and amount, made
since it went out). If it's there, it isn't sent a second time, and `D` can still undo it. Until
that's settled, `D` says "Not sure it reached Grocy".

The one case left: if the unit restarts or is switched off between the save going out and Grocy
coming back, it no longer knows that save was in doubt and sends it again. Check Grocy's stock
journal if that ever leaves a count one too high.

## No barcode?

For loose items or boxes where the barcode is missing or won't read:

1. With nothing on screen, press `A` (or tap the screen).
2. Press the key each letter is on, once per letter: `6455` for "milk" (`6` = m n o, `4` = g h i,
   `5` = j k l). The key map is on screen. `0` is a space between words, and a digit in a name is
   its own key.
3. Products with a word that starts that way show up as you type, three at a time, labelled A, B
   and C; names that start with what you typed come first. The top line shows the letters your
   keys stand for in the first match. Press A, B or C to pick one, or `#` for the first. `*`
   shows the next three ("more 2/4" on the key map). Polish (and other) accents don't matter:
   `965` finds "Żółty ser". Words can be in any order.
4. From there it's the same as a scanned item.

`D` deletes a key; on an empty search it closes it. Holding the knob closes it too, and so does
scanning a barcode. It only finds products that already exist in Grocy. The search runs on the
unit's own copy of the product list, so it answers as you type. If the copy has nothing (a
product you've just added in Grocy), or isn't there yet (in the first minute after switching
on), Grocy is asked instead; that takes a moment longer and looks at the first four or five keys
of the first word.

## Turning it off

The rocker on top switches off the scanner. Two seconds later the screen and lights go off and the
ESP goes into deep sleep. Switch it back on and it's ready again in a couple of seconds.

Nothing is lost by switching off straight after a scan. A save that's on its way to Grocy is
finished first. An item still on screen that would have saved itself is kept with the waiting
saves, with what you'd typed for it, and sent after the next start. One that wouldn't have (see
[Scanning](#scanning)) is dropped, as if you'd cancelled it.

The same goes for a restart: after a firmware update, from the web page, or by itself when
there's been no Wi-Fi for 15 minutes. What's on screen is kept with the waiting saves first.

It has to be on to update the firmware over Wi-Fi or to read its logs.

After 2 minutes of nothing (a setting) the screen dims to the idle brightness (20 %, also a
setting), so the overview and the time stay readable from across the room. Set the idle
brightness to 0 and the screen goes dark instead; the overview is then not fetched until the
screen is back on. The mode light stays on at half brightness. A key, the knob, a touch or a scan
brings the screen back to full brightness. Wi-Fi dropping out or coming back doesn't.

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
| Screen sleep after | 120 s | When the screen dims |
| Idle screen brightness | 20 % | How bright it stays after that; 0 = dark |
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
