// Crates example: two Gridfinity crates on a bumper, joined with latches, with label plates and a bin
include <../lib/connectors.scad>
include <../lib/gridfinity_crate.scad>
include <../../gridfinity/lib/bin.scad>

$fs = 0.4;
$fa = 2;

gridfinity_crate_bumper(2, 2, shrinkage = 0) attach("seat", BOTTOM) gridfinity_crate(2, 2, 6) {
  gridfinity_crate_label_set(2, 2);
  attach("stack", BOTTOM) gridfinity_crate(2, 2, 6) {
    gridfinity_crate_label_set(2, 2);
    attach("floor", BOTTOM) back(GRIDFINITY_BASE_UNIT / 2) bin(2, 1, 6);
    for (side = ["front", "right"]) attach(str("station_", side, "_0"), "station") crate_latch();
  }
}
