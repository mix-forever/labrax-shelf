// Example: 3U shelf for a Mini-ITX board (170 × 170 mm)
// - 4× M3 mounting holes in the deck (157.48 × 154.94 mm rectangle),
// - I/O port window in the panel (ATX standard: 158.75 × 44.45 mm),
// - ventilation: slots in the deck under the board + a hex grid in
//   the panel.
//
// NOTE: verify the mounting-hole positions and the I/O window against
// your specific board (edge offsets vary) — see the variables below.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>
include <../shelf.scad>

$fn = $preview ? 32 : 96;

// --- configuration ---
u            = 3;     // 3U panel (133.35 mm) — the I/O window needs room
z_off        = 8;     // deck bottom above the panel's bottom edge
deck_t       = 3;     // deck thickness
standoff_h   = 6;     // standoff height under the board
board_gap    = 2;     // gap between the board's I/O edge and the panel
shelf_w      = 180;
shelf_d      = 180;   // 170 mm deep board + clearance

// --- derived geometry ---
shelf_top = -u_height(u)/2 + z_off + deck_t;        // deck top plane
io_y      = shelf_top + standoff_h + 44.45/2;       // I/O window center
// Mini-ITX holes: the front row sits 6.35 mm from the board's I/O edge
board_front = -shelf_d/2 + board_gap;               // I/O edge (deck coords)
holes_cy    = board_front + 6.35 + 154.94/2;        // hole-grid center

shelf_holes = [
    // 4× M3 holes for standoffs (2×2 grid)
    ["grid", [0, holes_cy], ["circle", [0,0], 3 + hole_clearance], 2, 2, [157.48, 154.94]],
    // ventilation slots under the board (along the depth axis)
    ["grid", [0, holes_cy], ["slot", [0,0], 30, 4, 90], 4, 3, [40, 48]],
];

panel_cutouts = [
    // ATX I/O port window, chamfered on both sides
    ["rect", [0, io_y], [159, 44.5], 2, 0.8, 0, "both"],
    // ventilation above the I/O window
    ["grid", [0, 32], ["hex", [0,0], 6], 12, 4, [9, 9]],
];

panel(u = u, cutouts = panel_cutouts,
      mount_keepouts = shelf_panel_keepouts(
          u = u, width = shelf_w, thickness = deck_t, z_offset = z_off,
          wall_type = "slant", wall_height = 50,
          gusset_enable = true, gusset_size = 8));

shelf(u = u, width = shelf_w, depth = shelf_d,
      thickness = deck_t, z_offset = z_off,
      wall_type = "slant", wall_height = 50, wall_end_height = 0,
      wall_sides = [true, true, false],
      gusset_enable = true, gusset_size = 8,
      holes = shelf_holes);
