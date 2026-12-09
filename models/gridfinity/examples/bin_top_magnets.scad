// Gridfinity example: a 2×2×3 bin with top magnets on every wall
include <../lib/bin.scad>

$fs = 0.4;
$fa = 2;

bin(units_x = 2, units_y = 2, units_z = 3, top_magnets = "perimeter");
