// Example: 2U shelf for two Raspberry Pi 5 side by side, ports facing
// the front — a compact cluster node.
//
// Each Pi sits across the deck (56 mm wide, 85 mm deep), Ethernet/USB
// edge toward the panel. The panel gets one port window per Pi.
// The rpi5 hole preset is rotated 90° to match this orientation.
//
// NOTE: the Pi's mounting-hole pattern is not centered on the board —
// fine-tune the pattern centers (pi_x, holes_y) against your standoffs.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>
include <../shelf.scad>

$fn = $preview ? 32 : 96;

u          = 2;
z_off      = 6;
deck_t     = 3;
standoff_h = 6;      // standoff height under the boards
shelf_w    = 150;
shelf_d    = 100;    // Pi is 85 mm deep

pi_x    = [-35, 35];                          // board centers (X)
deck_top = -u_height(u)/2 + z_off + deck_t;   // deck top surface (panel Y)
holes_y = -5;                                 // hole-pattern center (deck Y)

// port window per Pi: Ethernet + 2×USB stack is ~18 mm tall above the
// board; window spans from just above the deck to standoff + 20 mm
win_h = standoff_h + 20;
win_y = deck_top + 1 + win_h/2;

panel_cutouts = concat(
    [for (x = pi_x) ["rect", [x, win_y], [58, win_h], 1.5, 0.6]],
    // ventilation between and above the windows
    [["grid", [0, 32], ["hex", [0,0], 6], 10, 1, [9, 0]]]
);

shelf_holes = [
    for (x = pi_x) ["rpi5", [x, holes_y], 90]   // pattern rotated 90°
];

panel(u = u, cutouts = panel_cutouts,
      mount_keepouts = shelf_panel_keepouts(
          u = u, width = shelf_w, thickness = deck_t, z_offset = z_off,
          wall_type = "slant", wall_height = 12,
          gusset_enable = true, gusset_size = 6));

shelf(u = u, width = shelf_w, depth = shelf_d,
      thickness = deck_t, z_offset = z_off,
      wall_type = "slant", wall_height = 12, wall_end_height = 0,
      wall_sides = [true, true, false],
      gusset_enable = true, gusset_size = 6,
      holes = shelf_holes);
