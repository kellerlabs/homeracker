// HomeRacker - Crate Latch
// TPU latch for transport. Print it as it lies: TPU 95A, 3 walls, 100% rectilinear infill.

include <../lib/connectors.scad>

/* [Debug Parameters] */
debug_colors = false;  // [false,true]

/* [Hidden] */
$fn = 100;

crate_latch(debug_colors = debug_colors, anchor = FRONT, orient = FRONT);
