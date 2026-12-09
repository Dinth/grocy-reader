# Firmware

ESPHome, built with the ESP-IDF framework. Needs ESPHome 2026.11 or later.

| File | |
|---|---|
| `grocy-reader.yaml` | The firmware |
| `components/grocy_helpers/` | Date parsing, URL encoding, number formatting, the name search (accent-free, one key per letter) and the offline queue. Plain C++ in `grocy_helpers.h`, packaged as an ESPHome external component that the firmware fetches from GitHub. The firmware and this file belong together: use both from the same version. |
| `secrets.example.yaml` | What goes in `secrets.yaml` |
| `extras/grocy-reader-debug.yaml` | Diagnostic build: the firmware plus extra checks, see below |

## Setup

The easiest way is a short file in your ESPHome config directory that pulls the firmware from
GitHub, so every build uses the latest version. Save it as `grocy-reader.yaml`:

```yaml
substitutions:
  name: grocy-reader
  helpers_refresh: 0s            # fetch the helper code at every build too, so it matches
  helpers_ref: main              # version of the helper code: keep it the same as ref: below
  # anything else from the substitutions at the top of the firmware, e.g.
  # currency: "€"

packages:
  grocy_reader:
    url: https://github.com/Dinth/grocy-reader
    ref: main
    files: [firmware/grocy-reader.yaml]
    refresh: 0s                  # fetch again at every build

wifi:
  use_address: 192.168.1.50      # optional, see Network below
```

Your own settings go in this file: it's merged over the firmware, so a key here wins. ESPHome
fetches the firmware when it validates or builds, and the helper code with it (also from GitHub).
It doesn't flash by itself: press Install in ESPHome when you want the new version on the unit.

To pin a known-good version instead of following `main`, set `ref:` to a tag or commit, and
`helpers_ref:` under `substitutions:` to the same one. The helper code is fetched separately, so
leaving it on `main` mixes versions; when they don't fit together the build fails.

Or copy `grocy-reader.yaml` into your ESPHome config directory and edit it there.

Either way:

1. Add the entries from `secrets.example.yaml` to your `secrets.yaml`:
   - `wifi_ssid`, `wifi_password`
   - `grocy_reader__grocy_url`: your Grocy base URL, no trailing slash
   - `grocy_reader__grocy_api_key`: from Grocy, under Settings > Manage API keys
   - `grocy_reader__api_key`: ESPHome API encryption key (`openssl rand -base64 32`), also used
     for updates over Wi-Fi
   - `grocy_reader__ap_password`: fallback hotspot and web page password
2. Check the `substitutions:` at the top: currency, timezone, and the starting values of the
   settings (auto-save delay, screen sleep, idle brightness, repeat-scan window, "due soon" days). Those can be
   changed later on the device's web page without reflashing.
3. Flash it over USB the first time. Use the port marked **USB**; that's also where the logs go.
   After that it updates over Wi-Fi (the rocker has to be on).

Updates over Wi-Fi are encrypted with the API key, and only someone who has that key can send
one. A unit whose current firmware was built with ESPHome 2026.9 or later takes such an update
as it is. If ESPHome says the device "did not offer encryption", the unit runs an older build:
update it once over USB, or upload the firmware file on the device's web page, and it works over
Wi-Fi from then on.

The scanner sets itself up a few seconds after the first start: serial output, 9600 baud and the
scan mode. Look for `Scanner answered at 9600 baud` in the log.

## Network

The ESP has to reach Grocy over HTTP(S). If they're on different VLANs, allow the ESP's address
to Grocy's port. A blocked connection shows up as `HTTP Request failed: ESP_ERR_TIMEOUT` in the
log; saves then wait on the unit ("3 waiting") until Grocy answers.

Requests to Grocy run in the background, so the screen, keys and knob keep working while the
unit waits for an answer. Only opening the connection still holds everything up, for as long as
the HTTP timeout (2 s, `timeout:` under `http_request:`) when Grocy's machine can't be reached at
all. That's why the unit asks less and less often while Grocy is away, and only when nobody's
using it. Raise the timeout if your Grocy is slow or reached over the internet. Saves have their
own, longer one (`save_timeout`, 8 s), so that a slow Grocy still gets to answer. A save that
gets no answer is looked for in Grocy's stock journal before it's sent again. The background
requests below wait longer too (`background_timeout_ms`, 6 s); a scan doesn't wait behind one,
it's dropped and asked again later.

A Grocy that connects but doesn't answer in time shows up as `HTTP Request failed; URL: ...;
Code: -1`. For a lookup the item is then shown without Grocy, as when it can't be reached. For
the copy of the product list, the same page is asked for again 10 seconds later. If you see it
often, Grocy is taking more than 2 seconds for some answers: `Grocy took 1.8 s to answer a small
question` in the log shows how close it runs. Raise `timeout:` then.

In the background, while nobody's using it, the unit asks Grocy:

- once a minute, whether anything changed (`/api/system/db-changed-time`). It's a very small
  request, and it's also how the unit notices that Grocy is back.
- for the overview on the idle screen (`/api/stock/volatile`): when something changed, after a
  save, when the day changes, and at least once an hour
- for a copy of the storage places, products and barcodes (`/api/objects/...`, one page a
  second): when something changed, at most every 30 minutes

A few more requests are made only when needed:

- the name search asks Grocy when the unit's own copy of the products has no match or isn't
  there yet (`/api/objects/products` with a regular-expression filter, which Grocy 4 supports)
- a barcode whose unit is neither the product's stock unit nor its purchase unit needs the
  conversion (`/api/objects/quantity_unit_conversions_resolved`)
- a save that got no answer is looked for in the stock journal before it's sent again
  (`/api/system/time`, then `/api/objects/stock_log`). If the API key can't read those, the
  save is simply sent again.

The API key needs read access to those, which a normal Grocy API key has. If yours can't read
`db-changed-time`, the unit falls back to the overview every 5 minutes and the copy every 30.

`verify_ssl` is off, so self-signed certificates work. Opening an https connection is slow work
for the ESP, and the unit doesn't react while it does it; if Grocy is on your own network, its
plain `http://` address makes every scan feel quicker.

If ESPHome can't find the device by name (mDNS doesn't cross VLANs), give it a fixed DHCP lease
and set `use_address` under `wifi:`.

## Things you might need to change

| Symptom | Change |
|---|---|
| Picture upside down | `screen_rotation: "270"` |
| Colours look like a negative | `invert_colors: false` under `display:` |
| Picture glitches | `data_rate: 10MHz` |
| Some keypad keys come out as other keys | Reorder the `rows:` / `columns:` pins under `matrix_keypad:` |
| Knob press does nothing | Your KY-040 probably switches to GND: set `pullup: true` and `inverted: true` on `knob_button` |
| One knob click moves two steps | `enc_steps_per_click: "2"` |
| Knob turns the wrong way | Swap `pin_a` and `pin_b` |
| Touch taps land in the wrong place | Add `transform:` (`swap_xy`, `mirror_x`, `mirror_y`) under `touchscreen:`. Every touch is logged with its coordinates. |

## Debug build

`extras/grocy-reader-debug.yaml` is the same firmware with extra checks, for when the wiring isn't
behaving. It only holds the extras and pulls in `grocy-reader.yaml` from one folder up, so keep
the two where they are in the repository. Flash it the same way as the normal build (it uses the
same secrets); as a package, use `files: [firmware/extras/grocy-reader-debug.yaml]`.
Every 10 seconds it logs a status report: Wi-Fi, the state of the I²C lines, the keypad board,
touch, screen, rocker, scanner line, backlight and chip temperature. It also:

- tests every PCF8574 pin and logs which two pins a keypad key joins, so a wrong or dead keypad
  line shows up without opening the case
- shows what the knob's push button connects to (GND or 3.3 V)
- logs everything the scanner sends, in hex
- serves the live log at `http://<device-ip>/` without a password
- doesn't sleep when the rocker is off

Flash the normal build again when you're done.
