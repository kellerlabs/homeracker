// Gridfinity example: a 2-unit detachable label on a 3-unit bin
include <../lib/bin.scad>
include <../lib/label.scad>

$fs = 0.4;
$fa = 2;

bin(units_x = 3, units_y = 1, units_z = 3, label = "detachable")
  position("label_0") label_plate(units = 2, text = "M3 Screws", anchor = "seat");
