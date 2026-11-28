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

// Two bins stacked: the upper base sits in the lower lip
back(COL)
  bin(1, 1, 2)
    position(TOP) down(KL_GRIDFINITY_STACKING_LIP_HEIGHT) bin(1, 1, 2, anchor = BOTTOM);
