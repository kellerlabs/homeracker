// Gridfinity example: a 3×3 magnet baseplate with a 2×2 magnet bin at the back left and its label
include <../lib/baseplate.scad>
include <../lib/bin.scad>
include <../lib/label.scad>

$fs = 0.4;
$fa = 2;

color_this(HR_CHARCOAL) baseplate(units_x = 3, units_y = 3, magnet_holes = true)
  attach("binbase", BOTTOM) left(GRIDFINITY_BASE_UNIT / 2) back(GRIDFINITY_BASE_UNIT / 2)
    bin(units_x = 2, units_y = 2, units_z = 3, label = "detachable", magnet_holes = true)
      position("label_0") label_plate(units = 2, text = "detachable", anchor = "seat");
