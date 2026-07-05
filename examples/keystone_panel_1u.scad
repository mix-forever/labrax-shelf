// Example: 1U keystone patch panel — 6 snap-in keystone ports
// (RJ45, USB, HDMI couplers...).
//
// NOTE: keystone modules latch onto thin panels (typically 1.5–2 mm),
// so this panel is generated 2 mm thick. Verify the cutout size with
// your modules — common snap-in openings range 14.5–15.0 × 16.0–16.6 mm;
// adjust key_w / key_h below and reprint a single-port test first.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>

$fn = $preview ? 32 : 96;

ports     = 6;     // number of keystone ports
key_w     = 14.7;  // keystone opening width [mm]
key_h     = 16.4;  // keystone opening height [mm]
key_pitch = 22;    // port-to-port spacing, center-to-center [mm]

panel(u = 1, t = 2,   // 2 mm — thin enough for the keystone latch
      cutouts = [
          ["linear", [0, 0], ["rect", [0,0], [key_w, key_h], 0.5], ports, key_pitch, 0],
      ]);
