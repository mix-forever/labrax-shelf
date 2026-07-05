// ============================================================
// lib/rack_std.scad — Lab Rax rack-standard geometry
//
// Dependencies (included by main.scad, not by this file):
//   config.scad, lib/helpers.scad
// ============================================================

// Height of n rack units [mm].
function u_height(n) = n * RACK_U;

// Positions [x, y] of ALL M6 mounting holes for a panel u units tall.
// Coordinate system: panel center, X to the right, Y up.
// 3 holes per U on each ear (left and right) => 2 * 3 * u positions.
function mount_hole_positions(u) = [
    for (sx = [-1, 1], i = [0 : u - 1], p = HOLE_PATTERN_1U)
        [sx * MOUNT_HOLE_SPACING_X / 2, -u_height(u)/2 + i * RACK_U + p]
];

// Panel outline (2D) — full width with the mounting ears integrated
// into a single contour. top_trim shortens the panel from the top
// (the bottom edge stays at -u_height(u)/2, so the coordinate system
// and all shelf math remain unchanged).
module panel_outline(u, corner_r = 3, top_trim = 0) {
    translate([0, -top_trim/2])
        rounded_rect([PANEL_W, u_height(u) - top_trim], corner_r);
}

// System-level panel validation.
module rack_validate(u) {
    assert(u >= 1 && u <= MAX_U, str("panel_u out of range 1..", MAX_U, ": ", u));
    assert(PANEL_W <= BUILD_PLATE_XY,
           str("panel width ", PANEL_W, " mm > build plate ", BUILD_PLATE_XY, " mm"));
    assert(u_height(u) <= BUILD_PLATE_XY,
           str("panel height ", u_height(u), " mm > build plate ", BUILD_PLATE_XY, " mm"));
}
