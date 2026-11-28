// Gridfinity - Bin Test
//
// Test file for the bin modules.

include <../lib/bin.scad>

// Layout spacing, wide enough to keep the largest case clear of its neighbours
COL = 100;

// Default 1x1x3 bin with stacking lip
bin();

// No stacking lip, flat rim
right(COL)
  bin(stacking_lip = false);

// Lowest bin, the lip support takes up most of the wall
right(COL * 2)
  bin(units_z = 1);

// gridfinity-rebuilt wall thickness with magnets
right(COL * 3)
  bin(wall_thickness = 0.95, magnet_holes = true);

// Multi-unit bin, one lip around the whole outline
right(COL * 4)
  bin(2, 3, 2);

// Debug colors: bin base green, wall blue, stacking lip red
right(COL * 5)
  bin(debug_colors = true);

// Scoop flush with the lip's inner edge
right(COL * 6)
  bin(1, 1, 6, scoop = true, scoop_radius = 21);

// Scoop without lip, radius limited to the inside height with a warning
right(COL * 7)
  bin(1, 1, 2, stacking_lip = false, scoop = true, scoop_radius = 21);

// Inside anchors: blocks on the floor and the left and back walls, a divider along the right bottom edge
right(COL * 8)
  bin(2, 1, 3) {
    attach("inside_bottom", BOTTOM) cuboid(5);
    attach("inside_left", LEFT) cuboid(5);
    attach("inside_back", BACK) cuboid(5);
    position("inside_right_bottom") cuboid([1.2, 10, 10], anchor = RIGHT + BOTTOM);
  }

// Two bins stacked: the upper base sits in the lower lip
back(COL)
  bin(1, 1, 2)
    position(TOP) down(KL_GRIDFINITY_STACKING_LIP_HEIGHT) bin(1, 1, 2, anchor = BOTTOM);
