// HomeRacker - Crate
// Open crate that stacks on others of the same footprint and takes latches or splice bars on all four sides.

include <../lib/connectors.scad>
include <../lib/crates.scad>

/* [Cavity] */
// inner width in mm, the footprint is 20mm larger
width_inner = 84;  // [42:1:330]
// inner depth in mm, the footprint is 20mm larger
depth_inner = 84;  // [42:1:330]
// inner height in mm
height_inner = 82;  // [40:1:330]

/* [Strength] */
// thickness of the bottom, wide crates need more (0 = wall extension without a bottom)
bottom_strength = 2;  // [0:0.2:6]
// horizontal ribs, spread evenly between the two rims
mid_ribs = 0;  // [0:1:10]

/* [Labels] */
// slits for detachable label plates beside the closing stations
label_slits = true;

/* [Closing Stations] */
// on the front and on the back (0 = as many as fit)
stations_x = 0;  // [0:1:8]
// on the left and on the right (0 = as many as fit)
stations_y = 0;  // [0:1:8]

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
$fn = 100;

crate([width_inner, depth_inner, height_inner], bottom_strength = bottom_strength,
  stations_x = stations_x, stations_y = stations_y, mid_ribs = mid_ribs, label_slits = label_slits, debug_colors = debug_colors, anchor = BOTTOM)
  if (debug_anchors) show_anchors();
