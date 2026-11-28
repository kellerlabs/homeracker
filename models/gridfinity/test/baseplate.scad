// Gridfinity - Baseplate Test
//
// Test file for the baseplate module.

include <../lib/baseplate.scad>

// Layout spacing, wide enough to keep the largest case clear of its neighbours
COL = 100;

// Plain single cell
baseplate(1, 1);

// Single cell with magnet pockets
right(COL)
  baseplate(1, 1, magnet_holes = true);

// Single cell with magnet pockets and push-out holes
right(COL * 2)
  baseplate(1, 1, magnet_holes = true, magnet_pushout_holes = true);

// Push-out holes without magnets have no effect
right(COL * 3)
  baseplate(1, 1, magnet_pushout_holes = true);

// Multi-cell grid with magnet pockets in every cell
right(COL * 4)
  baseplate(2, 3, magnet_holes = true);
