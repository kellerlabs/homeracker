// HomeRacker - Crates Test
//
// Asserts the station and rib limits, then renders the smallest crate, a crate without stations, one with mid ribs and
// a large one.

include <../lib/connectors.scad>
include <../lib/gridfinity_crate.scad>

$fn = 16;

// one station per 39mm, none where the ribs don't fit between the corners
assert(get_crate_stations_max(27) == 0, "too short for a station");
assert(get_crate_stations_max(28) == 1, "one station fits between the corners");
assert(get_crate_stations_max(77) == 1, "a second station needs 78mm");
assert(get_crate_stations_max(84) == 2, "84mm holds two");
assert(get_crate_stations_max(210) == 5, "210mm holds five");

assert(get_crate_mid_ribs_max(42) == 0, "no space for a mid rib in the lowest crate");
assert(get_crate_mid_ribs_max(74) == 0 && get_crate_mid_ribs_max(75) == 1, "first mid rib");

// an automatic mid rib of a Gridfinity crate always fits
for (stack_height = [84:7:350])
  assert(floor(stack_height / KL_GRIDFINITY_CRATE_MID_RIB_SPACING) <= get_crate_mid_ribs_max(stack_height), str("automatic mid ribs at ", stack_height));

// lowest Gridfinity crate and wall extension
assert(get_gridfinity_crate_units_z_min() == 6, "lowest Gridfinity crate");
assert(get_gridfinity_crate_units_z_min(0) == 6, "lowest wall extension");

// stations keep the lock pins reachable and fit between the corners on every Gridfinity size
for (units = [1:KL_GRIDFINITY_CRATE_UNITS_MAX])
  let(_positions = GRIDFINITY_BASE_UNIT * KL_GRIDFINITY_CRATE_STATIONS[units - 1])
    assert(_positions == reverse(-_positions)
      && (len(_positions) == 1 || min(deltas(_positions)) >= KL_CRATE_STATION_SPACING_MIN)
      && max(_positions) + KL_CRATE_STATION_WIDTH / 2 <= units * GRIDFINITY_BASE_UNIT / 2 - KL_CRATE_CORNER_RADIUS,
      str("stations of ", units, " units"));

// a stacked crate adds its cavity and its bottom
crate([42, 42, 60], bottom_strength = 3) {
  $lower = parent();
  attach("stack", BOTTOM) crate([42, 42, 60])
    assert(abs(desc_dist($lower, BOTTOM, parent(), BOTTOM) - 63) < 1e-6, "stack height");
}

// connectors hang upright on every side
back(100) crate([42, 42, 60])
  for (side = ["front", "right", "back", "left"])
    attach(str("station_", side, "_0"), "station") crate_latch()
      assert(apply($transform, UP).z - apply($transform, CENTER).z > 0.99, str("latch is upright: ", side));

right(100) crate([28, 60, 40]);
right(200) crate([42, 42, 40], stations_x = [], stations_y = []);
back(200) crate([84, 126, 126], stations_x = 1, mid_ribs = 2);
back(500) crate([210, 210, 84], bottom_strength = 6);
right(100) back(100) crate_latch();
right(130) back(100) crate_splice_bar();

back(700) {
  gridfinity_crate(1, 1, 6);
  right(200) gridfinity_crate(3, 2, 6, magnet_holes = false);
  right(450) gridfinity_crate(3, 1, 24)
    attach("stack", BOTTOM) gridfinity_crate_lid(3, 1, magnet_holes = true)
      attach("station_front_0", "station") crate_latch();
  right(650) crate_lid([84, 42]);
  right(800) gridfinity_crate(1, 1, 6) {
    $crate = parent();
    attach("stack", BOTTOM) gridfinity_crate_extension(1, 1, 12)
      assert(abs(desc_dist($crate, "floor", parent(), "stack") - 18 * KL_GRIDFINITY_HEIGHT_UNIT) < 1e-6, "extension adds whole units");
  }
}
