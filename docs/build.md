# Building it

The finished unit is about 122 × 165 × 60 mm including the wall plate. Screen at the top, keypad
and knob below it, scanner in a 45° chamfer along the bottom edge looking down and forward. Hold
things 5-25 cm below or in front of it. USB-C comes in on the left side, the rocker and the buzzer
slots are on top, and the lock screw is underneath.

![Exploded view](img/render-exploded.png)

## Printing

PETG for everything except the lenses. No supports needed for any part.

| Part | Orientation | Notes |
|---|---|---|
| `housing.stl` | back on the bed | The big one |
| `panel.stl` | face on the bed | |
| `keypad_frame.stl` | top face on the bed | |
| `wallplate.stl` | wall side on the bed | Large and flat; use a brim |
| `esp_holder.stl` | back on the bed | |
| `lenses.stl` | flat | Clear or natural filament, 100% infill. Three 2 mm discs that diffuse the mode lights. |
| `magnet_test.stl` | flat | Only if you're using magnets: one pocket, to check the fit before printing the plate |

The STLs are exported from [`hardware/cad/grocy_wall_unit.scad`](../hardware/cad/grocy_wall_unit.scad).
Set `part` at the top and export (OpenSCAD 2021.01 or newer). Most dimensions are parameters,
so it's easy to adjust for a slightly different screen or scanner.

**Check one thing before printing the panel.** `dsp_glass_x0` is the distance from the screen
board's left edge (the side without the header) to the edge of the glass. It's 5.5 mm in the
model. Measure yours; if it's different, change it and re-export the panel.

## Assembly

### 1. Inserts
Heat-set 4 M3 inserts into the panel ribs and 1 into the lock boss in the housing floor.

### 2. Front panel (on the bench)
1. Lay the screen face down into the window from behind, glass against the lips. Four M2.5 × 8
   through the board's corner holes into the bosses. Snug, not tight.
2. Encoder through its hole, nut on the front.
3. Mode lights: into each of the three tubes behind the marks drop a lens (flat side first), then
   the LED board, LED facing the lens. A dot of hot glue on the board's edge holds it. Chain order
   is −, X, +.
4. Keypad in its frame, 4 × M2.5 × 14 countersunk.

### 3. Housing
1. **Scanner:** push it through the round hole in the chamfer from outside (flange outside) and
   screw its nut on from inside. Hand-tight plus a quarter turn.
2. **Rocker:** push into the hole in the top until it clicks.
3. **Buzzer:** face up, slide it into the channel under the roof on the left until it touches the
   back wall. Dot of hot glue if it's loose.
4. **USB-C socket:** hold the extension's female end against the opening low on the left wall,
   socket facing out, and screw it on from outside through the two slots.
5. **ESP holder:** screw it onto the two posts on the back wall (2 × M2.5 × 8, heads sink into the
   plate) *before* fitting the board, because the board covers the left screw.
6. **ESP32:** labelled side (pins) facing you, the edge with all the wires on top, USB-C on the right.
   Drop the bottom edge into the channel (a small tooth sits between two pins so it can't slide),
   then press the top edge back until the hook clicks over the top header. There's about 45 mm to
   the right-hand wall for the USB plug. To take it out, lift the hook and tilt the top forward.
7. **Bus board:** top left of the back wall between the corner guides, 4 × M2.5 × 6. Plug the 470 µF
   capacitor into VCC and GND (stripe to GND).
8. **PCF8574:** into the low border in the middle of the back wall, then hot glue along the border.

### 4. Wire it
See [wiring.md](wiring.md). Then fit the panel with 4 × M3 × 8 countersunk through the side walls.

### 5. Mount it
The wall plate goes on the wall, the housing slides down onto its dovetail rail, and one M3 × 12
from underneath locks it.

- **Screws:** three 4 mm countersunk wood screws through the centre line.
- **Magnets:** six pockets on the back for 12 × 2.5 mm disc magnets, two columns by three rows. For
  four magnets use the top and bottom rows. Print `magnet_test.stl` first. The pockets are 12.3 mm
  across and 2.7 mm deep, so the magnets sit just below the surface. A drop of superglue if they're
  loose.
