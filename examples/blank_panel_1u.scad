// Example: 1U blank panel — a test print for verifying the fit in the
// rack and tuning hole_clearance.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>

$fn = $preview ? 32 : 96;

panel(u = 1);
