// Gridfinity - Bin
// Printable bin with optional stacking lip.

include <BOSL2/std.scad>
include <../../core/lib/constants.scad>
include <../lib/bin.scad>

/* [Parameters] */
// x dimensions (in multiples of 42mm)
grid_x = 1;  // [1:1:10]
// y dimensions (in multiples of 42mm)
grid_y = 1;  // [1:1:10]
// height (in multiples of 7mm, bin base included, stacking lip excluded)
grid_z = 3;  // [1:1:20]

/* [Scoop] */
// rounding along the front bottom edge inside the bin
scoop = false;
// scoop radius, limited to the inside height
scoop_radius = 14;  // [7:1:21]

/* [Advanced] */
// wall thickness
wall_thickness = 1.2;  // [1.2:1.2mm (default), 0.95:0.95mm (gridfinity-rebuilt)]
// rim on top that receives a stacked bin's base
stacking_lip = true;
// 6x2mm magnet pockets in each cell's bottom corners
magnet_holes = true;

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;

bin(grid_x, grid_y, grid_z, wall_thickness = wall_thickness, stacking_lip = stacking_lip, magnet_holes = magnet_holes, scoop = scoop, scoop_radius = scoop_radius, debug_colors = debug_colors)
  if (debug_anchors) show_anchors();
