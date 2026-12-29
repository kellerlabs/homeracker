// HomeRacker - Gridfinity Crate
// Crate with a Gridfinity baseplate built into its bottom. All sizes are inner measurements.

include <../lib/gridfinity_crate.scad>

/* [View] */
// what to show: the labels on the crate, or crate and labels laid out for printing. Switch to print before you export.
part = "assembly";  // [assembly, print]

/* [Cavity] */
// inner width in units of 42mm, the footprint is 20.2mm larger
units_x = 2;  // [1:1:7]
// inner depth in units of 42mm, the footprint is 20.2mm larger
units_y = 2;  // [1:1:7]
// inner height in units of 7mm, a bin's stacking lip needs 3.8mm on top of its own units
units_z = 6;  // [6:1:44]

/* [Options] */
// 6x2mm magnet pockets in the bottom, in each cell's corners
magnet_holes = true;
// horizontal ribs, spread evenly between the two rims (0 = one per 84mm of outer height)
mid_ribs = 0;  // [0:1:10]
// slits for detachable label plates beside the closing stations
label_slits = true;
// one blank label plate for each width that fits the crate
labels = true;

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;

_labels = label_slits && labels;

gridfinity_crate(units_x, units_y, units_z, magnet_holes = magnet_holes, mid_ribs = mid_ribs, label_slits = label_slits, debug_colors = debug_colors, anchor = BOTTOM) {
  if (debug_anchors) show_anchors();
  if (_labels && part == "assembly")
    for (label = get_gridfinity_crate_labels(units_x, units_y)) attach(label[1], "seat") crate_label_plate(label[0], debug_colors = debug_colors);
}
if (_labels && part == "print") gridfinity_crate_labels(units_x, units_y, debug_colors = debug_colors);
