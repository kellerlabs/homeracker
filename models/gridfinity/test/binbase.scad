// Gridfinity - Bin Base Test
//
// Test file for the bin base modules.

include <../lib/binbase.scad>

// Layout spacing, wide enough to keep the largest case clear of its neighbours
COL = 100;

// Plain single cell
binbase(1, 1);

// Single cell with magnet pockets
right(COL)
  binbase(1, 1, magnet_holes = true);

// Multi-cell grid with magnet pockets in every cell
right(COL * 2)
  binbase(2, 3, magnet_holes = true);

// Top plate on a grid with magnet pockets
right(COL * 4)
  binbase_with_topplate(2, 2, topplate_thickness = 2, magnet_holes = true);
