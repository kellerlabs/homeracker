// Gridfinity example: a 1×1×4 bin with a scoop, rendered from behind
include <../lib/bin.scad>

$fs = 0.4;
$fa = 2;

bin(units_x = 1, units_y = 1, units_z = 4, scoop = true);
