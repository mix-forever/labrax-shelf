// Example: 1U cable pass-through panel — a wide central opening with
// chamfered edges (gentle on cable jackets) plus zip-tie anchor slots
// on both sides for strain relief.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>

$fn = $preview ? 32 : 96;

panel(u = 1, cutouts = [
    // main pass-through: 120 mm slot, chamfered on both faces
    ["slot", [0, 0], 120, 24, 0, 1, "both"],
    // zip-tie anchors: two vertical 8×4 slots per side, 16 mm apart —
    // loop a tie through the pair and around the cable bundle
    ["linear", [-80, 0], ["slot", [0,0], 8, 4, 90], 2, 16, 90],
    ["linear", [ 80, 0], ["slot", [0,0], 8, 4, 90], 2, 16, 90],
]);
