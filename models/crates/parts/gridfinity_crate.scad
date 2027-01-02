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
// inner height in units of 7mm, the same as the tallest bin inside
units_z = 6;  // [6:1:44]

/* [Options] */
// 6x2mm magnet pockets in the bottom, in each cell's corners
magnet_holes = true;
// size in grid units, engraved into the underside of the front left cell
size_mark = true;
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

gridfinity_crate(units_x, units_y, units_z, magnet_holes = magnet_holes, mid_ribs = mid_ribs, label_slits = label_slits, size_mark = size_mark, debug_colors = debug_colors, anchor = BOTTOM) {
  if (debug_anchors) show_anchors();
  if (labels) gridfinity_crate_label_set(units_x, units_y, assembled = part == "assembly", debug_colors = debug_colors);
}
