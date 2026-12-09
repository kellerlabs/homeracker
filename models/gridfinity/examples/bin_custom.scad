// Gridfinity example: a custom bin from bin_wall() and stacking_lip()
include <../lib/bin.scad>

$fs = 0.4;
$fa = 2;

color_this(HR_YELLOW) bin_wall(units_x = 2, units_y = 1, height = 10)
  attach(TOP, BOTTOM, overlap = stacking_lip_support_height()) color_this(HR_YELLOW) stacking_lip(units_x = 2, units_y = 1);
