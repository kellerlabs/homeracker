// HomeRacker - Crates Fit Test
//
// Renders two joined crates with one connector of each kind. check_fit.py sets the parameters below to measure how
// much the parts overlap in every position a connector passes through.

include <../lib/connectors.scad>
include <../lib/gridfinity_crate.scad>
include <../../gridfinity/lib/bin.scad>

/* [Fit] */
// which parts to intersect
clash = "none";  // [none, crates, latch, latch_lower, splice, pin, pin_splice, bin, bin_stacked, bin_lip, gridfinity_crates, magnets, attached, lid_crate, lid_bin, lid_bin_no_lip, extension, extension_bin, label, label_pin, bumper, bottom]
// connector position in mm, away from the crate and up
out = 0;
lift = 0;
// label position in mm along the wall
side = 0;
// connector rotation around its bar in degrees
turn = 0;

// inner height and horizontal ribs of both crates
height_inner = 60;
mid_ribs = 0;
// the upper crate is a lid
lid = false;

// widest label plate on a wall extension: units of width and height, field from the left and row
label_units = [2, 6];
label_field = 0;
label_row = 0;
// only the part of the plate above its springy foot
label_wide_part = false;
// how far the lock pin is pulled out over the label
pin_out = 0;

/* [Hidden] */
// grip of the lock pin over the label
label_pin_grip = LP_GRIP_NO_GRIP;
// how much smaller than the crate's rim the bumper is
bumper_grip = KL_CRATE_BUMPER_GRIP;

// the label is flat where it meets the crate, so coarse curves are enough
$fn = clash == "label" || clash == "label_pin" ? 32 : 100;

size_inner = [42, 42, height_inner];
stack_height = size_inner.z + KL_CRATE_BOTTOM_STRENGTH;

// Gridfinity crate, with a bin that uses its full height
units = [2, 1, 6];

module lower_crate() crate(size_inner, mid_ribs = mid_ribs) children();

module upper_crate() up(stack_height) {
  if (lid) down((stack_height + KL_CRATE_SINK + KL_CRATE_LIP_HEIGHT) / 2) crate_lid(size_inner, anchor = BOTTOM);
  else crate(size_inner, mid_ribs = mid_ribs);
}

// moves a connector that sits at the upper crate's front station
module at_station() {
  up(stack_height + KL_CRATE_SINK - (stack_height + KL_CRATE_SINK + KL_CRATE_LIP_HEIGHT) / 2) fwd(size_inner.y / 2)
    move([side, -out, lift]) move([0, -KL_CRATE_CRADLE_BAR_DISTANCE, KL_CRATE_CRADLE_BAR_Z]) xrot(-turn)
      move([0, KL_CRATE_CRADLE_BAR_DISTANCE, -KL_CRATE_CRADLE_BAR_Z]) children();
}

module lock_pin(grip_type = LP_GRIP_STANDARD) {
  move([0, -KL_CRATE_STATION_PIN_DISTANCE, KL_CRATE_STATION_PIN_Z]) xrot(90) zrot(-90) lockpin(grip_type = grip_type);
}

module gridfinity_crate_below() gridfinity_crate(units.x, units.y, units.z, anchor = BOTTOM) children();

module full_bin(stacking_lip) up(KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH + lift) bin(units.x, units.y, units.z, stacking_lip = stacking_lip, anchor = BOTTOM);

// all magnets of a Gridfinity crate that stands at z = 0
module magnets() up(KL_GRIDFINITY_CRATE_MAGNET_FLOOR) grid_copies(n = [units.x, units.y], spacing = GRIDFINITY_BASE_UNIT)
  grid_copies(n = 2, spacing = KL_GRIDFINITY_MAGNET_HOLE_SPACING) cylinder(d = 6, h = 2);

// a wall extension's label plate in its holder, moved by out and lift
module extension_label() {
  _fields = get_crate_label_fields(_gridfinity_crate_stations(label_units.x), label_units.x * GRIDFINITY_BASE_UNIT + KL_GRIDFINITY_CRATE_CLEARANCE);
  _slope_z = KL_CRATE_SINK + (label_row == 0 ? KL_CRATE_RIM_STRENGTH : _KL_CRATE_RIM_CENTER + label_units.y * KL_GRIDFINITY_HEIGHT_UNIT / 2 + KL_CRATE_RIM_STRENGTH / 2);
  move([_fields[label_field][0] + side, -(GRIDFINITY_BASE_UNIT + KL_GRIDFINITY_CRATE_CLEARANCE) / 2 - KL_CRATE_WALL_STRENGTH - out, _slope_z + KL_CRATE_LABEL_Z + lift])
    crate_label_plate(_fields[label_field][1], anchor = BACK + BOTTOM);
}

if (clash == "bumper") intersection() {
  gridfinity_crate_bumper(units.x, units.y, shrinkage = 0, grip = bumper_grip, anchor = "seat", orient = UP);
  up(lift) gridfinity_crate_below();
} else if (clash == "bottom") intersection() {
  // the cells of the grid lowered towards the grooves in the underside
  up(KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH + lift) grid_copies(n = [units.x, units.y], spacing = GRIDFINITY_BASE_UNIT) baseplate_cutout();
  down(HR_EPSILON) _gridfinity_crate_lip_grooves(units.x, units.y, anchor = BOTTOM);
} else if (clash == "label") intersection() {
  gridfinity_crate_extension(label_units.x, 1, label_units.y, anchor = BOTTOM);
  extension_label();
  if (label_wide_part) up(_KL_CRATE_BOTTOM_RIM_TOP + KL_CRATE_LABEL_Z + KL_CRATE_LABEL_SLOPE + lift) cuboid(1000, anchor = BOTTOM);
} else if (clash == "label_pin") intersection() {
  move([-pin_out, -(GRIDFINITY_BASE_UNIT + KL_GRIDFINITY_CRATE_CLEARANCE) / 2, KL_CRATE_SINK + label_units.y * KL_GRIDFINITY_HEIGHT_UNIT]) lock_pin(label_pin_grip);
  extension_label();
} else if (clash == "bin") intersection() {
  gridfinity_crate_below();
  full_bin(true);
} else if (clash == "bin_stacked" || clash == "bin_lip" || clash == "gridfinity_crates") intersection() {
  up(units.z * KL_GRIDFINITY_HEIGHT_UNIT + KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) gridfinity_crate_below();
  if (clash == "gridfinity_crates") gridfinity_crate_below();
  else full_bin(clash == "bin_lip");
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
  magnets();
} else if (clash == "attached") intersection() {
  // the cutouts in the underside of a crate that is attached to another one
  gridfinity_crate_below() attach("stack", BOTTOM) gridfinity_crate(units.x, units.y, units.z);
  union() {
    full_bin(true);
    up(units.z * KL_GRIDFINITY_HEIGHT_UNIT + KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) magnets();
  }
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
