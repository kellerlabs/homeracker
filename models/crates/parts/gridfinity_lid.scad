// HomeRacker - Gridfinity Crate Lid
// Closes a Gridfinity crate and nests in the stacking lips of the topmost bins. Print it as it lies, upside down.

include <../lib/gridfinity_crate.scad>

/* [Cavity] */
// inner width of the crate in units of 42mm
units_x = 2;  // [1:1:7]
// inner depth of the crate in units of 42mm
units_y = 2;  // [1:1:7]

/* [Options] */
// 6x2mm magnet pockets, for bins with top magnets
magnet_holes = false;

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;

gridfinity_crate_lid(units_x, units_y, magnet_holes = magnet_holes, debug_colors = debug_colors, anchor = TOP, orient = DOWN)
  if (debug_anchors) show_anchors();
