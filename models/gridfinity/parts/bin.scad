// Gridfinity - Bin
// Printable bin with optional stacking lip, scoop, top magnets and labels.

include <BOSL2/std.scad>
include <../../core/lib/constants.scad>
include <../lib/label.scad>

/* [Parameters] */
// What to show: the label seated in the bin, bin and label laid out for printing, or a quick print of the label with a 4mm slice of the bin around its pin holes
part = "assembly";  // [assembly, print, label_fit_test]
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

/* [Label] */
// back wall label: a detachable label printed face down in front of the bin, or a fixed shelf for stickers or tape. Top magnets turn a fixed label detachable
label = "detachable";  // [none, fixed, detachable]
// label width in grid units, limited to grid_x, so the maximum fills the bin width
label_units = 10;  // [1:1:10]
// change of the label pins' width, print part = label_fit_test first: +0.05 when the label sits loose, -0.05 when it doesn't fit
label_pin_adjust = 0;  // [-0.3:0.05:0.15]
// optional text inlaid into the label face, the slicer offers more fonts and options
label_text = "";

/* [Magnets] */
// 6x2mm magnet pockets in each cell's bottom corners
magnet_holes = true;
// magnet pockets just below the wall top, so bins and lids stacked on top hold magnetically
top_magnets = "none";  // [none, back, front_back, sides, corners, perimeter]
// keeps the front top magnets when the scoop is on
enforce_on_scoop = false;

/* [Advanced] */
// wall thickness
wall_thickness = 1.2;  // [1.2:1.2mm (default), 0.95:0.95mm (gridfinity-rebuilt)]
// rim on top that receives a stacked bin's base
stacking_lip = true;

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;
// gap between parts on a print plate
plate_gap = 5;  // in mm
// label fit test: slice height below the label, and its depth from the back outline, enough for a label with top magnets
fit_test_height = 4;  // in mm
fit_test_depth = 30;  // in mm

_label_seats = bin_has_label_seats(grid_z, label, top_magnets);
_label_magnets = bin_top_magnet_walls(top_magnets)[0];
_label_units = min(label_units, grid_x);
assert(part != "label_fit_test" || _label_seats, "label_fit_test needs a detachable label and grid_z >= 2");

module bin_part(anchor = CENTER) {
  bin(
    grid_x, grid_y, grid_z, wall_thickness = wall_thickness, stacking_lip = stacking_lip, magnet_holes = magnet_holes, scoop = scoop, scoop_radius = scoop_radius,
    label = label, top_magnets = top_magnets, enforce_on_scoop = enforce_on_scoop, debug_colors = debug_colors, anchor = anchor
  ) children();
}

if (part == "label_fit_test") {
  // the bin from fit_test_height below the label up to the wall top, standing on the print bed
  up(KL_GRIDFINITY_LABEL_THICKNESS + fit_test_height) intersect() bin_part(anchor = "label_0")
    tag("intersect") position("label_0") back(KL_GRIDFINITY_STACKING_LIP_DEPTH + KL_TOLERANCE + HR_EPSILON) down(KL_GRIDFINITY_LABEL_THICKNESS + fit_test_height)
      cuboid([bin_outline(grid_x, 1).x * 2, fit_test_depth, KL_GRIDFINITY_LABEL_THICKNESS + fit_test_height + KL_TOLERANCE + KL_GRIDFINITY_STACKING_CLEARANCE], anchor = BACK + BOTTOM);
  fwd(fit_test_depth + plate_gap) label_plate(_label_units, label_text, _label_magnets, label_pin_adjust, debug_colors = debug_colors, orient = DOWN, anchor = TOP + BACK);
} else
  bin_part() {
    if (debug_anchors) show_anchors();
    if (_label_seats) {
      if (part == "assembly")
        position("label_0") label_plate(_label_units, label_text, _label_magnets, label_pin_adjust, debug_colors = debug_colors, anchor = "seat");
      else
        position(FRONT + BOTTOM) fwd(plate_gap)
          label_plate(_label_units, label_text, _label_magnets, label_pin_adjust, debug_colors = debug_colors, orient = DOWN, anchor = TOP + BACK);
    }
  }
