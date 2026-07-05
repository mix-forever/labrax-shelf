// Example: deep 3U tray — rect walls (sides only, no back wall, so it
// prints support-free), ribs and gussets, an M3 grid in the deck.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>
include <../shelf.scad>

$fn = $preview ? 32 : 96;

panel(u = 3, cutouts = [
    ["slot", [0, 45], 60, 8, 0, 1, "both"],   // cable pass-through
]);

shelf(u = 3,
      width = 210, depth = 160, z_offset = 8,
      wall_type = "rect", wall_height = 25,
      wall_sides = [true, true, false],
      ribs_enable = true, ribs_count = 4, ribs_height = 8,
      gusset_enable = true, gusset_size = 8,
      holes = [
          ["grid_m3", [0, 0], 5, 3, [40, 40]],
      ]);
