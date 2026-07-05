// ============================================================
// lib/cutouts.scad — declarative hole/cutout system
//
// A cutout is a vector: [type, [x, y], parameters...]. Optional
// trailing parameters may be omitted (is_undef + opt() convention).
//
// Supported types:
//   ["circle", [x,y], d, chamfer, chamfer_side]
//   ["rect",   [x,y], [w,h], r, chamfer, rot, chamfer_side]
//   ["slot",   [x,y], l, d, rot, chamfer, chamfer_side]   // l = overall length
//   ["hex",    [x,y], af, rot, chamfer, chamfer_side]     // af = across flats
//   ["grid",   [x,y], child_spec, nx, ny, [px,py]]        // [x,y] = grid center
//   ["linear", [x,y], child_spec, n, pitch, rot]
//   ["fan",    [x,y], size, chamfer, chamfer_side]        // size: 40 | 80 | 120
//   ["rpi5",   [x,y], rot]                                // Raspberry Pi 5/4/3B+
//   ["grid_m3"/["grid_m4"], [x,y], nx, ny, [px,py]]       // generic screw grids
//
// chamfer_side = "front" | "back" | "both" (default "front").
// The negative volume is cut through material of thickness t,
// front face at z = 0.
//
// Dependencies (included by main.scad): config.scad, lib/helpers.scad
// ============================================================

// --- spec accessors (positional-index helpers for readability) ---
function spec_type(s) = s[0];
function spec_pos(s)  = s[1];

// --- PC fan presets: size -> [screw spacing, opening diameter] ---
function fan_data(size) =
    size == 40  ? [32,    38]    :
    size == 80  ? [71.5,  76.5]  :
    size == 120 ? [105,   116.5] :
    undef;
FAN_SCREW_D = 4.3;          // fan screws: M4 with clearance

// --- Raspberry Pi preset (5/4/3B+): M2.5 hole pattern ---
RPI_PATTERN = [58, 49];
RPI_HOLE_D  = 2.5;          // + hole_clearance

// ------------------------------------------------------------
// Dispatcher: negative volume of a cutout spec, through thickness t.
// Patterns (grid/linear) recurse into cutout() with their child spec.
// ------------------------------------------------------------
module cutout(spec, t) {
    type = spec_type(spec);
    pos  = spec_pos(spec);

    translate(pos) {
        if (type == "circle") {
            d = spec[2]; ch = opt(spec[3], 0); side = opt(spec[4], "front");
            hole_negative(t, ch, side) circle(d = d);
        }
        else if (type == "rect") {
            size = spec[2]; r = opt(spec[3], 0); ch = opt(spec[4], 0);
            rot = opt(spec[5], 0); side = opt(spec[6], "front");
            rotate([0, 0, rot]) hole_negative(t, ch, side) rounded_rect(size, r);
        }
        else if (type == "slot") {
            l = spec[2]; d = spec[3]; rot = opt(spec[4], 0);
            ch = opt(spec[5], 0); side = opt(spec[6], "front");
            rotate([0, 0, rot]) hole_negative(t, ch, side) slot2d(l, d);
        }
        else if (type == "hex") {
            af = spec[2]; rot = opt(spec[3], 0);
            ch = opt(spec[4], 0); side = opt(spec[5], "front");
            rotate([0, 0, rot]) hole_negative(t, ch, side) hex2d(af);
        }
        else if (type == "grid") {
            child = spec[2]; nx = spec[3]; ny = spec[4]; pitch = spec[5];
            for (i = [0 : nx - 1], j = [0 : ny - 1])
                translate([(i - (nx - 1)/2) * pitch[0],
                           (j - (ny - 1)/2) * pitch[1]])
                    cutout(child, t);
        }
        else if (type == "linear") {
            child = spec[2]; n = spec[3]; pitch = spec[4]; rot = opt(spec[5], 0);
            rotate([0, 0, rot])
                for (i = [0 : n - 1])
                    translate([(i - (n - 1)/2) * pitch, 0])
                        cutout(child, t);
        }
        else if (type == "fan") {
            size = spec[2]; fd = fan_data(size);
            assert(!is_undef(fd), str("fan: unknown size ", size, " (40/80/120)"));
            ch = opt(spec[3], 0); side = opt(spec[4], "front");
            hole_negative(t, ch, side) circle(d = fd[1]);
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * fd[0]/2, sy * fd[0]/2])
                    hole_negative(t) circle(d = FAN_SCREW_D);
        }
        else if (type == "rpi5") {
            rot = opt(spec[2], 0);
            rotate([0, 0, rot])
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * RPI_PATTERN[0]/2, sy * RPI_PATTERN[1]/2])
                        hole_negative(t) circle(d = RPI_HOLE_D + hole_clearance);
        }
        else if (type == "grid_m3" || type == "grid_m4") {
            d = (type == "grid_m3" ? 3 : 4) + hole_clearance;
            cutout(["grid", [0, 0], ["circle", [0, 0], d],
                    spec[2], spec[3], spec[4]], t);
        }
        else {
            assert(false, str("cutout: unknown hole type '", type, "'"));
        }
    }
}

// ------------------------------------------------------------
// Validation — approximate half-extents [hx, hy] of a cutout.
// ------------------------------------------------------------

// Axis-aligned bounding box of a rectangle with half-extents hx, hy
// rotated by rot degrees (exact for rectangles).
function _rot_aabb(hx, hy, rot) = [
    hx * abs(cos(rot)) + hy * abs(sin(rot)),
    hx * abs(sin(rot)) + hy * abs(cos(rot))
];

function spec_bounds(s) =
    let (t = spec_type(s))
    t == "circle" ? let (c = s[2]/2 + opt(s[3], 0)) [c, c] :
    t == "rect"   ? _rot_aabb(s[2][0]/2 + opt(s[4], 0),
                              s[2][1]/2 + opt(s[4], 0), opt(s[5], 0)) :
    t == "slot"   ? _rot_aabb(s[2]/2 + opt(s[5], 0),
                              s[3]/2 + opt(s[5], 0), opt(s[4], 0)) :
    t == "hex"    ? let (c = s[2]/sqrt(3) + opt(s[4], 0)) [c, c] :
    t == "grid"   ? spec_bounds(s[2]) + [(s[3] - 1) * s[5][0] / 2,
                                         (s[4] - 1) * s[5][1] / 2] :
    t == "linear" ? spec_bounds(s[2]) + _rot_aabb((s[3] - 1) * s[4] / 2, 0,
                                                  opt(s[5], 0)) :
    t == "fan"    ? let (fd = fan_data(s[2]),
                         c  = max(fd[1]/2 + opt(s[3], 0),
                                  fd[0]/2 + FAN_SCREW_D/2)) [c, c] :
    t == "rpi5"   ? let (hr = (RPI_HOLE_D + hole_clearance)/2)
                    _rot_aabb(RPI_PATTERN[0]/2, RPI_PATTERN[1]/2, opt(s[2], 0))
                    + [hr, hr] :
    (t == "grid_m3" || t == "grid_m4") ?
        let (hr = ((t == "grid_m3" ? 3 : 4) + hole_clearance)/2)
        [(s[2] - 1) * s[4][0] / 2 + hr, (s[3] - 1) * s[4][1] / 2 + hr] :
    [0, 0];

// Validates a list of cutouts against a w × h outline centered at [0,0]:
//  - assert (hard error) when a cutout extends outside the outline,
//  - echo warning when a cutout may collide with a mounting hole
//    (circumscribed-circle approximation — false positives possible).
// y_max: optional upper Y bound (for panels shortened with top_trim);
// defaults to h/2 (symmetric outline).
module validate_cutouts(specs, w, h, mount_positions = [], mount_r = 0,
                        y_max = undef) {
    ymax = opt(y_max, h/2);
    for (s = specs) {
        b = spec_bounds(s);
        p = spec_pos(s);
        assert(abs(p[0]) + b[0] <= w/2 + EPS
               && p[1] + b[1] <= ymax + EPS
               && b[1] - p[1] <= h/2 + EPS,
               str("cutout '", spec_type(s), "' @ ", p,
                   " extends outside the ", [w, h], " outline (half-extents ", b, ")"));
        r = norm(b);
        for (m = mount_positions)
            if (norm(p - m) < r + mount_r)
                echo(str("WARNING: cutout '", spec_type(s), "' @ ", p,
                         " may collide with mounting hole @ ", m,
                         " (circumscribed-circle approximation)"));
    }
}
