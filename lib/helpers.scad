// ============================================================
// lib/helpers.scad — low-level geometric primitives
//
// Dependencies (included by main.scad, not by this file): config.scad
// ============================================================

// Optional value helper: returns v if defined, otherwise def.
// Used throughout the cutout system to implement optional trailing
// parameters in heterogeneous spec vectors.
function opt(v, def) = is_undef(v) ? def : v;

// 2D rectangle with rounded corners, centered on the origin.
// The radius is clamped so it never exceeds half of either dimension.
module rounded_rect(size, r = 0) {
    w = size[0];
    h = size[1];
    rr = min(r, w/2 - EPS, h/2 - EPS);
    if (rr > 0)
        offset(r = rr) square([w - 2*rr, h - 2*rr], center = true);
    else
        square([w, h], center = true);
}

// 2D slot ("stadium" shape): overall length l (including the end arcs),
// width d, oriented along the X axis.
module slot2d(l, d) {
    assert(l >= d, str("slot: length ", l, " < diameter ", d));
    hull() {
        translate([-(l - d)/2, 0]) circle(d = d);
        translate([ (l - d)/2, 0]) circle(d = d);
    }
}

// 2D regular hexagon; af = across-flats dimension (wrench size),
// e.g. for captive nut pockets.
module hex2d(af) {
    circle(d = af / cos(30), $fn = 6);
}

// Negative volume of a hole through material of thickness t
// (material occupies z = 0..t, front face at z = 0).
// children() = a CONVEX 2D profile. chamfer = width of a 45° chamfer,
// side = "front" | "back" | "both". Chamfers are built by hulling two
// thin slices (correct only for convex profiles — all hole types in
// this project are convex).
module hole_negative(t, chamfer = 0, side = "front") {
    ch_f = (chamfer > 0 && (side == "front" || side == "both")) ? chamfer : 0;
    ch_b = (chamfer > 0 && (side == "back"  || side == "both")) ? chamfer : 0;

    // straight body, extended beyond the material on both sides
    translate([0, 0, -EPS]) linear_extrude(t + 2*EPS) children();

    if (ch_f > 0) hull() {
        translate([0, 0, -EPS]) linear_extrude(EPS) offset(delta = ch_f + EPS) children();
        translate([0, 0, ch_f]) linear_extrude(EPS) children();
    }
    if (ch_b > 0) hull() {
        translate([0, 0, t - ch_b - EPS]) linear_extrude(EPS) children();
        translate([0, 0, t])              linear_extrude(EPS) offset(delta = ch_b + EPS) children();
    }
}

// Chamfered round hole (convenience wrapper) — negative volume.
module chamfered_cylinder(d, t, chamfer = 0, side = "front") {
    hole_negative(t, chamfer, side) circle(d = d);
}

// Plate extruded from a 2D profile (children) to thickness t, with a
// 45° chamfer of width ch on the outer edges of both faces
// (z = 0 and z = t).
module chamfered_plate(t, ch = 0) {
    c = min(ch, t/2 - EPS);
    if (c > 0) {
        hull() {
            linear_extrude(EPS) offset(delta = -c) children();
            translate([0, 0, c]) linear_extrude(EPS) children();
        }
        translate([0, 0, c]) linear_extrude(t - 2*c) children();
        hull() {
            translate([0, 0, t - c - EPS]) linear_extrude(EPS) children();
            translate([0, 0, t - EPS])     linear_extrude(EPS) offset(delta = -c) children();
        }
    } else {
        linear_extrude(t) children();
    }
}
