// ═══════════════════════════════════════════════════════════════════
//  Grocy Reader: wall-mounted barcode scanner for Grocy  (v7.9)
//  GROW GM861 · ESP32-S3-DevKitC-1 N16R8 · 3.5" IPS SPI touch screen (ST7796) · PCF8574
//  ready-made 4×4 hard-plastic keypad (~68×66×10 mm) · EC11 rotary encoder
//  3× WS2812B mode lights behind the knob marks · KCD1 rocker · buzzer
//  OpenSCAD 2021.01 or newer.  Set `part`, press F6, export STL.
//
//  Parts:
//    housing   main shell: back, sides, top, and a 45° chamfer along the
//              bottom front edge that holds the scanner. Prints BACK DOWN,
//              no supports.
//    panel     vertical front panel: screen window + its 4 screw bosses, mode
//              knob with lit marks, keypad mounting. Prints face down. Fixed
//              with 4× M3 through the sides.
//    wallplate screws to the wall (or holds 12x2.5 mm magnets); dovetail rail + ledge.
//              The housing drops onto it and is locked from underneath.
//    (retainer: only for the bare GM861S module, scan_threaded = false)
//
//  Component sizes are from listings — measure yours and adjust.
// ═══════════════════════════════════════════════════════════════════

part = "assembly"; // [assembly, exploded, housing, panel, wallplate, magnet_test, retainer, keypad_frame, lenses, esp_keeper, esp_holder]
// v7.5: ESP32-S3 moved to the middle of the back band (pad + feet + two-screw keeper),
//       USB-C through a panel-mount extension in the left wall, SYLEN bus board on the back wall,
//       PCF8574 moved up 10 mm.

$fn = 64;

/* [Fit] */
fit    = 0.25;
dt_fit = 0.25;

/* [Housing] */
W        = 122;    // outside width (v7: wide enough for the 98 mm screen board between the ribs)
H        = 165;    // outside height
Dp       = 55;     // outside depth (wall to front face) (v7.2: +9 mm so the ESP32's plugs clear the scanner chamfer)
ch       = 26;     // chamfer leg (45°) along the bottom front edge
wall     = 2.4;
panel_t  = 2.4;    // = wall, so the panel sits flush

/* [Back channel + wall plate] */
rail_base_w = 12;        // narrow enough that the channel ceiling is a short bridge
rail_top_w  = 16;
rail_h      = 4;
band_t      = 7;           // back wall thickness under the channel
band_w      = 37;
top_stop    = 6;           // closed top end of the channel
plate_t     = 3;
ledge_h     = 6;
ledge_d     = 16;
wood_d      = 4.5;
wood_head_d = 8.6;
lock_y      = -11;         // lock screw position (under the housing)
// v7.9: magnets in the back of the wall plate (12 x 2.5 mm discs). The plate gets mag_back
// thicker on the WALL side only, so the rail, ledge and housing fit don't change.
mag_d       = 12;          // magnet diameter (given)
mag_h       = 2.5;         // magnet thickness (given)
mag_fit_d   = 0.3;         // pocket = 12.3 mm: snug press fit in PETG; check with part=magnet_test first
mag_sink    = 0.2;         // magnet sits 0.2 mm below the wall face, so it can never hold the plate off the wall
mag_back    = 1.5;         // extra plate thickness on the wall side (3 -> 4.5 mm), leaves 1.8 mm behind each magnet
plate_w     = 110;         // v7.9b: wall plate width (was band_w = 37). 6 mm narrower than the housing each side, so it stays hidden
mag_x       = 45;          // two columns near the plate's outer edges (screws stay on the centre line)
mag_z       = [10, 76, 142];   // three rows: 6 pockets. For 4 magnets fill the top and bottom rows.

/* [Inserts] */
insert_hole_d = 4.0;       // M3 heat-set insert (Ø4.6 OD). 2.8 for self-tap
insert_depth  = 6.0;
m3_clear      = 3.4;
m3_csk_d      = 6.4;

/* [Panel stops — rails on the side walls behind the panel's ribs] */
panel_stops = false;       // not needed with the overlapping panel (kept as an option)
stop_w      = 4;           // how far the rail sticks out from the wall (ribs are 7 mm wide)
stop_gap    = 0.1;         // clearance behind the ribs

/* [Overlapping panel front] */
panel_overlap = true;      // face plate sits in front of the housing edges, full width, up to the top

/* [Panel ribs] */
rib_t       = 7;
rib_d       = 9;
rib_v       = [10, 130];
rib_screw_v = [22, 118];

/* [Keypad — ready-made 4×4 hard-plastic, front mounted] */
kp_back     = 3;           // backing frame behind the panel, for the corner screws
kp_size     = [65.4, 64];  // black keypad body, measured (without the solder tab)
kp_u        = -22.0;       // centre across the panel (v7: left, the knob sits to its right)
kp_v        = 42.5;        // centre up the panel (v7: below the screen)
kp_holes    = true;        // M2.5 pilot holes for its corner screws
kp_hole_in  = [2.2, 2.5];  // hole centres in from each corner (holes 61 × 59 mm apart, as in v5)
kp_tab      = [50, 5.5];   // solder tab below the keypad: [width, how far it sticks out]
kp_pads_w   = 28;          // width of the solder-pad area in the middle of the tab
kp_tab_at   = 0;           // tab centre offset along the bottom edge (0 = centred)
kp_t        = 7.3;         // keypad thickness, back of the board to the top of the black surface
kp_keys     = [50, 46];    // key area, outer edge to outer edge [1→A, 1→*]
kp_key_cap  = 8.5;         // key cap height (sets the row spacing for the labels)
kp_keys_off = [0, 0];      // key area offset from the body centre, if not centred
kp_label_on = false;       // v7: key hints are shown on the screen instead (no room beside the keypad)
kp_labels   = ["£", "Date", "Qty", "Del"];   // engraved beside A, B, C, D
kp_note     = ["* = .", "# = OK"];   // engraved under the Del label
font = "Liberation Sans:style=Bold";

/* [Keypad frame — sits over the keypad, hides its edges and the solder tab] */
bz_wall     = 2.0;         // side wall thickness
bz_top      = 1.6;         // top plate thickness (keys stay ~1.4 mm proud)
bz_gap      = 0.5;         // side clearance round the keypad body and tab
bz_win      = 2.0;         // window margin round the key area
bz_bevel    = 0.8;         // 45° bevel on the window edge, for fingers
bz_r        = 2.0;         // outer corner radius
m25_clear   = 2.8;
m25_csk_d   = 5.0;

/* [Screen — 3.5" IPS SPI, ST7796 + FT6336U touch (Elecrow-style module), landscape] */
use_display  = true;
dsp_pcb      = [98, 55.5];   // board, measured
dsp_hole_d   = 3.0;          // corner holes, measured
dsp_hole_in  = 3.1;          // hole centre in from both edges (1.6 mm of board outside a 3 mm hole)
dsp_glass    = [85, 55.5];   // glass, measured (full board height)
dsp_glass_x0 = 5.5;          // glass left edge from the board's left edge (header on the right). CHECK
dsp_glass_y0 = 0;            // glass bottom edge from the board's bottom edge
dsp_stack    = 4.6;          // board front to glass front (6.2 overall − 1.6 board)
dsp_pcb_t    = 1.6;
dsp_header   = 9.2;          // header pins behind the board, measured
dsp_win      = [82, 52.5];   // window, centred on the glass: 1.5 mm lips hold the glass edges
dsp_v1       = 136.0;        // board top edge up the panel (just under the housing roof)
dsp_boss_d   = 4.4;          // screw bosses on the strips beside the glass
dsp_pilot    = 2.0;          // M2.5 self-tapping
dsp_boss_gap = 0.1;          // boss slightly taller than the glass stack, so the board, not the glass, takes the screw load

/* [OLED — 1.3" SH1106 I2C (v6 and earlier)] */
use_oled     = false;
oled_u       = -20;
oled_v0      = 92;         // PCB bottom edge up the panel
oled_pcb_w   = 35.4;
oled_pcb_h   = 33.5;
oled_pcb_t   = 1.6;
oled_glass_t = 1.6;
oled_win     = [32, 18];
oled_win_v   = 14.5;
oled_win_du  = 0;

/* [Mode knob — EC11 rotary encoder (bare or KY-040 module)] */
rot_u        = 31.6;      // v7.1: beside the keypad; LED tubes clear the keypad backing and the panel rib
rot_v        = 37;
rot_hole_d   = 7.4;      // EC11 M7 bushing
enc_board    = [20, 27];  // KY-040 board behind the panel, pins pointing down (bare EC11 is smaller)
enc_depth    = 20;        // board + pins + wires
rot_tab      = false;
rot_tab_r    = 8.0;
rot_tab_d    = 3.2;
rot_step     = 30;
rot_marks    = ["-", "X", "+"];
rot_mark_r   = 24.5;      // v7.1: wider, so the LED tubes have a wall between them
mark_size    = 5;
engrave      = 0.6;
mode_lights  = true;       // marks cut through, lit from behind by 3 RGB LEDs
led_pcb_d    = 11.0;       // bore for a bare 10 mm round WS2812B board (v7.1: was 10.6, too tight)
led_pocket   = 1.2;        // bore starts this far into the panel (leaves a 1.2 mm skin with the symbol cut through)
led_wall     = 1.0;        // tube wall
led_lens_d   = 10.7;       // translucent lens disc in front of each LED (print in clear or natural PETG/PLA)
led_lens_t   = 2.0;
led_stack    = 2.8;        // LED (1.6) + board (1.2)
led_collar   = led_lens_t + led_stack + 0.4 - led_pocket;   // tube length behind the panel

/* [Scanner — GM861 in a stainless threaded housing (M25), through the chamfer] */
scan_threaded = true;
scan_thread_d = 25.0;      // M25
scan_hole     = 25.6;      // hole for the thread
scan_flange_d = 28;        // front flange, sits on the outside of the chamfer
scan_flange_t = 3;         // estimate
scan_len      = 15;        // whole body, flange included
scan_nut_af   = 32;        // nut across flats: estimate, check yours
scan_nut_t    = 3;

/* [Scanner — bare GM861S module (v6 and earlier)] */
scan_d        = 20.9;
scan_h        = 6.2;
scan_s        = 0;         // across
scan_t        = 0;         // along the chamfer
ring_w        = 1.6;
window_flare  = 40;
tab_in        = 1.0;
retainer_span = 29;
m2_pilot      = 1.8;
m2_clear      = 2.4;

/* [On/off rocker — v7.7: in the top, right of centre (left of where the screen's pins are)] */
rk_cut     = [12.9, 19.2];  // [along Y, along X]  KCD1 (12-13.5 × 18.5-20 mm snap-in)
rk_x       = 20;
rk_y       = -20;
rk_panel_t = 1.6;
rk_depth   = 20;

/* [ESP32-S3 SuperMini — v7.5: upright on the middle of the back band, chip side forward,
     USB-C at the bottom (the extension's plug goes in from below), antenna at the top.
     Held by: a pad behind it (fits between the two rows of soldered pin ends, so it can't slide
     sideways; a strip of double-sided foam tape on it makes it rock solid), two small feet under
     the bottom corners, and a keeper across the top edge on two M2.5 screws.] */
mcu_x      = 0;             // board centre across
mcu_w      = 18.65;         // measured
mcu_l      = 23.65;         // measured
mcu_pcb_t  = 1.0;
mcu_z0     = 48;            // board bottom edge (room under it for the straight USB-C plug and its bend)
mcu_pad_t  = 2.5;           // pad between the band and the back of the board (pin ends stick out 1.5)
mcu_pad_w  = 12.6;          // fits between the two rows of soldered pin ends (measured: just over 13.3 mm apart inside)
pin_lean   = 30;            // pins lean outwards from straight out of the board
pin_len    = 8.5;           // header plastic + pin, from the board face
usbr       = [9.0, 3.3, 7.4];   // USB-C receptacle [w, thickness, length] on the chip side
usb_over   = 1.0;           // receptacle overhang past the PCB edge
hdr_t      = 2.5;           // header plastic on the front side
dupont_l   = 14;            // Dupont plug on the pins
mcu_foot   = [2.2, 3.0];    // feet under the two bottom corners [width across, height]
ek_post_x  = 17;            // keeper screw posts, either side of the board centre (v7.6: 17, keeps the steel screws ~15 mm from the antenna)
ek_side    = -1;            // which side of the antenna the free 5 mm gap is on, seen from the front: -1 left, 1 right
ek_strip   = [2.3, 6.3];    // keeper tab: 4 mm wide, centred in the ~5 mm gap between the antenna and the header (distance from board centre)
ek_lip     = 2.5;           // how far the keeper's tab reaches down over the board front

/* [ESP32-S3-DevKitC-1 N16R8 — v7.8: a separate holder screwed onto the two keeper posts.
     The housing is unchanged. The board lies horizontally, chip side towards the wall (its module
     stuck to the holder with foam tape), pins pointing forward, USB-C at the right-hand end,
     antenna at the left-hand end sticking out into free air.] */
esp_board  = "devkitc";     // [supermini, devkitc] which board the assembly shows
dk_pcb     = [57, 28.1];    // measured: main board length, width
dk_ant     = [6.8, 18];     // measured: antenna sticking out past the left end [length, width]
dk_stack   = 4.65;          // measured: pin-side face of the board to the top of the module
dk_pcb_t   = 1.6;           // standard board (preview only)
dk_row_in  = 1.35;          // header row centre in from the long edge (preview only)
dk_hdr_end = 0.5;           // headers start ~0.5 mm in from the board's ends (measured, roughly)
dk_x0      = -44;           // left end of the main board: 45.6 mm clear from the USB end to the right-hand wall for the plug
dk_z0      = 57;            // bottom edge of the board
eh_t       = 3.0;           // holder plate thickness
eh_pad     = 2.3;           // pad the module rests on: keeps the USB plug's moulding 0.5 mm off the plate
eh_ledge   = 2.0;           // ledge under the bottom edge
eh_fit     = 0.15;          // gap between the clips and the header plastic
eh_catch   = 0.7;           // how far the clips hook over the header plastic (the pins start ~1.0 mm in from the edge)
eh_clipt   = 1.4;           // clip lip thickness
eh_hook    = [4.0, 1.6];    // top snap hook [width, thickness]: sits in the gap left by the two free pins 3 and 46
eh_tooth   = 1.2;           // tooth between two bottom-row pins: stops the board sliding sideways
eh_gap     = 0.5;           // gap at the left-hand end stops
eh_corner  = 3.5;           // corner stops reach this far in from the long edges (the antenna starts at 5.05)
eh_cb      = [5.4, 1.9];    // counterbore for the M2.5 pan heads [diameter, depth]
dk_usb_h   = 3.2;           // USB-C socket shells above the chip side (typical; the spring takes up the difference)
dk_usb_z   = [6.9, 22.3];   // the two sockets together span this far in from the top (wired) edge, from the photo
dk_usb_in  = 4.8;           // socket bodies reach this far in from the USB end, from the photo
eh_spring  = [1.2, 0.6];    // spring tongue thickness, and how far it presses the sockets at rest

/* [USB-C panel-mount extension — left wall] */
usbp_y     = -20;           // socket centre, front-to-back
usbp_z     = 16;            // socket centre, height
usbp_open  = [13.2, 7.4];   // opening for the plug's moulding [along Y, along Z]: the plug goes right in
usbp_slot  = [17, 28];      // screw slots: any ear spacing from 17 to 28 mm fits
usbp_screw = 3.2;           // slot width (M3 or smaller)
usbp_head  = [26, 12, 18];  // socket head envelope inside [along Y, along Z, into the box]

/* [Bus board — SYLEN "Bus Expansion Board", 33 × 20.3 mm, 4 rows × 8 pins + an input connector] */
bus_size   = [35.2, 22.3, 1.6];  // v7.7: measured (the listing's 33 × 20.3 is too small)
bus_hole_in = [2.7, 2.1];   // hole centres in from the short / long edges: the photo's proportions scaled to the measured board (~29.8 × 18.1 apart). CHECK
bus_hole_d = 3.0;           // measured: M2.5 screws
bus_fit    = 0.5;           // clearance in the corner guides (generous: the measurement may be up to 1 mm big)
bus_x      = -39;           // board centre across (left of the band)
bus_z      = 128;           // v7.7: high up on the back wall, easy to reach with the panel off
bus_so     = 3.5;           // standoff height (clears the soldered pin ends)
bus_pins   = 8.5;           // header plastic + pin above the board
bus_in_x   = 8;             // input connector reaching past the right-hand short end (right-angle version)

/* [Buzzer + PCF8574] */
buz_d      = 12;
buz_h      = 8.5;
buz_pos    = [-30, -wall - 6.2];  // v7.7: under the roof, left; slid into a channel until it touches the back wall
buz_chan_l = 16;                  // channel length from the back wall
pcf_size   = [52, 15.5, 1.6];   // PCF8574 board, measured: lies flat on the back wall, long side horizontal,
pcf_z      = 90;                // its bottom long edge (v7.5: up 10 mm, the ESP32 sits below it)
pcf_clear  = 25;                // free space kept for plugs: in front of it and beyond both short ends
pcf_tips   = 1.5;               // soldered pin ends under the board
pcf_rim_h  = 3.5;               // low border around it (hot-glue it in)
pcf_end_gap = 13;               // gap in the border at each short end for the sideways pins

// ── derived ──────────────────────────────────────────────────────
dsp_x0  = -(dsp_glass_x0 + dsp_glass[0]/2);       // board left edge: window centred on the panel
dsp_v0  = dsp_v1 - dsp_pcb[1];                     // board bottom edge
dsp_gc  = [0, dsp_v0 + dsp_glass_y0 + dsp_glass[1]/2];   // glass centre
dsp_bh  = dsp_stack + dsp_boss_gap;                // boss height behind the panel
mcu_by  = -band_t - mcu_pad_t;                     // y of the board's back face
mcu_fy  = mcu_by - mcu_pcb_t;                      // y of its front (chip) face
mcu_z1  = mcu_z0 + mcu_l;                          // board top edge
ek_pb   = mcu_z1 + 0.2;                            // keeper posts start 0.2 mm above the top edge: the board can't ride up when the plug goes in
ek_ph   = 8;                                       // post height (along Z)
ek_pz   = ek_pb + ek_ph/2;                         // screw height
ek_w    = 2*ek_post_x + 8;                         // keeper plate width
eh_y0   = mcu_fy;                                  // holder back face = front faces of the keeper posts
eh_yf   = eh_y0 - eh_t;                            // holder front face
dk_can  = eh_yf - eh_pad;                          // top of the module, on the pad (keeps the USB plug's moulding 0.5 mm off the plate)
dk_yfr  = dk_can - dk_stack;                       // pin-side face of the board
dk_ych  = dk_yfr + dk_pcb_t;                       // chip-side face
dk_x1   = dk_x0 + dk_pcb[0];  dk_z1 = dk_z0 + dk_pcb[1];
eh_ypl  = dk_yfr - 2.5 - eh_fit;                   // back face of the clip lips (just in front of the header plastic)
eh_yfl  = eh_ypl - eh_clipt;                       // front face of the clip lips
eh_top  = dk_z1 + 0.25 + eh_hook[1];               // holder top edge
eh_bot  = dk_z0 - eh_ledge;                        // holder bottom edge
eh_xs   = dk_x0 - eh_gap - 2.5;                    // left edge of the end stops
eh_xr   = dk_x1 - 0.5;                             // ledge, clips and pad stop short of the USB end
eh_xp   = mcu_x + ek_post_x + 4.5;                 // plate's right edge, past the right-hand screw
dk_pin  = function(k) dk_x0 + dk_hdr_end + 1.27 + 2.54*(k - 1);   // pin k, counted from the antenna end
bus_x0  = bus_x - bus_size[0]/2;  bus_z0 = bus_z - bus_size[1]/2;
bus_by  = -wall - bus_so;                          // back face of the bus board
pcf_by  = -band_t - pcf_tips;                      // PCF8574 back face (sits on its pin tips on the band)
pcf_fy  = pcf_by - pcf_size[2];
in_x  = W - 2*wall;
pu    = in_x/2 - fit;
ph    = H - wall - ch - 2*fit;
r2    = sqrt(2);
scan_id = scan_d + 2*fit;
e = 0.01;
profile = [[0,0],[0,H],[-Dp,H],[-Dp,ch],[-Dp+ch,0]];   // [y, z]
// keypad frame + labels
key_pitch_v = (kp_keys[1] - kp_key_cap) / 3;
function key_row_v(i) = kp_v + kp_keys_off[1] + (1.5 - i) * key_pitch_v;   // i = 0 top row (1 2 3 A)
bz_x0 = kp_u - kp_size[0]/2 - bz_gap - bz_wall;
bz_x1 = kp_u + kp_size[0]/2 + bz_gap + bz_wall;
bz_y0 = kp_v - kp_size[1]/2 - kp_tab[1] - bz_gap - bz_wall;
bz_y1 = kp_v + kp_size[1]/2 + bz_gap + bz_wall;
bz_h  = kp_t + 0.1 + bz_top;
lab_u = bz_x1 + 2.5;
chan_top = H - top_stop;
rail_len = chan_top - 0.5;

// panel-local (u across, v up, w outward) → world
pz = panel_overlap ? panel_t : 0;          // how far the face plate sits in front of the housing
PM = [[1,0,0,0],[0,0,-1,-Dp - pz],[0,1,0,ch+fit],[0,0,0,1]];
module P() multmatrix(PM) children();

// chamfer-local (s across, t up the chamfer, f into the housing) → world
CMy = -Dp + ch/2;  CMz = ch/2;
CM = [[1,0,0,0],[0,-1/r2,1/r2,CMy],[0,1/r2,1/r2,CMz],[0,0,0,1]];
module Cf() multmatrix(CM) children();


// ── helpers ──────────────────────────────────────────────────────
module prism_x(pts, len) { rotate([90,0,90]) linear_extrude(len, center=true) polygon(pts); }
module dovetail_profile(base_w, top_w, h) {
    polygon([[-base_w/2,0],[base_w/2,0],[top_w/2,h],[-top_w/2,h]]);
}
module rslot_z(w, d, h) {          // rounded slot, w along X, d along Y, extruded up Z
    r = min(w, d)/2;
    hull() for (s=[-1,1]) translate([s*(w/2 - r), 0, 0]) cylinder(r=r, h=h);
}

// ── HOUSING ──────────────────────────────────────────────────────
module housing() {
    difference() {
        union() {
            difference() {
                prism_x(profile, W);
                rotate([90,0,90]) linear_extrude(in_x, center=true) offset(delta=-wall) polygon(profile);
            }
            // thick back band for the channel
            translate([-band_w/2, -band_t, 0]) cube([band_w, band_t, H]);
            // panel stops: 45° rails the ribs land on, so the panel can't fall in before it's screwed
            if (panel_stops) for (s=[-1,1]) {
                yc = -Dp + panel_t + rib_d + stop_gap;      // rib back face
                translate([0, 0, ch + fit + rib_v[0]]) linear_extrude(rib_v[1] - rib_v[0])
                    polygon([[s*(in_x/2 + e), yc], [s*(in_x/2 - stop_w), yc], [s*(in_x/2 + e), yc + stop_w + e]]);
            }
            // lock-screw boss
            translate([0, lock_y, 0]) cylinder(d=9, h=wall + insert_depth + 1);
            // scanner pocket ring + retainer bosses, in the chamfer
            if (!scan_threaded) Cf() translate([scan_s, scan_t, wall - 0.5]) difference() {
                cylinder(d=scan_id + 2*ring_w, h=scan_h + 0.6);
                translate([0,0,-1]) cylinder(d=scan_id, h=scan_h + 3);
            }
            if (!scan_threaded) Cf() for (s=[-1,1]) translate([scan_s + s*retainer_span/2, scan_t, 0])
                cylinder(d=5, h=wall + scan_h + 0.1);
            // ESP32-S3 (v7.5): pad behind the board, two feet under its bottom corners,
            // two screw posts above its top edge for the keeper
            translate([mcu_x - mcu_pad_w/2, mcu_by, mcu_z0]) cube([mcu_pad_w, -band_t + e - mcu_by, mcu_l]);
            for (s=[-1,1]) translate([mcu_x + s*(mcu_w/2 - mcu_foot[0]/2) - mcu_foot[0]/2, mcu_fy, mcu_z0 - mcu_foot[1]])
                cube([mcu_foot[0], -band_t + e - mcu_fy, mcu_foot[1]]);
            for (s=[-1,1]) translate([mcu_x + s*ek_post_x - 3.5, mcu_fy, ek_pb]) cube([7, -wall + e - mcu_fy, ek_ph]);
            // bus board: four standoffs, plus L-shaped guides at its corners that it drops between
            for (sx=[-1,1], sz=[-1,1]) {
                translate([bus_x + sx*(bus_size[0]/2 - bus_hole_in[0]), -wall + e, bus_z + sz*(bus_size[1]/2 - bus_hole_in[1])])
                    rotate([90, 0, 0]) cylinder(d=5.2, h=bus_so + e);
                cx = bus_x + sx*bus_size[0]/2;  cz = bus_z + sz*bus_size[1]/2;
                difference() {
                    translate([min(cx - sx*4, cx + sx*(bus_fit + 1.2)), bus_by - bus_size[2] - 1, min(cz - sz*4, cz + sz*(bus_fit + 1.2))])
                        cube([4 + bus_fit + 1.2, bus_so + bus_size[2] + 1 + e, 4 + bus_fit + 1.2]);
                    translate([bus_x0 - bus_fit, bus_by - 10, bus_z0 - bus_fit]) cube([bus_size[0] + 2*bus_fit, 20, bus_size[1] + 2*bus_fit]);
                }
            }
            // PCF8574: a flat pad (level with the band) and a low border to hot-glue it into,
            // open in the middle of both short ends for the sideways pins
            translate([0, 0, pcf_z + pcf_size[1]/2]) {
                translate([-pcf_size[0]/2 - 0.3, -band_t, -pcf_size[1]/2 - 0.3]) cube([pcf_size[0] + 0.6, band_t - wall + e, pcf_size[1] + 0.6]);
                difference() {
                    translate([-pcf_size[0]/2 - 1.5, -band_t - pcf_rim_h, -pcf_size[1]/2 - 1.5]) cube([pcf_size[0] + 3, pcf_rim_h + band_t - wall + e, pcf_size[1] + 3]);
                    translate([-pcf_size[0]/2 - 0.3, -band_t - pcf_rim_h - 1, -pcf_size[1]/2 - 0.3]) cube([pcf_size[0] + 0.6, pcf_rim_h + 1 + e, pcf_size[1] + 0.6]);
                    translate([-pcf_size[0], -band_t - pcf_rim_h - 1, -pcf_end_gap/2]) cube([2*pcf_size[0], pcf_rim_h + 1 + e, pcf_end_gap]);
                }
            }
            // buzzer (v7.7): a channel under the roof, open towards the front. The buzzer slides in
            // face-up until it touches the back wall; small lips along the bottom hold it up.
            // Its cross-section runs front-to-back, which is straight up when printing.
            for (sx=[-1,1]) translate([buz_pos[0], -wall + e, H - wall + e]) rotate([90, 0, 0])
                linear_extrude(buz_chan_l + e) polygon(sx > 0 ?
                    [[buz_d/2 + 0.25, 0], [buz_d/2 + 1.45, 0], [buz_d/2 + 1.45, -buz_h - 1.5], [buz_d/2 - 0.8, -buz_h - 1.5], [buz_d/2 - 0.8, -buz_h - 0.25], [buz_d/2 + 0.25, -buz_h - 0.25]] :
                    [[-(buz_d/2 + 0.25), 0], [-(buz_d/2 + 1.45), 0], [-(buz_d/2 + 1.45), -buz_h - 1.5], [-(buz_d/2 - 0.8), -buz_h - 1.5], [-(buz_d/2 - 0.8), -buz_h - 0.25], [-(buz_d/2 + 0.25), -buz_h - 0.25]]);
        }

        // open front above the chamfer (the panel goes here)
        translate([-in_x/2, -Dp - 1, ch]) cube([in_x, wall + 1 + e, H - wall - ch]);

        // dovetail channel up the back, open at the bottom, closed at the top
        translate([0, 0, -1]) linear_extrude(chan_top + 1)
            polygon([[-(rail_base_w/2 + dt_fit), e], [rail_base_w/2 + dt_fit, e],
                     [rail_top_w/2 + dt_fit, -rail_h - 0.3], [-(rail_top_w/2 + dt_fit), -rail_h - 0.3]]);

        // lock-screw insert (from below)
        translate([0, lock_y, -e]) cylinder(d=insert_hole_d, h=wall + insert_depth);

        // scanner window + retainer pilots
        // threaded scanner: a plain round hole, flange outside, nut inside
        if (scan_threaded) Cf() translate([scan_s, scan_t, -1]) cylinder(d=scan_hole, h=wall + 2);
        if (!scan_threaded) Cf() translate([scan_s, scan_t, -e]) {
            cylinder(h=wall + 2*e, d1=scan_id + 0.05 + 2*wall*tan(window_flare), d2=scan_id + 0.05);
            cylinder(h=wall + 1, d=scan_id + 0.05);
        }
        if (!scan_threaded) Cf() for (s=[-1,1]) translate([scan_s + s*retainer_span/2, scan_t, wall])
            cylinder(d=m2_pilot, h=scan_h + 1);

        // panel side screws (countersunk from outside)
        for (s=[-1,1], v=rib_screw_v)
            translate([s*W/2, -Dp + panel_t + rib_d/2, ch + fit + v]) rotate([0, s*-90, 0]) {
                translate([0,0,-1]) cylinder(d=m3_clear, h=wall + 2);
                translate([0,0,-e]) cylinder(d1=m3_csk_d, d2=m3_clear, h=(m3_csk_d - m3_clear)/2);
            }

        // rocker in the top wall, thinned from inside so its clips catch
        translate([rk_x, rk_y, H]) cube([rk_cut[1], rk_cut[0], 2*wall + 2], center=true);
        translate([rk_x - rk_cut[1]/2 - 4, rk_y - rk_cut[0]/2 - 4, H - wall - e])
            cube([rk_cut[1] + 8, rk_cut[0] + 8, wall - rk_panel_t + e]);

        // ESP keeper screw pilots (M2.5 self-tapping), into the posts and the band behind them
        for (s=[-1,1]) translate([mcu_x + s*ek_post_x, mcu_fy - e, ek_pz]) rotate([-90, 0, 0]) cylinder(d=2.0, h=-mcu_fy - wall - 0.8);
        // bus board screw pilots (M2.5 self-tapping)
        for (sx=[-1,1], sz=[-1,1])
            translate([bus_x + sx*(bus_size[0]/2 - bus_hole_in[0]), -wall - bus_so - e, bus_z + sz*(bus_size[1]/2 - bus_hole_in[1])])
                rotate([-90, 0, 0]) cylinder(d=2.0, h=bus_so + wall - 0.8);     // M2.5 self-tapping
        // USB-C panel-mount socket, left wall: an opening the plug's moulding fits into, and two
        // screw slots that take any ear spacing from 17 to 28 mm
        translate([-W/2 - 1, usbp_y - usbp_open[0]/2, usbp_z - usbp_open[1]/2]) cube([wall + 2, usbp_open[0], usbp_open[1]]);
        for (s=[-1,1]) hull() for (d=usbp_slot) translate([-W/2 - 1, usbp_y + s*d/2, usbp_z]) rotate([0, 90, 0]) cylinder(d=usbp_screw, h=wall + 2);

        // buzzer sound slots in the roof (running front-to-back: they print as upright slots)
        for (dx=[-3, 0, 3]) translate([buz_pos[0] + dx - 0.75, buz_pos[1] - 3.5, H - wall - 1]) cube([1.5, 7, wall + 2]);
    }
    // scanner seat tabs
    if (!scan_threaded) Cf() translate([scan_s, scan_t, 0]) intersection() {
        for (a=[90, 210, 330]) rotate(a)
            translate([scan_id/2 - tab_in, -0.8, wall - 0.8]) cube([tab_in + 1.5, 1.6, 1.1]);
        cylinder(d=scan_id + 2*wall*tan(window_flare) + 1, h=wall + 0.3);
    }
}

// ── PANEL (local: outer face on w = 0, inside towards -w) ────────
module panel_local() {
    difference() {
        union() {
            if (panel_overlap) translate([-W/2, -fit, -panel_t]) cube([W, H - ch, panel_t]);  // full front
            else               translate([-pu, 0, -panel_t]) cube([2*pu, ph, panel_t]);
            // side ribs: go inside the housing; same back face and screw line as before
            for (s=[-1,1])
                translate([s > 0 ? pu - rib_t : -pu, rib_v[0], -panel_t - pz - rib_d])
                    cube([rib_t, rib_v[1] - rib_v[0], rib_d + pz + e]);
            // OLED holder (v6)
            if (use_oled) for (s=[-1,1]) translate([oled_u + s*(oled_pcb_w/2 + fit), 0, 0]) {
                translate([s > 0 ? 0 : -2.4, oled_v0 - 2, -(oled_glass_t + oled_pcb_t + fit + 1.6) - panel_t])
                    cube([2.4, oled_pcb_h + 2, oled_glass_t + oled_pcb_t + fit + 1.6 + e]);
                translate([s > 0 ? -1.4 : -e, oled_v0 - 2, -(oled_glass_t + oled_pcb_t + fit + 1.6) - panel_t])
                    cube([1.4 + e, oled_pcb_h + 2, 1.6]);
            }
            if (use_oled) translate([oled_u - oled_pcb_w/2, oled_v0 - 2, -panel_t - oled_glass_t - oled_pcb_t - fit])
                cube([oled_pcb_w, 2 - fit, oled_glass_t + oled_pcb_t + fit + e]);
            // screen: 4 screw bosses on the board's corner holes, beside the glass
            if (use_display) for (x=[dsp_hole_in, dsp_pcb[0] - dsp_hole_in], y=[dsp_hole_in, dsp_pcb[1] - dsp_hole_in])
                translate([dsp_x0 + x, dsp_v0 + y, -panel_t - dsp_bh]) cylinder(d=dsp_boss_d, h=dsp_bh + e);
            // backing frame behind the keypad, so its corner screws have something to bite
            // (right side trimmed to make room for the LED tubes)
            intersection() {
                translate([kp_u, kp_v, -panel_t - kp_back + e]) linear_extrude(kp_back)
                    difference() {
                        square([kp_size[0] + 2*fit + 6, kp_size[1] + 2*fit + 6], center=true);
                        square([kp_size[0] - 12, kp_size[1] - 12], center=true);
                    }
                translate([-W, -50, -50]) cube([W + kp_u + 33.9, 300, 100]);
            }
            // tubes behind the three marks: each holds a lens and a bare LED board
            if (mode_lights) for (i=[0:2]) {
                a = (i - 1) * rot_step;
                translate([rot_u + rot_mark_r*sin(a), rot_v + rot_mark_r*cos(a), -panel_t - led_collar])
                    cylinder(d=led_pcb_d + 2*led_wall, h=led_collar + e);
            }
        }
        // rib inserts
        for (s=[-1,1], v=rib_screw_v)
            translate([s*pu, v, -panel_t - pz - rib_d/2]) rotate([0, s*-90, 0])
                translate([0,0,-e]) cylinder(d=insert_hole_d, h=insert_depth);
        // screen window, bevelled outwards so fingers reach the edges of the touch area
        if (use_display) translate([dsp_gc[0], dsp_gc[1], 0]) hull() {
            translate([0,0,-panel_t - 0.5]) cube([dsp_win[0], dsp_win[1], 1], center=true);
            translate([0,0, 0.5]) cube([dsp_win[0] + 2*panel_t, dsp_win[1] + 2*panel_t, 1], center=true);
        }
        // screen screw pilots (M2.5 self-tapping, from behind through the board)
        if (use_display) for (x=[dsp_hole_in, dsp_pcb[0] - dsp_hole_in], y=[dsp_hole_in, dsp_pcb[1] - dsp_hole_in])
            translate([dsp_x0 + x, dsp_v0 + y, -panel_t - dsp_bh - 1]) cylinder(d=dsp_pilot, h=dsp_bh + 1 + panel_t - 0.8);
        // OLED window (v6)
        if (use_oled) translate([oled_u + oled_win_du, oled_v0 + oled_win_v, 0]) hull() {
            translate([0,0,-panel_t - 0.5]) cube([oled_win[0], oled_win[1], 1], center=true);
            translate([0,0, 0.5]) cube([oled_win[0] + 2*panel_t, oled_win[1] + 2*panel_t, 1], center=true);
        }
        // rotary
        translate([rot_u, rot_v, -panel_t - 1]) cylinder(d=rot_hole_d, h=panel_t + 2);
        if (rot_tab) translate([rot_u, rot_v + rot_tab_r, -panel_t - 1]) cylinder(d=rot_tab_d, h=panel_t + 2);
        for (i=[0:2]) {
            a = (i - 1) * rot_step;
            translate([rot_u + rot_mark_r*sin(a), rot_v + rot_mark_r*cos(a), 0]) {
                // the symbol: through the panel when lit, otherwise engraved
                translate([0, 0, mode_lights ? -panel_t - 1 : -engrave])
                    linear_extrude(mode_lights ? panel_t + 2 : engrave + 1)
                        text(rot_marks[i], size=mark_size, font=font, halign="center", valign="center");
                // LED module pocket behind it
                if (mode_lights) translate([0, 0, -panel_t - led_collar - 1]) cylinder(d=led_pcb_d, h=led_collar + 1 + led_pocket);
            }
        }
        // keypad sits on the flat face (no recess, so the face-down print needs no supports):
        // wire slot, corner pilots, labels
        // opening under the solder tab: the tab rests over it, wires go straight back into the case
        translate([kp_u + kp_tab_at - kp_pads_w/2 - 1.5, kp_v - kp_size[1]/2 - kp_tab[1] - 1, -panel_t - kp_back - 1])
            cube([kp_pads_w + 3, kp_tab[1] + 1 + 1.5, panel_t + kp_back + 2]);
        if (kp_holes) for (sx=[-1,1], sy=[-1,1])
            translate([kp_u + sx*(kp_size[0]/2 - kp_hole_in[0]), kp_v + sy*(kp_size[1]/2 - kp_hole_in[1]),
                       -panel_t - kp_back - 1])
                cylinder(d=2.2, h=panel_t + kp_back + 2);
        if (kp_label_on) for (i=[0:3])
            translate([lab_u, key_row_v(i), -engrave])
                linear_extrude(engrave + 1)
                    text(kp_labels[i], size=4.2, font=font, halign="left", valign="center");
        if (kp_label_on) for (i=[0:1])
            translate([lab_u, key_row_v(3) - 7 - i*5.5, -engrave]) linear_extrude(engrave + 1)
                text(kp_note[i], size=3.4, font=font, halign="left", valign="center");
    }
}
module panel() P() panel_local();

// ── WALL PLATE (in housing coords; wall is at y = plate_t) ───────
module wallplate() {
    difference() {
        union() {
            translate([-band_w/2, 0, -ledge_h]) cube([band_w, plate_t + mag_back, rail_len + ledge_h]);
            // v7.9b: wider part, only behind the housing (the strip below it stays 37 mm as before)
            translate([-plate_w/2, 0, 0]) cube([plate_w, plate_t + mag_back, rail_len]);
            // rail
            translate([0, e, 0]) linear_extrude(rail_len)
                polygon([[-rail_base_w/2, 0], [rail_base_w/2, 0], [rail_top_w/2, -rail_h], [-rail_top_w/2, -rail_h]]);
            // support ledge under the housing
            translate([-band_w/2, -ledge_d, -ledge_h]) cube([band_w, ledge_d + e, ledge_h]);
        }
        // wall screws through the rail, countersunk into its face
        for (z = [20, rail_len/2, rail_len - 20])
            translate([0, -rail_h - 1, z]) rotate([-90,0,0]) {
                cylinder(d=wood_d, h=rail_h + plate_t + mag_back + 2);
                translate([0,0,1 - e]) cylinder(d1=wood_head_d, d2=wood_d, h=(wood_head_d - wood_d)/2);
            }
        // magnet pockets, open to the wall
        for (sx = [-1, 1], z = mag_z)
            translate([sx*mag_x, plate_t + mag_back + e, z]) rotate([90, 0, 0])
                cylinder(d=mag_d + mag_fit_d, h=mag_h + mag_sink + e);
        // lock screw (M3 × 12 countersunk, up into the housing insert)
        translate([0, lock_y, -ledge_h - e]) {
            cylinder(d=m3_clear, h=ledge_h + 1);
            cylinder(d1=m3_csk_d, d2=m3_clear, h=(m3_csk_d - m3_clear)/2);
        }
    }
}

// ── KEYPAD FRAME (panel-local: sits on the face, w = 0 up to bz_h) ─
module rrect(x0, y0, x1, y1, r) translate([x0, y0]) offset(r=r) offset(delta=-r) square([x1 - x0, y1 - y0]);
module bezel_local() {
    win = [kp_keys[0] + 2*bz_win, kp_keys[1] + 2*bz_win];
    wc  = [kp_u + kp_keys_off[0], kp_v + kp_keys_off[1]];
    difference() {
        linear_extrude(bz_h) rrect(bz_x0, bz_y0, bz_x1, bz_y1, bz_r);
        // cavity: keypad body + solder tab
        translate([0, 0, -e]) linear_extrude(kp_t + 0.1 + e) {
            translate([kp_u - kp_size[0]/2 - bz_gap, kp_v - kp_size[1]/2 - bz_gap])
                square([kp_size[0] + 2*bz_gap, kp_size[1] + 2*bz_gap]);
            translate([kp_u + kp_tab_at - kp_tab[0]/2 - bz_gap, kp_v - kp_size[1]/2 - kp_tab[1] - bz_gap])
                square([kp_tab[0] + 2*bz_gap, kp_tab[1] + bz_gap + 1]);
        }
        // key window with a bevel on the outer edge
        translate([wc[0], wc[1], 0]) hull() {
            translate([0, 0, kp_t]) linear_extrude(e) square(win, center=true);
            translate([0, 0, bz_h - bz_bevel]) linear_extrude(e) square(win, center=true);
            translate([0, 0, bz_h]) linear_extrude(e) square([win[0] + 2*bz_bevel, win[1] + 2*bz_bevel], center=true);
        }
        // countersunk M2.5 through the keypad's corner holes
        for (sx=[-1,1], sy=[-1,1])
            translate([kp_u + sx*(kp_size[0]/2 - kp_hole_in[0]), kp_v + sy*(kp_size[1]/2 - kp_hole_in[1]), 0]) {
                translate([0, 0, -1]) cylinder(d=m25_clear, h=bz_h + 2);
                translate([0, 0, bz_h - (m25_csk_d - m25_clear)/2 + e]) cylinder(d1=m25_clear, d2=m25_csk_d, h=(m25_csk_d - m25_clear)/2);
            }
    }
}
module bezel() P() bezel_local();

// ── RETAINER ─────────────────────────────────────────────────────
module retainer() {
    od = scan_id + 2*ring_w;
    difference() {
        union() {
            cylinder(d=od, h=2);
            hull() for (s=[-1,1]) translate([s*retainer_span/2, 0, 0]) cylinder(d=6, h=2);
        }
        translate([0,0,-1]) cylinder(d=scan_d - 4, h=4);
        for (s=[-1,1]) translate([s*retainer_span/2, 0, -1]) cylinder(d=m2_clear, h=4);
        translate([-3, 0, -1]) cube([6, od, 4]);
    }
}

// ── component stand-ins (fit checks / preview) ───────────────────
module c_scanner() Cf() translate([scan_s, scan_t, 0]) {
    if (scan_threaded) {
        translate([0, 0, -scan_flange_t]) cylinder(d=scan_flange_d, h=scan_flange_t - 0.01);       // flange, outside
        cylinder(d=scan_thread_d, h=scan_len - scan_flange_t);                                   // threaded body
        translate([0, 0, wall + 0.01]) cylinder(d=scan_nut_af/cos(30), h=scan_nut_t, $fn=6);      // nut
        translate([0, 0, scan_len - scan_flange_t]) cylinder(d=8, h=15);                         // wires out of the back
    } else translate([0, 0, wall + 0.3]) cylinder(d=scan_d, h=scan_h);
}
module c_oled() P() {
    translate([oled_u - oled_pcb_w/2 + 0.45, oled_v0 + 2.5, -panel_t - oled_glass_t]) cube([oled_pcb_w - 0.9, 23, oled_glass_t]);
    translate([oled_u - oled_pcb_w/2, oled_v0, -panel_t - oled_glass_t - oled_pcb_t]) cube([oled_pcb_w, oled_pcb_h, oled_pcb_t]);
    translate([oled_u - 5.2, oled_v0 + 30, -panel_t - oled_glass_t - oled_pcb_t - 8.5]) cube([10.4, 3, 8.5]);
}
module c_display() P() {
    translate([dsp_x0 + dsp_glass_x0, dsp_v0 + dsp_glass_y0, -panel_t - dsp_stack]) cube([dsp_glass[0], dsp_glass[1], dsp_stack]);
    translate([dsp_x0, dsp_v0, -panel_t - dsp_bh - dsp_pcb_t]) cube([dsp_pcb[0], dsp_pcb[1], dsp_pcb_t]);
}
// 14-pin header on the right edge, pins straight back, Dupont plugs on them
module c_display_wires() P() translate([dsp_x0 + dsp_pcb[0] - 2.6, dsp_v0 + (dsp_pcb[1] - 14*2.54)/2, -panel_t - dsp_bh - dsp_pcb_t - dsp_header - dupont_l])
    cube([2.6, 14*2.54, dsp_header + dupont_l]);
module c_rotary() P() translate([rot_u - enc_board[0]/2, rot_v - enc_board[1]/2, -panel_t - enc_depth]) cube([enc_board[0], enc_board[1], enc_depth]);
module c_keypad() P() {
    translate([kp_u - kp_size[0]/2, kp_v - kp_size[1]/2, 0]) cube([kp_size[0], kp_size[1], kp_t]);
    translate([kp_u + kp_keys_off[0] - kp_keys[0]/2, kp_v + kp_keys_off[1] - kp_keys[1]/2, kp_t - e]) cube([kp_keys[0], kp_keys[1], 3]);
    translate([kp_u + kp_tab_at - kp_tab[0]/2, kp_v - kp_size[1]/2 - kp_tab[1], 0]) cube([kp_tab[0], kp_tab[1] + 0.01, 1.6]);
}
module c_keypad_wires() P() translate([kp_u + kp_tab_at - kp_pads_w/2, kp_v - kp_size[1]/2 - kp_tab[1], -panel_t - 14]) cube([kp_pads_w, kp_tab[1], 14]);
module c_leds() if (mode_lights) P() for (i=[0:2]) {
    a = (i - 1) * rot_step;
    translate([rot_u + rot_mark_r*sin(a), rot_v + rot_mark_r*cos(a), -panel_t + led_pocket - led_lens_t - led_stack]) {
        cylinder(d=10.2, h=led_stack);                                    // LED + board
        translate([0, 0, -12]) cylinder(d=6, h=12 + e);                   // wires straight back
        translate([0, 0, led_stack]) cylinder(d=led_lens_d, h=led_lens_t - 0.01);   // lens
    }
}
// three lenses, flat on the bed
module lenses() for (i=[0:2]) translate([i*(led_lens_d + 3), 0, 0]) hull() {
    cylinder(d=led_lens_d - 0.6, h=0.01);
    translate([0, 0, 0.3]) cylinder(d=led_lens_d, h=led_lens_t - 0.3);
}
module c_rocker() translate([rk_x - rk_cut[1]/2, rk_y - rk_cut[0]/2, H - rk_panel_t - rk_depth])
    cube([rk_cut[1], rk_cut[0], rk_depth]);
module c_mcu() {
    translate([mcu_x - mcu_w/2, mcu_fy, mcu_z0]) cube([mcu_w, mcu_pcb_t, mcu_l]);                         // board
    for (s=[-1,1]) translate([mcu_x + s*(mcu_w/2 - 1.27) - 0.8, mcu_by, mcu_z0 + 0.1]) cube([1.6, 1.5, mcu_l - 0.2]); // soldered pin ends behind
    translate([mcu_x - usbr[0]/2, mcu_fy - usbr[1], mcu_z0 - usb_over]) cube([usbr[0], usbr[1], usbr[2]]);// USB-C, chip side
}
// header pins with Dupont plugs: out of the chip side, leaning outwards
module mcu_column(s, len) hull() {
    xc = mcu_x + s*(mcu_w/2 - 1.27);
    translate([xc - 1.27, mcu_fy - 0.5, mcu_z0 + 0.1]) cube([2.54, 0.5, mcu_l - 0.2]);
    translate([xc + s*len*sin(pin_lean) - 1.27, mcu_fy - len*cos(pin_lean) - 0.5, mcu_z0 + 0.1]) cube([2.54, 0.5, mcu_l - 0.2]);
}
module c_mcu_wires() for (s=[-1,1]) mcu_column(s, pin_len + dupont_l);
// straight USB-C plug of the extension, pushed up into the board from below, and its cable bending away
module c_usb_plug() {
    yc = mcu_fy - usbr[1]/2;
    translate([mcu_x - 6.25, yc - 3.5, mcu_z0 - usb_over - 0.3 - 25]) cube([12.5, 7, 25]);
    translate([mcu_x - 22, yc - 3, 11]) cube([25, 6, mcu_z0 - usb_over - 0.3 - 25 - 11 + e]);
}
// panel-mount socket on the left wall: its head inside, and a plug in it from outside
module c_socket() {
    translate([-in_x/2 + e, usbp_y - usbp_head[0]/2, usbp_z - usbp_head[1]/2]) cube([usbp_head[2], usbp_head[0], usbp_head[1]]);
    translate([-W/2 - 30, usbp_y - 12.5/2, usbp_z - 6.5/2]) cube([30 + wall - 0.3, 12.5, 6.5]);
}
// bus board: board, the 8 × 4 pin block with Dupont plugs on it, the input connector at the right-hand end
module c_bus() {
    translate([bus_x0, bus_by - bus_size[2], bus_z0]) cube([bus_size[0], bus_size[2], bus_size[1]]);
    translate([bus_x - 11.3, bus_by - bus_size[2] - bus_pins - dupont_l - 6, bus_z - 6]) cube([22.6, bus_pins + dupont_l + 6, 12]);
    translate([bus_x0 + bus_size[0] - 3, bus_by - bus_size[2] - 3, bus_z - 6]) cube([3 + bus_in_x, 3, 12]);
    for (sx=[-1,1], sz=[-1,1]) translate([bus_x + sx*(bus_size[0]/2 - bus_hole_in[0]), -wall - bus_so + e, bus_z + sz*(bus_size[1]/2 - bus_hole_in[1])])
        rotate([90, 0, 0]) cylinder(d=4.6, h=bus_size[2] + 1.8);     // M2.5 screw heads
}
module c_pcf() translate([-pcf_size[0]/2, pcf_fy, pcf_z]) cube([pcf_size[0], pcf_size[2], pcf_size[1]]);
// the space its plugs and wires need: in front, and beyond both short ends
module c_pcf_zone() {
    translate([-pcf_size[0]/2, pcf_fy - pcf_clear, pcf_z + 3]) cube([pcf_size[0], pcf_clear - 0.01, pcf_size[1] - 3]);
    for (s=[-1,1]) translate([s > 0 ? pcf_size[0]/2 + 0.01 : -pcf_size[0]/2 - pcf_clear, pcf_fy - pcf_clear, pcf_z + pcf_size[1]/2 - pcf_end_gap/2 + 0.5])
        cube([pcf_clear - 0.01, pcf_clear + pcf_size[2], pcf_end_gap - 1]);
}
// keeper across the ESP32-S3's top edge (v7.5): sits on the two posts, a tab reaches down onto the free
// strip of the board front between pin 8's header and the antenna. Two M2.5 × 8 screws. Prints flat.
module esp_keeper() difference() {
    union() {
        translate([-ek_w/2, 0, 0]) cube([ek_w, ek_ph, 2]);
        translate([ek_side > 0 ? ek_strip[0] : -ek_strip[1], -0.2 - ek_lip, 0]) cube([ek_strip[1] - ek_strip[0], 0.2 + ek_lip + e, 2]);
    }
    for (s=[-1,1]) translate([s*ek_post_x, ek_ph/2, -1]) cylinder(d=2.9, h=4);
}
module c_keeper() translate([mcu_x, mcu_fy, ek_pb]) rotate([90, 0, 0]) esp_keeper();

// ── ESP32-S3-DevKitC-1 holder (v7.8), world coordinates ──────────
// A plate on the two keeper posts (the same two M2.5 × 8 screws, heads sunk into the plate).
// The board clips in: its bottom edge drops into a channel whose front lip hooks over the
// unused bottom row's header plastic (with one tooth between two of its pins, so it can't
// slide sideways), then the top edge is pressed back until the snap hook clicks over the top
// row's header plastic, in the gap left by the two free pins 3 and 46. On the chip side the
// board rests on its module (flat metal, measured height) at the antenna end, and a springy
// tongue cut into the plate presses lightly on the two USB socket shells at the other end.
// Nothing touches the solder joints along the edges. Two tabs sit over the top edge, and two
// corner stops catch the antenna end. Nothing
// sits behind or round the antenna, and nothing at the USB end, where the plug goes.
tg_x1 = dk_x1 - 0.5;  tg_x0 = tg_x1 - 17.5;                       // spring tongue, root at the left
tg_z0 = dk_z1 - dk_usb_z[1];  tg_z1 = dk_z1 - dk_usb_z[0];
module esp_holder_w() { esp_holder_body();
    // bump on the tongue's free end, pressing on both USB socket shells
    translate([dk_x1 - dk_usb_in + 0.5, dk_ych + dk_usb_h - eh_spring[1], tg_z0])
        cube([dk_usb_in - 1.3, eh_yf + eh_t - eh_spring[0] - (dk_ych + dk_usb_h - eh_spring[1]) + e, tg_z1 - tg_z0]);
}
module esp_holder_body() {
    zc = (dk_z0 + dk_z1)/2;
    hx = (dk_pin(13) + dk_pin(14))/2;           // snap hook: between the free pins 3 and 46 (pins 13, 14 from the antenna end)
    tx = (dk_pin(11) + dk_pin(12))/2;           // tooth: between two pins of the unused bottom row
    difference() {
        union() {
            // pad the module rests on (the module is flat metal and its height is measured)
            translate([dk_x0 + 2, dk_can, zc - 7]) cube([15, eh_yf - dk_can + e, 14]);
            // plate; only its corners reach past the antenna end
            translate([dk_x0 + 2, eh_yf, eh_bot]) cube([eh_xp - dk_x0 - 2, eh_t, eh_top - eh_bot]);
            for (zz=[[eh_bot, dk_z0 + eh_corner], [dk_z1 - eh_corner, eh_top]])
                translate([eh_xs, eh_yf, zz[0]]) cube([dk_x0 + 2 - eh_xs + e, eh_t, zz[1] - zz[0]]);
            // bottom channel: ledge, rib behind the board's edge, lip over the header plastic, tooth
            translate([eh_xs, eh_yfl, eh_bot]) cube([eh_xr - eh_xs, eh_yf - eh_yfl + e, eh_ledge]);
            translate([eh_xs, eh_yfl, dk_z0 - e]) cube([eh_xr - eh_xs, eh_clipt, eh_catch + e]);
            translate([tx - eh_tooth/2, eh_yfl, dk_z0 - e]) cube([eh_tooth, eh_clipt, 2.4]);
            // end stops at the antenna end, in the corners clear of the antenna
            for (zz=[[eh_bot, dk_z0 + eh_corner], [dk_z1 - eh_corner, eh_top]])
                translate([eh_xs, eh_ypl, zz[0]]) cube([2.5, eh_yf - eh_ypl + e, zz[1] - zz[0]]);
            // top: two guide tabs
            for (xc=[dk_x0 + 6, dk_x1 - 6])
                translate([xc - 4, dk_yfr - 2.0, dk_z1 + 0.25]) cube([8, eh_yf - dk_yfr + 2 + e, eh_hook[1]]);
            // snap hook: a springy arm with a lip; the sloped front lifts it as the board goes in
            translate([hx - eh_hook[0]/2, eh_yfl, dk_z1 + 0.25]) cube([eh_hook[0], eh_yf - eh_yfl + e, eh_hook[1]]);
            translate([hx - eh_hook[0]/2, 0, 0]) rotate([90, 0, 90]) linear_extrude(eh_hook[0])
                polygon([[eh_ypl, dk_z1 - eh_catch], [eh_ypl, dk_z1 + 0.25 + e], [eh_yfl, dk_z1 + 0.25 + e], [eh_yfl, dk_z1 + 0.25 - 0.1]]);
        }
        // spring tongue behind the USB sockets: slot round it, thinned from the front
        translate([tg_x0, eh_yf - e, tg_z0 - 1]) cube([tg_x1 - tg_x0 + 1, eh_t + 2*e, 1]);
        translate([tg_x0, eh_yf - e, tg_z1]) cube([tg_x1 - tg_x0 + 1, eh_t + 2*e, 1]);
        translate([tg_x1, eh_yf - e, tg_z0 - 1]) cube([1, eh_t + 2*e, tg_z1 - tg_z0 + 2]);
        translate([tg_x0 - e, eh_yf - e, tg_z0]) cube([tg_x1 - tg_x0 + 2*e, eh_t - eh_spring[0] + e, tg_z1 - tg_z0]);
        // free the hook arm from the plate's top edge either side, so it can spring
        for (s=[-1,1]) translate([hx + s*(eh_hook[0]/2 + 0.5) - 0.5, eh_yf - 1, dk_z1 + 0.25 - 0.6]) cube([1, eh_t + 2, eh_hook[1] + 1]);
        // screw holes into the keeper posts, heads sunk in
        for (s=[-1,1]) translate([mcu_x + s*ek_post_x, 0, ek_pz]) rotate([90, 0, 0]) {
            translate([0, 0, -eh_y0 - e]) cylinder(d=2.9, h=eh_t + 1);
            translate([0, 0, -eh_yf - eh_cb[1]]) cylinder(d=eh_cb[0], h=eh_cb[1] + 1);
        }
    }
}
module esp_holder() translate([0, 0, eh_y0]) rotate([-90, 0, 0]) esp_holder_w();   // back face on the bed
module c_holder() esp_holder_w();

// DevKitC-1 stand-ins: board, module, antenna, parts on the chip side, solder tips, headers,
// the J1 row (top, all the wires) with Dupont plugs, the J3 row (bottom, unused) bare pins.
module c_devkit() {
    zc = (dk_z0 + dk_z1)/2;
    translate([dk_x0, dk_yfr, dk_z0]) cube([dk_pcb[0], dk_pcb_t, dk_pcb[1]]);                                  // board
    translate([dk_x0, dk_ych - e, zc - dk_ant[1]/2]) cube([18.7, dk_can - dk_ych + e, dk_ant[1]]);             // module (25.5 − 6.8 on the board)
    translate([dk_x0 - dk_ant[0], dk_ych, zc - dk_ant[1]/2]) cube([dk_ant[0] + e, 0.9, dk_ant[1]]);            // antenna overhang
    translate([dk_x0 + 19, dk_ych - e, dk_z0 + 3]) cube([dk_pcb[0] - 19 - 0.1, 3.2, dk_pcb[1] - 6]);           // USB sockets, buttons, chips (≤ module height)
    for (zr=[dk_z0 + dk_row_in, dk_z1 - dk_row_in]) {
        translate([dk_x0 + dk_hdr_end, dk_ych - e, zr - 0.8]) cube([dk_pcb[0] - 2*dk_hdr_end, 2.0, 1.6]);      // solder joints
        translate([dk_x0 + dk_hdr_end, dk_yfr - 2.5, zr - 1.27]) cube([dk_pcb[0] - 2*dk_hdr_end, 2.5 + e, 2.54]); // header plastic
    }
}
module c_dk_wires() {   // J1, top row: a Dupont plug on every pin except the free ones (1, 3, 13, 14 from the antenna end), wires bending up
    zr = dk_z1 - dk_row_in;
    for (k=[1:22]) if (len(search(k, [1, 3, 13, 14])) == 0) translate([dk_pin(k) - 1.25, dk_yfr - 2.5 - 14, zr - 1.25]) {
        cube([2.5, 14, 2.5]);
        translate([0, -5, 0]) cube([2.5, 5 + e, 7]);
    }
}
module c_dk_pins() {    // pins sticking forward: J3 (bottom, unused) all 22, J1 the free ones
    for (k=[1:22]) translate([dk_pin(k) - 0.32, dk_yfr - 8.5, dk_z0 + dk_row_in - 0.32]) cube([0.64, 6, 0.64]);
    for (k=[1, 3, 13, 14]) translate([dk_pin(k) - 0.32, dk_yfr - 8.5, dk_z1 - dk_row_in - 0.32]) cube([0.64, 6, 0.64]);
}
module c_dk_plug() {    // straight plug in either USB-C socket at the right-hand end, cable bending down
    yc = dk_ych + 1.6;
    translate([dk_x1 + 0.1, yc - 3.25, dk_z0 + 0.5]) cube([36, 6.5, dk_pcb[1] - 1]);
    translate([dk_x1 + 36, yc - 2.5, dk_z0 - 25]) cube([6, 5, 25 + 20]);
}
module c_buzzer() translate([buz_pos[0], buz_pos[1], H - wall - buz_h]) { cylinder(d=buz_d, h=buz_h); translate([-3, -1, -12]) cube([6, 2, 12]); }  // + legs and wires
module knob() P() translate([rot_u, rot_v, 2]) { cylinder(d=25, h=14); translate([-1, 6, 14 - e]) cube([2, 6, 0.6]); }
module components() { c_scanner(); if (use_oled) c_oled(); if (use_display) { c_display(); c_display_wires(); } c_rotary(); c_leds(); c_keypad_wires(); c_rocker(); c_socket(); c_bus(); c_pcf(); c_buzzer();
    if (esp_board == "devkitc") { c_devkit(); c_dk_wires(); c_dk_pins(); c_dk_plug(); }
    else { c_mcu(); c_mcu_wires(); c_usb_plug(); c_keeper(); } }

module assembly(gap=0) {
    color("WhiteSmoke") housing();
    color("Gainsboro") translate([0, -gap, 0]) panel();
    color("DimGray") translate([0, -gap, 0]) knob();
    color("DarkSlateGray") translate([0, -gap*1.4, 0]) c_keypad();
    color("DimGray") translate([0, -gap*1.8, 0]) bezel();
    if (!scan_threaded) color("SteelBlue") Cf() translate([scan_s, scan_t, wall + scan_h + 0.1 + gap*0.3]) retainer();
    color("Tan") translate([0, gap, -gap]) wallplate();
    if (esp_board == "devkitc") color("Orange") translate([0, -gap*0.5, 0]) esp_holder_w();
    %components();
}

// ── output ───────────────────────────────────────────────────────
if      (part == "assembly")  assembly(0);
else if (part == "exploded")  assembly(40);
else if (part == "housing")   rotate([-90,0,0]) housing();            // back on the bed
else if (part == "panel")     rotate([180,0,0]) panel_local();        // face on the bed
else if (part == "wallplate") rotate([-90,0,0]) translate([0,-plate_t - mag_back,0]) wallplate();   // wall face on the bed
else if (part == "magnet_test") difference() {   // 1-minute print: check the magnet's fit before the plate
    translate([-10, -10, 0]) cube([20, 20, mag_back + plate_t]);
    translate([0, 0, -e]) cylinder(d=mag_d + mag_fit_d, h=mag_h + mag_sink + e);
}
else if (part == "retainer")  retainer();
else if (part == "lenses")    lenses();
else if (part == "keypad_frame") translate([0, 0, bz_h]) rotate([180, 0, 0]) bezel_local();   // top face on the bed
else if (part == "w_bezel")   bezel();
// world-placed parts for checks
else if (part == "w_housing")   housing();
else if (part == "w_panel")     panel();
else if (part == "w_wallplate") wallplate();
else if (part == "c_keypad")    c_keypad();
else if (part == "c_keypad_wires") c_keypad_wires();
else if (part == "c_scanner")   c_scanner();
else if (part == "c_oled")      c_oled();
else if (part == "c_display")   c_display();
else if (part == "c_display_wires") c_display_wires();
else if (part == "c_mcu_wires") c_mcu_wires();
else if (part == "c_rotary")    c_rotary();
else if (part == "c_rocker")    c_rocker();
else if (part == "c_leds")      c_leds();
else if (part == "c_mcu")       c_mcu();
else if (part == "c_pcf")       c_pcf();
else if (part == "c_pcf_zone")  c_pcf_zone();
else if (part == "c_keeper")    c_keeper();
else if (part == "c_usb_plug")  c_usb_plug();
else if (part == "c_socket")    c_socket();
else if (part == "c_bus")       c_bus();
else if (part == "esp_keeper")  esp_keeper();
else if (part == "esp_holder")  esp_holder();
else if (part == "c_holder")    c_holder();
else if (part == "c_devkit")    c_devkit();
else if (part == "c_dk_wires")  c_dk_wires();
else if (part == "c_dk_pins")   c_dk_pins();
else if (part == "c_dk_plug")   c_dk_plug();
else if (part == "c_buzzer")    c_buzzer();
