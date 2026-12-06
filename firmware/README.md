# Firmware

ESPHome, built with the ESP-IDF framework. Last built with ESPHome 2026.11.

| File | |
|---|---|
| `grocy-reader.yaml` | The firmware |
| `includes/grocy_helpers.h` | Date parsing, URL encoding and number formatting. Plain C++, no ESPHome dependencies. |
| `secrets.example.yaml` | What goes in `secrets.yaml` |
| `extras/grocy-reader-debug.yaml` | Diagnostic build, see below |

## Setup

1. Copy `grocy-reader.yaml` and the `includes/` folder into your ESPHome config directory.
2. Add the entries from `secrets.example.yaml` to your `secrets.yaml`:
   - `wifi_ssid`, `wifi_password`
   - `grocy_reader__grocy_url`: your Grocy base URL, no trailing slash
   - `grocy_reader__grocy_api_key`: from Grocy, under Settings > Manage API keys
   - `grocy_reader__api_key`: ESPHome API encryption key (`openssl rand -base64 32`)
   - `grocy_reader__ap_password`: fallback hotspot and web page password
3. Check the `substitutions:` at the top: currency, timezone, auto-save delay and so on.
4. Flash it over USB the first time. Use the port marked **USB**; that's also where the logs go.
   After that it updates over Wi-Fi (the rocker has to be on).

The scanner sets itself up a few seconds after the first start: serial output, 9600 baud and the
scan mode. Look for `Scanner answered at 9600 baud` in the log.

## Network

The ESP has to reach Grocy over HTTP(S). If they're on different VLANs, allow the ESP's address
to Grocy's port. A blocked connection shows up as `HTTP Request failed: ESP_ERR_TIMEOUT` and
"Grocy unreachable" on the screen.

`verify_ssl` is off, so self-signed certificates work.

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
behaving. Put it next to `grocy-reader.yaml` (it uses the same `includes/` and secrets) and flash it.
Every 10 seconds it logs a status report: Wi-Fi, the state of the I²C lines, the keypad board,
touch, screen, rocker, scanner line, backlight and chip temperature. It also:

- tests every PCF8574 pin and logs which two pins a keypad key joins, so a wrong or dead keypad
  line shows up without opening the case
- shows what the knob's push button connects to (GND or 3.3 V)
- logs everything the scanner sends, in hex
- serves the live log at `http://<device-ip>/` without a password
- doesn't sleep when the rocker is off

Flash the normal build again when you're done.
