// HomeRacker - Crate Splice Bar
// Rigid connector for joints that stay closed, held by a HomeRacker lock pin.

include <../lib/connectors.scad>

/* [Debug Parameters] */
debug_colors = false;  // [false,true]

/* [Hidden] */
$fn = 100;

crate_splice_bar(debug_colors = debug_colors, anchor = BACK, orient = BACK);
