// Example: 2U ventilation panel — two 80 mm fans + a hex grid
// (panel only, no shelf). Render: F6, export: F7.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>

$fn = $preview ? 32 : 96;

panel(u = 2, cutouts = [
    ["fan", [-45, 0], 80, 1, "front"],
    ["fan", [ 45, 0], 80, 1, "front"],
    ["grid", [0, 0], ["hex", [0, 0], 6], 1, 5, [0, 8]],
]);
