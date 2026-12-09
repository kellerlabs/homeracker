// Gridfinity example: a 2×1×3 bin with a fixed label shelf
include <../lib/bin.scad>

$fs = 0.4;
$fa = 2;

bin(units_x = 2, units_y = 1, units_z = 3, label = "fixed");
