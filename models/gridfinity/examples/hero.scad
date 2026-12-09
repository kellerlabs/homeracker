// Gridfinity example: a 3×2 magnet baseplate with a 1×2 bin and its label
include <../lib/baseplate.scad>
include <../lib/bin.scad>
include <../lib/label.scad>

$fs = 0.4;
$fa = 2;

color_this(HR_CHARCOAL) baseplate(units_x = 3, units_y = 2, magnet_holes = true)
  attach("binbase", BOTTOM) bin(units_x = 1, units_y = 2, units_z = 3, label = "detachable", magnet_holes = true)
    position("label_0") label_plate(units = 1, text = "M3", anchor = "seat");
