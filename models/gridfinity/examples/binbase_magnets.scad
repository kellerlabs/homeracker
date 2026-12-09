// Gridfinity example: a 1×2 bin base with magnet pockets, rendered from below
include <../lib/binbase.scad>

$fs = 0.4;
$fa = 2;

color_this(HR_YELLOW) binbase(units_x = 1, units_y = 2, magnet_holes = true);
