// Example: 2U shelf for an HP t630 thin-client motherboard (bare board)
// Dimensions verified with a test print. Front elements sit on a single
// center line above the deck (measured from the board's left edge,
// looking from BEHIND):
//   Power Ø12 (center at 31 mm) ... LED Ø2 ... USB 14×6.5 (left edge at
//   54 mm = Power center + 23) [11] USB [11] USB [11] USB [11] audio Ø7
// LED (Ø2): bottom edge flush with the USB ports' bottom edge, 7 mm
// from the 1st USB port's edge to the LED hole center. The power LED
// has no hole — it backlights the button through a transparent insert
// in the Power cutout (see button.scad).
//
// NOTE: the shelf is wider than the post clearance of the original
// Lab Rax rack (222 mm) — make sure your rack can accommodate it.
// The panel is shortened from the top by one hole row (top_trim), so
// the raster has 5 rows of slots. Walls cover the middle rows; the
// remaining rows stay usable.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>
include <../shelf.scad>

$fn = $preview ? 32 : 96;

// --- configuration ---
u        = 2;
z_off    = 15;     // deck bottom just above the bottom row of mounting
                   // slots (slot top edge at 9.5 mm + material margin)
                   // — keeps the bottom row usable
panel_trim = 15.875;  // panel shortened from the top by one hole row
                      // (2U - 15.875 = 73.025 mm, 5 rows in the raster)
deck_t   = 3;
wall_t   = 3;      // wall thickness
board_w  = 230;    // t630 board width
shelf_w  = board_w + 2*wall_t + 2;  // board between the walls + 2×1 mm play
shelf_d  = 40;

// --- t630 front dimensions (verified with a test print) ---
power_c_from_left = 31;   // Power button center from the board's left edge
power_d  = 12;            // Power cutout — round, Ø12
power_to_usb = 23;        // Power center -> left edge of the 1st USB port
usb_w    = 14;  usb_h = 6.5;
audio_d  = 7;
gap      = 11;            // edge-to-edge spacing between ports
led_d    = 2;             // LED hole next to the 1st USB port
led_from_usb = 7;         // 1st USB edge -> LED hole CENTER
ports_line = 13.5;        // ports center line above the deck

// --- derived geometry ---
board_xL = -board_w/2;                        // board's left edge (panel X)
deck_top = -u_height(u)/2 + z_off + deck_t;   // deck top surface (Y)
line_y   = deck_top + ports_line;

// Positions from the board's left edge, looking FROM BEHIND the board:
usb1_left = power_c_from_left + power_to_usb;          // left edge of 1st USB
led_c     = usb1_left - led_from_usb;                  // LED next to 1st USB
usb_pitch = usb_w + gap;

// The front is viewed from the panel side => the layout is mirrored
// in X (Power on the right, ports running to the left).
power_cx  = -(board_xL + power_c_from_left);
usb1_cx   = -(board_xL + usb1_left + usb_w/2);       // center of 1st USB
usb_row_c = usb1_cx - 1.5 * usb_pitch;               // center of the 4-port row
audio_cx  = usb1_cx - 3 * usb_pitch - usb_w/2 - gap - audio_d/2;
led_cx    = -(board_xL + led_c);
led_y     = line_y - usb_h/2 + led_d/2;   // LED bottom edge = USB bottom edge

panel_cutouts = [
    ["circle", [power_cx, line_y], power_d, 0.6],
    ["linear", [usb_row_c, line_y], ["rect", [0,0], [usb_w, usb_h], 1, 0.6], 4, usb_pitch, 0],
    ["circle", [audio_cx, line_y], audio_d, 0.6],
    ["circle", [led_cx, led_y], led_d],
];

keepouts = shelf_panel_keepouts(u = u, width = shelf_w,
                                thickness = deck_t, z_offset = z_off,
                                wall_type = "slant", wall_height = 35,
                                wall_thickness = wall_t,
                                wall_sides = [true, true, false]);

panel(u = u, cutouts = panel_cutouts, mount_keepouts = keepouts,
      top_trim = panel_trim);

shelf(u = u, width = shelf_w, depth = shelf_d,
      thickness = deck_t, z_offset = z_off,
      wall_type = "slant", wall_height = 35, wall_end_height = 0,
      wall_thickness = wall_t,
      wall_sides = [true, true, false],
      holes = [
          // TODO: t630 board mounting holes — fill in after measuring
          // the pattern, e.g.: ["grid", [x, y], ["circle", [0,0], 3.4], 2, 2, [px, py]]
      ]);

// sanity check: computed positions (centers) relative to the panel center
echo(str("Power:  [", power_cx, ", ", line_y, "]"));
echo(str("USB 1-4: x from ", usb1_cx, " step -", usb_pitch, ", y = ", line_y));
echo(str("Audio:  [", audio_cx, ", ", line_y, "]"));
echo(str("LED: [", led_cx, ", ", led_y, "]"));
