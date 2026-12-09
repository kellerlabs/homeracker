// Gridfinity example: a bin base docked onto a magnet baseplate
include <../lib/baseplate.scad>
include <../lib/binbase.scad>

$fs = 0.4;
$fa = 2;

color_this(HR_CHARCOAL) baseplate(units_x = 2, units_y = 2, magnet_holes = true)
  attach("binbase", BOTTOM) color_this(HR_YELLOW) binbase(units_x = 2, units_y = 2, magnet_holes = true);
