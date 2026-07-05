// ============================================================
// panel.scad — front panel, N units tall, with ears and M6 slots
//
// Model orientation = PRINT orientation: the panel lies flat,
// panel plane = XY (centered at [0,0]), thickness along +Z,
// front face at z = 0 — the side facing the print bed.
// Cutout coordinate system: panel center, X right, Y up.
//
// Dependencies (included by main.scad, not by this file):
//   config.scad, lib/helpers.scad, lib/rack_std.scad, lib/cutouts.scad
// ============================================================

module panel(
    u                  = 2,               // height [U]
    t                  = PANEL_T_DEFAULT, // thickness [mm]
    corner_r           = 3,               // corner radius [mm]
    edge_chamfer       = 0.6,             // chamfer on outer edges, both faces [mm]
    mount_hole_chamfer = 0.6,             // front-side chamfer of mounting slots [mm]
    mount_slot_l       = 10,              // overall length of mounting slots [mm];
                                          // = MOUNT_HOLE_D + clearance => round hole
    mount_keepouts     = [],              // [[cx,cy],[w,h]] zones covered by the shelf
                                          // (see shelf_panel_keepouts in shelf.scad)
    keepout_margin     = 0.5,             // material margin around keepout zones [mm]
    top_trim           = 0,               // shorten the panel from the top [mm]
                                          // (15.875 = by one hole row)
    cutouts            = []               // declarative cutout list (lib/cutouts.scad)
) {
    rack_validate(u);
    h = u_height(u);
    y_top = h/2 - top_trim;               // top edge of the shortened panel
    assert(top_trim >= 0 && top_trim <= h - RACK_U/2,
           str("top_trim out of range 0..", h - RACK_U/2, ": ", top_trim));
    slot_l = max(mount_slot_l, MOUNT_HOLE_D + hole_clearance);
    slot_d = MOUNT_HOLE_D + hole_clearance;
    validate_cutouts(cutouts, PANEL_W, h,
                     mount_hole_positions(u), slot_l/2 + 1, y_max = y_top);

    difference() {
        chamfered_plate(t, edge_chamfer) panel_outline(u, corner_r, top_trim);

        // M6 mounting holes — horizontal slots (sideways adjustment);
        // holes are skipped where the shelf covers them from behind or
        // where they fall outside the shortened outline; all remaining
        // holes are cut normally
        for (m = mount_hole_positions(u))
            if (m[1] + slot_d/2 + 3 > y_top)
                echo(str("INFO: skipped mounting hole @ ", m,
                         " — outside the shortened panel (top_trim)"));
            else if (_mount_blocked(m, mount_keepouts, slot_l/2, slot_d/2, keepout_margin))
                echo(str("INFO: skipped mounting hole @ ", m,
                         " — covered by the shelf"));
            else
                translate(m)
                    hole_negative(t, mount_hole_chamfer, "front")
                        slot2d(slot_l, MOUNT_HOLE_D + hole_clearance);

        // user cutouts
        for (c = cutouts) cutout(c, t);
    }
}

// True when a mounting slot at point m (half-extents hx, hy) collides
// with any keepout rectangle [[cx,cy],[w,h]] (+ margin).
function _mount_blocked(m, keepouts, hx, hy, margin) =
    len([for (k = keepouts)
            if (abs(m[0] - k[0][0]) < hx + k[1][0]/2 + margin &&
                abs(m[1] - k[0][1]) < hy + k[1][1]/2 + margin) 1]) > 0;
