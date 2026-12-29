// HomeRacker - Gridfinity Crate Wall Extension
// Walls that go on top of a Gridfinity crate and add whole height units.

include <../lib/gridfinity_crate.scad>

/* [View] */
// what to show: the labels on the extension, or extension and labels laid out for printing. Switch to print before you export.
part = "assembly";  // [assembly, print]

/* [Cavity] */
// inner width of the crate in units of 42mm
units_x = 2;  // [1:1:7]
// inner depth of the crate in units of 42mm
units_y = 2;  // [1:1:7]
// height to add in units of 7mm, combine extensions for other heights
units_z = 6;  // [6, 12, 24]

/* [Options] */
// horizontal ribs, spread evenly between the two rims (0 = one per 84mm of outer height)
mid_ribs = 0;  // [0:1:10]
// slits for detachable label plates beside the closing stations
label_slits = true;
// one blank label plate for each width that fits the extension
labels = true;

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;

gridfinity_crate_extension(units_x, units_y, units_z, mid_ribs = mid_ribs, label_slits = label_slits, debug_colors = debug_colors, anchor = BOTTOM) {
  if (debug_anchors) show_anchors();
  if (labels) gridfinity_crate_label_set(units_x, units_y, assembled = part == "assembly", debug_colors = debug_colors);
}
