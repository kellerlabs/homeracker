// Gridfinity - Bin
// Printable bin with optional stacking lip, scoop, top magnets and labels.

include <BOSL2/std.scad>
include <../../core/lib/constants.scad>
include <../lib/label.scad>

/* [Parameters] */
// What to show: the label seated in the bin, or bin and label laid out for printing
part = "assembly";  // [assembly, print]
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
// plain shelf along the back wall for stickers or tape, with top magnets it takes detachable labels instead
label_shelf = false;
// back top magnet islands that hold a detachable label, printed face down in front of the bin
label_detachable = false;
// label width in grid units, limited to grid_x, so the maximum fills the bin width
label_units = 10;  // [1:1:10]
// optional text inlaid into the label face, the slicer offers more fonts and options
label_text = "";

/* [Magnets] */
// 6x2mm magnet pockets in each cell's bottom corners
magnet_holes = true;
// magnet pockets flush with the wall top, so bins and lids stacked on top hold magnetically
top_magnets = "none";  // [none, back, perimeter]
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

bin(
  grid_x, grid_y, grid_z, wall_thickness = wall_thickness, stacking_lip = stacking_lip, magnet_holes = magnet_holes, scoop = scoop, scoop_radius = scoop_radius,
  label_shelf = label_shelf, label_detachable = label_detachable, top_magnets = top_magnets, enforce_on_scoop = enforce_on_scoop, debug_colors = debug_colors
) {
  if (debug_anchors) show_anchors();
  if (grid_z >= 2 && (label_detachable || (label_shelf && top_magnets != "none"))) {
    if (part == "assembly")
      position("label_0") label_plate(min(label_units, grid_x), label_text, debug_colors = debug_colors, anchor = "seat");
    else
      position(FRONT + BOTTOM) fwd(plate_gap)
        label_plate(min(label_units, grid_x), label_text, debug_colors = debug_colors, orient = DOWN, anchor = TOP + BACK);
  }
}
