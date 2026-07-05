// ============================================================
// shelf.scad — monolithic shelf attached to the back of the panel
//
// Model orientation = PRINT orientation (panel flat on the bed):
//   panel plane = XY, +Z = rack depth,
//   +Y in the panel plane = "up" in the in-use orientation.
// The deck (shelf plate) grows out of the panel's back face
// (z = panel_t) in +Z.
//
// "slant" walls (side walls): vertical walls whose top edge slopes
// down from wall_height at the panel to wall_end_height at the far
// end of the deck. In print orientation every layer is contained
// within the previous one — prints support-free at any slope.
// The back wall is always vertical (90° to the deck); in "slant"
// mode its height is wall_end_height (continuous with the side
// walls — skipped when 0), in "rect" mode it is wall_height. In the
// panel-on-bed print orientation the back wall is an overhang
// (an echo warning is emitted).
//
// Deck holes (holes parameter): coordinate system = deck center,
// X right, Y toward the back of the rack; the "front" side of a hole
// (for chamfers) = the top, usable surface of the deck.
//
// Dependencies (included by main.scad, not by this file):
//   config.scad, lib/helpers.scad, lib/rack_std.scad, lib/cutouts.scad
// ============================================================

module shelf(
    u              = 2,               // panel height [U] — positioning and clipping
    panel_t        = PANEL_T_DEFAULT, // panel thickness [mm]
    width          = 180,             // deck width [mm], <= PANEL_W
    depth          = 100,             // deck depth [mm]
    thickness      = PANEL_T_DEFAULT, // deck thickness [mm]
    x_offset       = 0,               // shift relative to panel center [mm]
    z_offset       = 6,               // deck bottom above the panel's bottom edge [mm]
    wall_type      = "none",          // "none" | "slant" | "rect"
    wall_height    = 15,              // wall height at the panel (above deck top) [mm]
    wall_end_height = 0,              // slant: wall height at the deck's far end [mm]
    wall_thickness = undef,           // wall thickness; undef => = thickness
    wall_sides     = [true, true, true],  // [left, right, back]
    ribs_enable    = false,
    ribs_count     = 3,
    ribs_height    = 8,
    ribs_thickness = 2,
    gusset_enable  = false,
    gusset_size    = 10,
    holes          = []               // declarative list of deck holes
) {
    H  = u_height(u);
    wt = opt(wall_thickness, thickness);
    y0 = -H/2 + z_offset;   // deck bottom plane
    y1 = y0 + thickness;    // deck top plane
    xL = x_offset - width/2;
    xR = x_offset + width/2;
    zb = panel_t + depth;   // far end of the deck
    // back wall: vertical; height depends on wall type
    // (slant => continuity with the sloped side walls)
    back_h = (wall_type == "rect") ? wall_height : wall_end_height;
    back_visible = (wall_type != "none" && wall_sides[2] && back_h > 0);

    // --- validation ---
    assert(wall_type == "none" || wall_type == "slant" || wall_type == "rect",
           str("unknown wall_type '", wall_type, "'"));
    assert(width <= PANEL_W,
           str("shelf_width ", width, " mm > panel width ", PANEL_W, " mm"));
    assert(abs(x_offset) + width/2 <= PANEL_W/2 + EPS,
           "shelf extends outside the panel outline (check shelf_x_offset)");
    assert(y0 >= -H/2 - EPS && y1 <= H/2 + EPS,
           "deck outside the panel outline — check shelf_z_offset / shelf_thickness");
    assert(wall_type != "slant" || wall_end_height <= wall_height + EPS,
           "wall_end_height must not exceed wall_height");
    assert(zb <= BUILD_PLATE_XY,
           str("print height ", zb, " mm > build plate ", BUILD_PLATE_XY, " mm"));
    if (back_visible)
        echo("WARNING: the back wall is an overhang — it needs supports in the panel-on-bed orientation.");
    if (wall_type == "slant" && wall_sides[2] && wall_end_height <= 0)
        echo("INFO: back wall skipped (wall_end_height = 0).");
    if (wall_type != "none" && y1 + wall_height > H/2 + EPS)
        echo("INFO: walls clipped to the panel's top edge.");
    if (ribs_enable && y0 - ribs_height < -H/2 - EPS)
        echo("INFO: ribs clipped to the panel's bottom edge.");
    validate_cutouts(holes, width, depth);

    difference() {
        union() {
            // deck (overlaps the panel by EPS for a clean boolean union)
            translate([xL, y0, panel_t - EPS])
                cube([width, thickness, depth + EPS]);

            // walls / ribs / gussets — clipped to the panel height band
            intersection() {
                union() {
                    if (wall_type != "none") {
                        h_end = (wall_type == "slant") ? wall_end_height : wall_height;
                        if (wall_sides[0]) _shelf_side_wall(xL,      y1, wall_height, h_end, wt, panel_t, zb);
                        if (wall_sides[1]) _shelf_side_wall(xR - wt, y1, wall_height, h_end, wt, panel_t, zb);
                        if (back_visible)  _shelf_back_wall(xL, width, y1, back_h, wt, zb);
                    }
                    if (ribs_enable && ribs_count > 0)
                        for (i = [1 : ribs_count])
                            translate([xL + i * width/(ribs_count + 1) - ribs_thickness/2,
                                       y0 - ribs_height, panel_t - EPS])
                                cube([ribs_thickness, ribs_height + EPS, depth + EPS]);
                    if (gusset_enable) {
                        g = min(gusset_size, z_offset); // never below the panel's bottom edge
                        if (g > 0)
                            for (x = [xL, xR - wt])
                                translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(wt)
                                    polygon([[y0 + EPS, panel_t - EPS],
                                             [y0 + EPS, panel_t + g],
                                             [y0 - g,   panel_t - EPS]]);
                    }
                }
                translate([-BUILD_PLATE_XY, -H/2, -1])
                    cube([2*BUILD_PLATE_XY, H, 2*BUILD_PLATE_XY]);
            }
        }

        // deck holes: local [x,y] -> global [x, depth];
        // the "front" of each negative sits on the deck's top surface (y1)
        translate([x_offset, y1, panel_t + depth/2]) rotate([90, 0, 0])
            for (h = holes) cutout(h, thickness);
    }
}

// Side wall: a vertical wall of thickness wt at x = [x0, x0+wt].
// Its profile in the (Y = in-use up, Z = depth) plane is extruded
// along X: height h0 at the panel (z0), sloping to h1 at the deck
// end (zb).
module _shelf_side_wall(x0, y1, h0, h1, wt, z0, zb) {
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(wt)
        polygon([[y1 - EPS, z0 - EPS], [y1 + h0, z0 - EPS],
                 [y1 + h1, zb], [y1 - EPS, zb]]);
}

// Back wall: a vertical wall (90° to the deck) on the deck's far edge.
module _shelf_back_wall(x0, len, y1, wh, wt, zb) {
    translate([x0, y1 - EPS, zb - wt])
        cube([len, wh + EPS, wt]);
}

// ------------------------------------------------------------
// Shelf-to-panel contact zones — rectangles [[cx,cy],[w,h]] in the
// panel plane where the shelf covers the panel from behind.
// panel() skips mounting holes that collide with these zones
// (holes above and below an obstacle are still cut).
// Parameters mirror the corresponding shelf() parameters.
// ------------------------------------------------------------
function shelf_panel_keepouts(
    u, width, thickness = PANEL_T_DEFAULT, x_offset = 0, z_offset = 6,
    wall_type = "none", wall_height = 15, wall_thickness = undef,
    wall_sides = [true, true, true],
    ribs_enable = false, ribs_count = 3, ribs_height = 8, ribs_thickness = 2,
    gusset_enable = false, gusset_size = 10
) =
    let (H  = u_height(u),
         wt = opt(wall_thickness, thickness),
         y0 = -H/2 + z_offset,
         y1 = y0 + thickness,
         xL = x_offset - width/2,
         xR = x_offset + width/2,
         g  = min(gusset_size, z_offset))
    concat(
        // deck
        [[[x_offset, y0 + thickness/2], [width, thickness]]],
        // side walls (full wall_height where they meet the panel)
        (wall_type != "none" && wall_sides[0]) ?
            [[[xL + wt/2, y1 + wall_height/2], [wt, wall_height]]] : [],
        (wall_type != "none" && wall_sides[1]) ?
            [[[xR - wt/2, y1 + wall_height/2], [wt, wall_height]]] : [],
        // ribs below the deck
        (ribs_enable && ribs_count > 0) ?
            [for (i = [1 : ribs_count])
                [[xL + i * width/(ribs_count + 1), y0 - ribs_height/2],
                 [ribs_thickness, ribs_height]]] : [],
        // gussets
        (gusset_enable && g > 0) ?
            [[[xL + wt/2, y0 - g/2], [wt, g]],
             [[xR - wt/2, y0 - g/2], [wt, g]]] : []
    );
