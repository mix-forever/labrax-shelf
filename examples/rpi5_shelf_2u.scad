// Example: 1U shelf for a Raspberry Pi 5 — slant walls, gussets,
// M2.5 mounting holes for the board + ventilation slots in the deck.

include <../config.scad>
include <../lib/helpers.scad>
include <../lib/rack_std.scad>
include <../lib/cutouts.scad>
include <../panel.scad>
include <../shelf.scad>

$fn = $preview ? 32 : 96;

panel(u = 1);

shelf(u = 1,
      width = 120, depth = 100, z_offset = 6,
      wall_type = "slant", wall_height = 12, wall_end_height = 0,
      wall_sides = [true, true, false],
      gusset_enable = true, gusset_size = 6,
      holes = [
          ["rpi5", [0, 0], 0],
          ["grid", [0, 35], ["slot", [0, 0], 20, 4, 0], 3, 1, [30, 0]],
      ]);
