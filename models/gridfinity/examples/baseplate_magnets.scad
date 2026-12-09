// Gridfinity example: a 3×2 baseplate with magnet pockets and push-out holes
include <../lib/baseplate.scad>

$fs = 0.4;
$fa = 2;

color_this(HR_YELLOW) baseplate(units_x = 3, units_y = 2, magnet_holes = true, magnet_pushout_holes = true);
