// ============================================================
// Lab Rax — parametric 10" rack shelf with front panel (OpenSCAD)
//
// Project entry point. All user parameters live below, annotated
// for the OpenSCAD Customizer (Window > Customizer).
//
// The model is built in PRINT ORIENTATION: panel flat (front face
// toward the bed), shelf growing upward. In this orientation the
// whole part prints without supports (exception: the back wall —
// see README). orientation = "upright" rotates the preview into the
// in-use orientation.
//
// Cutout lists (panel_cutouts / shelf_holes) are defined below in
// the CUTOUTS section — syntax reference in README.md and
// lib/cutouts.scad.
// ============================================================

/* [Part & orientation] */
// Rendered geometry (the printed part is the monolithic assembly)
part = "assembly"; // [assembly, panel, shelf]
// print: print orientation (panel on the bed); upright: in-use orientation
orientation = "print"; // [print, upright]

/* [Panel] */
// Panel height [U]
panel_u = 1; // [1:1:5]
// Panel thickness [mm]
panel_thickness = 3; // [2:0.5:6]
// Corner radius [mm]
corner_radius = 3; // [0:0.5:8]
// Chamfer on the outer edges of both faces [mm]
edge_chamfer = 0.6; // [0:0.1:1.4]
// Length of the mounting slots [mm] (6.3 = round hole)
mount_slot_length = 10; // [6.3:0.1:14]
// Shorten the panel from the top [mm]; 15.875 = by one hole row
panel_top_trim = 0;

/* [Shelf] */
shelf_enable = true;
// Deck width [mm] (max = panel width; mounting holes covered by the
// shelf are skipped automatically)
shelf_width = 180; // [40:1:250]
// Deck depth [mm]
shelf_depth = 100; // [20:1:250]
// Deck thickness [mm]
shelf_thickness = 3; // [2:0.5:6]
// Shelf shift relative to the panel center [mm]
shelf_x_offset = 0; // [-91:1:91]
// Deck bottom plane above the panel's bottom edge [mm]
shelf_z_offset = 6; // [0:1:210]

/* [Walls] */
wall_type = "slant"; // [none, slant, rect]
// Wall height at the panel [mm]
wall_height = 30; // [0:1:80]
// slant: wall height at the deck's far end [mm] (slope from panel to end)
wall_end_height = 0; // [0:1:80]
// Wall thickness [mm]; 0 = same as deck thickness
wall_thickness = 0; // [0:0.5:8]
wall_left = true;
wall_right = true;
wall_back = true;

/* [Ribs & gussets] */
// Stiffening ribs under the deck
ribs_enable = false;
ribs_count = 3; // [1:1:9]
// Rib height below the deck [mm]
ribs_height = 8; // [3:1:30]
// Triangular panel-to-deck gussets at the sides
gusset_enable = false;
// Gusset leg length [mm] (clipped to shelf_z_offset)
gusset_size = 10; // [3:1:40]

/* [Quality] */
// Preview quality (F5) — arc segments; low = smooth model rotation
preview_quality = 24; // [12:4:96]
// Render quality (F6) / STL export — arc segments
render_quality = 128; // [48:8:256]

/* [Hidden] */
// $preview is true in the F5 preview, false during F6 render and in CLI
$fn = $preview ? preview_quality : render_quality;

include <config.scad>
include <lib/helpers.scad>
include <lib/rack_std.scad>
include <lib/cutouts.scad>
include <panel.scad>
include <shelf.scad>

// ============================================================
// CUTOUTS — declarative lists (one cutout = one line)
//
// Syntax (details in README.md):
//   ["circle", [x,y], d, chamfer, chamfer_side]
//   ["rect",   [x,y], [w,h], r, chamfer, rot, chamfer_side]
//   ["slot",   [x,y], l, d, rot, chamfer, chamfer_side]
//   ["hex",    [x,y], af, rot, chamfer, chamfer_side]
//   ["grid",   [x,y], child, nx, ny, [px,py]]
//   ["linear", [x,y], child, n, pitch, rot]
//   ["fan",    [x,y], size(40|80|120), chamfer, chamfer_side]
//   ["rpi5",   [x,y], rot]            (deck)
//   ["grid_m3"|"grid_m4", [x,y], nx, ny, [px,py]]
// ============================================================

// panel cutouts — coordinates: panel center, X right, Y up
panel_cutouts = [
    // e.g. an 80 mm fan above the shelf:
    // ["fan", [0, 12], 80, 1, "front"],
];

// deck holes — coordinates: deck center, X right, Y toward the rack's back
shelf_holes = [
    // e.g. Raspberry Pi 5:
    // ["rpi5", [0, 0], 0],
];

// ============================================================
// ASSEMBLY
// ============================================================

// panel zones covered by the shelf — mounting holes there are skipped
panel_keepouts = !shelf_enable ? [] : shelf_panel_keepouts(
    u = panel_u, width = shelf_width, thickness = shelf_thickness,
    x_offset = shelf_x_offset, z_offset = shelf_z_offset,
    wall_type = wall_type, wall_height = wall_height,
    wall_thickness = (wall_thickness <= 0 ? undef : wall_thickness),
    wall_sides = [wall_left, wall_right, wall_back],
    ribs_enable = ribs_enable, ribs_count = ribs_count,
    ribs_height = ribs_height,
    gusset_enable = gusset_enable, gusset_size = gusset_size);

module labrax_part() {
    if (part == "assembly" || part == "panel")
        panel(u = panel_u, t = panel_thickness,
              corner_r = corner_radius, edge_chamfer = edge_chamfer,
              mount_slot_l = mount_slot_length,
              mount_keepouts = panel_keepouts,
              top_trim = panel_top_trim,
              cutouts = panel_cutouts);

    if ((part == "assembly" || part == "shelf") && shelf_enable)
        shelf(u = panel_u, panel_t = panel_thickness,
              width = shelf_width, depth = shelf_depth,
              thickness = shelf_thickness,
              x_offset = shelf_x_offset, z_offset = shelf_z_offset,
              wall_type = wall_type, wall_height = wall_height,
              wall_end_height = wall_end_height,
              wall_thickness = (wall_thickness <= 0 ? undef : wall_thickness),
              wall_sides = [wall_left, wall_right, wall_back],
              ribs_enable = ribs_enable, ribs_count = ribs_count,
              ribs_height = ribs_height,
              gusset_enable = gusset_enable, gusset_size = gusset_size,
              holes = shelf_holes);
}

if (orientation == "upright")
    rotate([90, 0, 0]) labrax_part();
else
    labrax_part();

// ============================================================
// EXAMPLE CONFIGURATIONS (copy the values into the parameters above
// or open the ready-made files in examples/)
//
// 1. 2U vent panel (no shelf):
//    shelf_enable=false; panel_cutouts=[["fan",[-45,0],80], ["fan",[45,0],80]];
//
// 2. Raspberry Pi shelf (2U):
//    wall_type="slant"; shelf_holes=[["rpi5",[0,0],0]];
//
// 3. Deep 3U tray with ribs:
//    panel_u=3; shelf_depth=160; wall_type="rect"; wall_back=false;
//    ribs_enable=true; gusset_enable=true;
// ============================================================
