// Gridfinity example: a bin base with a flat top plate
include <../lib/binbase.scad>

$fs = 0.4;
$fa = 2;

color_this(HR_YELLOW) binbase_with_topplate(units_x = 2, units_y = 2, topplate_thickness = 2);
