// Gridfinity - Bin Base
// Printable bin base grid.

include <BOSL2/std.scad>
include <../../core/lib/constants.scad>
include <../lib/baseplate.scad>
include <../lib/binbase.scad>

/* [Parameters] */
// x dimensions (in multiples of 42mm)
grid_x = 1;  // [1:1:10]
// y dimensions (in multiples of 42mm)
grid_y = 2;  // [1:1:10]
// 6x2mm magnet pockets in each cell's bottom corners
magnet_holes = false;

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
// simulates placement of the bin base on a baseplate
simulate_placement = false;  // [false,true]

/* [Hidden] */
// Optimized for 0.4mm nozzle 3D printing (allegedly according to Sonnet 4.5's research)
// Preview: Faster but still smooth
// Render: Based on typical 0.4mm nozzle capabilities
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;

color_this(HR_YELLOW)
  binbase(grid_x, grid_y, magnet_holes = magnet_holes) {
    if (debug_anchors) show_anchors();
    // uncomment to see how the binbase sits on a baseplate
    if (simulate_placement) {
      attach(BOTTOM, "binbase") color(HR_BLUE)
        baseplate(grid_x, grid_y, magnet_holes);
    }
  }
