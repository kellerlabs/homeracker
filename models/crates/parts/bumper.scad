// HomeRacker - Crate Bumper
// Soft bottom that snaps over the bottom rim of a crate of the same size. Print it in TPU.

include <../lib/bumper.scad>

/* [Cavity] */
// inner width of the crate in mm
width_inner = 84;  // [42:1:330]
// inner depth of the crate in mm
depth_inner = 84;  // [42:1:330]

/* [Closing Stations] */
// on the front and on the back (0 = as many as fit), the same as on the crate
stations_x = 0;  // [0:1:8]
// on the left and on the right (0 = as many as fit), the same as on the crate
stations_y = 0;  // [0:1:8]

/* [Material] */
// how much the filament shrinks in percent (0.3 = TPU for AMS)
shrinkage = 0.3;  // [0:0.1:2]

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
$fn = 100;

crate_bumper([width_inner, depth_inner], stations_x = stations_x, stations_y = stations_y, shrinkage = shrinkage, debug_colors = debug_colors, anchor = BOTTOM)
  if (debug_anchors) show_anchors();
