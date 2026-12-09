// Gridfinity example: a 2×1×2 bin with a flat rim
include <../lib/bin.scad>

$fs = 0.4;
$fa = 2;

bin(units_x = 2, units_y = 1, units_z = 2, stacking_lip = false);
