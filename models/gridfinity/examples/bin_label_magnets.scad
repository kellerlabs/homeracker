// Gridfinity example: the same label on back top magnets
include <../lib/bin.scad>
include <../lib/label.scad>

$fs = 0.4;
$fa = 2;

bin(units_x = 3, units_y = 1, units_z = 3, label = "detachable", top_magnets = "back")
  position("label_0") label_plate(units = 2, text = "M3 Screws", magnets = true, anchor = "seat");
