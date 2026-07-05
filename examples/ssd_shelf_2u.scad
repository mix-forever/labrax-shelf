// Example: 2U shelf for two 2.5" drives (SSD / HDD) side by side.
//
// Bottom-mount holes use the common 2.5"-drive pattern:
// 61.72 mm across the width × 76.6 mm along the length, M3 screws
// (SFF-8201 bottom mounts). Ventilation slots run under each drive.
// The panel gets a slot vent row for airflow.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>
include <../shelf.scad>

$fn = $preview ? 32 : 96;

u        = 2;
z_off    = 6;
deck_t   = 3;
shelf_w  = 160;
shelf_d  = 110;      // 2.5" drive is 100.45 mm long

drive_x  = [-38.5, 38.5];   // drive centers (drive width 69.85 mm)
deck_top = -u_height(u)/2 + z_off + deck_t;

panel_cutouts = [
    // vent slots above the drives
    ["grid", [0, 8], ["slot", [0,0], 30, 5, 0], 4, 2, [36, 12]],
];

shelf_holes = concat(
    // M3 mounting pattern per drive
    [for (x = drive_x) ["grid", [x, 0], ["circle", [0,0], 3 + hole_clearance],
                        2, 2, [61.72, 76.6]]],
    // ventilation slots under each drive
    [for (x = drive_x) ["grid", [x, 0], ["slot", [0,0], 25, 4, 90], 2, 2, [30, 42]]]
);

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
