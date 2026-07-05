// ============================================================
// button.scad — button generator for Lab Rax panels
//
// A button inserted into a panel cutout from the back:
//  - a round or rectangular face (cap), smaller than the panel
//    cutout by `clearance` per side,
//  - a flange (collar) around the body — it rests against the back
//    of the panel and keeps the button from falling out the front,
//  - a central pin at the back that presses the tactile switch on
//    the board.
//
// Cutout dimensions are given EXACTLY as in the panel cutout list
// (diameter for circle, [w, h] for rect) — the clearance is
// subtracted automatically.
//
// Print orientation: face down on the bed (as generated) — a smooth
// face and a clean rounded face edge. The flange is a plain
// overhang: print with small supports under the flange.
// For backlit buttons (e.g. Power) print in transparent filament
// with 100% infill.
// ============================================================

include <config.scad>
include <lib/helpers.scad>

/* [Face shape] */
button_shape = "circle"; // [circle, rect]
// circle: panel cutout diameter [mm]
hole_d = 12;
// rect: panel cutout width and height [mm]
hole_w = 14; // [4:0.5:40]
hole_h = 6.5; // [4:0.5:40]
// rect: cutout corner radius [mm]
hole_r = 1;
// face-to-cutout clearance per side [mm]
clearance = 0.25; // [0.1:0.05:0.6]

/* [Button geometry] */
// how far the face protrudes in front of the panel [mm]
face_proud = 1.5; // [0:0.25:5]
// face edge rounding radius [mm]
face_round = 0.8; // [0:0.1:2]
// panel thickness the body passes through [mm]
panel_t = 3; // [2:0.5:6]
// flange width per side [mm]
flange_w = 1.5; // [0.8:0.1:4]
// flange thickness [mm]
flange_t = 1.5; // [0.8:0.1:4]

/* [Pin] */
// pin diameter [mm]
pin_d = 4; // [2:0.5:10]
// pin length behind the flange [mm] — distance to the switch, measure it!
pin_l = 2; // [1:0.5:30]

/* [Quality] */
preview_quality = 48; // [24:8:96]
render_quality = 128; // [48:8:256]

/* [Hidden] */
$fn = $preview ? preview_quality : render_quality;

// --- face profile (2D, clearance already subtracted) ---
module _button_face_2d() {
    if (button_shape == "circle")
        circle(d = hole_d - 2*clearance);
    else
        rounded_rect([hole_w - 2*clearance, hole_h - 2*clearance],
                     max(hole_r - clearance, 0));
}

// Face edge rounding: a quarter-round torus built by hulling
// consecutive offset slices of the profile (valid for convex
// profiles). Avoids the cost of minkowski().
module _rounded_front(r) {
    steps = $preview ? 6 : 12;
    for (i = [0 : steps - 1]) {
        z0 = r * i / steps;
        z1 = r * (i + 1) / steps;
        in0 = r - sqrt(r*r - pow(r - z0, 2));
        in1 = r - sqrt(r*r - pow(r - z1, 2));
        hull() {
            translate([0, 0, z0]) linear_extrude(EPS)
                offset(delta = -in0) _button_face_2d();
            translate([0, 0, z1]) linear_extrude(EPS)
                offset(delta = -in1) _button_face_2d();
        }
    }
}

// The button; z = 0 is the face (bed side when printing).
module button() {
    body_l = face_proud + panel_t;   // face + pass through the panel
    r = min(face_round,
            button_shape == "circle" ? hole_d/2 - clearance
                                     : min(hole_w, hole_h)/2 - clearance);

    // rounded face edge + body
    if (r > 0) {
        _rounded_front(r);
        translate([0, 0, r - EPS]) linear_extrude(body_l - r + 2*EPS)
            _button_face_2d();
    } else {
        linear_extrude(body_l + EPS) _button_face_2d();
    }

    // flange (plain overhang — print with supports)
    translate([0, 0, body_l])
        linear_extrude(flange_t) offset(delta = flange_w) _button_face_2d();

    // central pin
    translate([0, 0, body_l + flange_t - EPS])
        cylinder(d = pin_d, h = pin_l + EPS);
}

button();

echo(str("Face: ", button_shape == "circle"
         ? str("Ø", hole_d - 2*clearance)
         : str(hole_w - 2*clearance, " x ", hole_h - 2*clearance),
         " mm (cutout ", button_shape == "circle"
         ? str("Ø", hole_d) : str(hole_w, " x ", hole_h),
         ", clearance ", clearance, "/side)"));
echo(str("Total length: ",
         face_proud + panel_t + flange_t + pin_l, " mm"));
