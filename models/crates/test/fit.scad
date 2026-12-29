// HomeRacker - Crates Fit Test
//
// Renders two joined crates with one connector of each kind. check_fit.py sets the parameters below to measure how
// much the parts overlap in every position a connector passes through.

include <../lib/connectors.scad>
include <../lib/gridfinity_crate.scad>
include <../../gridfinity/lib/bin.scad>

$fn = 100;

// which parts to intersect
clash = "none";  // [none, crates, latch, latch_lower, splice, pin, pin_splice, bin, bin_stacked, bin_lip, magnets, lid_crate, lid_bin, lid_bin_no_lip, extension, extension_bin]
// connector position in mm, away from the crate and up
out = 0;
lift = 0;
// connector rotation around its bar in degrees
turn = 0;

// inner height and horizontal ribs of both crates
height_inner = 60;
mid_ribs = 0;
// the upper crate is a lid
lid = false;

size_inner = [42, 42, height_inner];
stack_height = size_inner.z + KL_CRATE_BOTTOM_STRENGTH;

module lower_crate() crate(size_inner, mid_ribs = mid_ribs) children();

module upper_crate() up(stack_height) {
  if (lid) down((stack_height + KL_CRATE_SINK + KL_CRATE_LIP_HEIGHT) / 2) crate_lid(size_inner, anchor = BOTTOM);
  else crate(size_inner, mid_ribs = mid_ribs);
}

// moves a connector that sits at the upper crate's front station
module at_station() {
  up(stack_height + KL_CRATE_SINK - (stack_height + KL_CRATE_SINK + KL_CRATE_LIP_HEIGHT) / 2) fwd(size_inner.y / 2)
    move([0, -out, lift]) move([0, -KL_CRATE_CRADLE_BAR_DISTANCE, KL_CRATE_CRADLE_BAR_Z]) xrot(-turn)
      move([0, KL_CRATE_CRADLE_BAR_DISTANCE, -KL_CRATE_CRADLE_BAR_Z]) children();
}

module lock_pin(grip_type = LP_GRIP_STANDARD) {
  move([0, -KL_CRATE_STATION_PIN_DISTANCE, KL_CRATE_STATION_PIN_Z]) xrot(90) zrot(-90) lockpin(grip_type = grip_type);
}

// Gridfinity crate, with a bin that uses its full height
units = [2, 1, 6];

module gridfinity_crate_below() gridfinity_crate(units.x, units.y, units.z, anchor = BOTTOM) children();

module full_bin(stacking_lip) up(KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) bin(units.x, units.y, units.z, stacking_lip = stacking_lip, anchor = BOTTOM);

if (clash == "bin") intersection() {
  gridfinity_crate_below();
  full_bin(true);
} else if (clash == "bin_stacked" || clash == "bin_lip") intersection() {
  up(units.z * KL_GRIDFINITY_HEIGHT_UNIT + KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) gridfinity_crate_below();
  full_bin(clash == "bin_lip");
} else if (clash == "lid_crate" || clash == "lid_bin" || clash == "lid_bin_no_lip") intersection() {
  up(units.z * KL_GRIDFINITY_HEIGHT_UNIT + KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) gridfinity_crate_lid(units.x, units.y, anchor = BOTTOM);
  if (clash == "lid_crate") gridfinity_crate_below();
  else full_bin(clash == "lid_bin");
} else if (clash == "extension" || clash == "extension_bin") intersection() {
  up(units.z * KL_GRIDFINITY_HEIGHT_UNIT + KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) gridfinity_crate_extension(units.x, units.y, 6, anchor = BOTTOM)
    attach("stack", BOTTOM) gridfinity_crate_lid(units.x, units.y);
  if (clash == "extension") gridfinity_crate_below();
  else up(KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) bin(units.x, units.y, units.z + 6, anchor = BOTTOM);
} else if (clash == "magnets") intersection() {
  gridfinity_crate_below();
  up(KL_GRIDFINITY_CRATE_MAGNET_FLOOR) grid_copies(n = [units.x, units.y], spacing = GRIDFINITY_BASE_UNIT)
    grid_copies(n = 2, spacing = KL_GRIDFINITY_MAGNET_HOLE_SPACING) cylinder(d = 6, h = 2);
} else if (clash == "none") {
  lower_crate() {
    attach("stack", BOTTOM) crate(size_inner, mid_ribs = mid_ribs) {
      attach("station_front_0", "station") crate_latch();
      attach("station_back_0", "station") crate_splice_bar();
    }
  }
} else intersection() {
  if (clash == "crates") upper_crate();
  else at_station() {
    if (clash == "latch" || clash == "latch_lower") crate_latch(anchor = "station", orient = UP);
    if (clash == "splice") crate_splice_bar(anchor = "station", orient = UP);
    if (clash == "pin") lock_pin();
    if (clash == "pin_splice") lock_pin(LP_GRIP_NO_GRIP);
  }
  if (clash == "crates" || clash == "latch_lower") lower_crate();
  else if (clash == "latch") upper_crate();
  else if (clash == "pin_splice") at_station() crate_splice_bar(anchor = "station", orient = UP);
  else union() {
    lower_crate();
    upper_crate();
  }
}
