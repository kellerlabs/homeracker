// HomeRacker - Gridfinity Crate Bumper
// Soft bottom that snaps over the bottom rim of a Gridfinity crate. Print it in TPU.

include <../lib/gridfinity_crate.scad>

/* [Cavity] */
// inner width of the crate in units of 42mm
units_x = 2;  // [1:1:7]
// inner depth of the crate in units of 42mm
units_y = 2;  // [1:1:7]

/* [Material] */
// how much the filament shrinks in percent (0.3 = TPU for AMS)
shrinkage = 0.3;  // [0:0.1:2]

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;

gridfinity_crate_bumper(units_x, units_y, shrinkage = shrinkage, debug_colors = debug_colors, anchor = BOTTOM)
  if (debug_anchors) show_anchors();
