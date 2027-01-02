// HomeRacker - Crates Test
//
// Asserts the station, rib and label limits, then renders the smallest crate, a crate without stations, one with mid ribs and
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

// the size mark stays on the flat part of a cell's underside and between the magnets, for every size
assert([for (units_z = [3, 17]) get_gridfinity_crate_size_mark(6, 7, units_z)] == ["6x7x6", "6x7x17"], "size mark");
for (units_x = [1:7], units_y = [1:7], units_z = [6:44])
  let(
    _mark = get_gridfinity_crate_size_mark(units_x, units_y, units_z),
    _text = textmetrics(_mark, size = KL_GRIDFINITY_CRATE_SIZE_MARK_TEXT_SIZE, font = KL_FONT_BODY).size
  )
    assert(_text.x <= BB_BOTTOM_LIP_SIDE_LENGTH - 2
      && _text.y <= KL_GRIDFINITY_MAGNET_HOLE_SPACING - KL_GRIDFINITY_MAGNET_HOLE_DIAMETER - 2, str(_mark, " fits its cell"));
assert(KL_GRIDFINITY_CRATE_SIZE_MARK_DEPTH <= KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH / 2, "material above the size mark");

// labels sit in the middle of each field, sides of one unit have no space
function label_fields(units) = get_crate_label_fields(_gridfinity_crate_stations(units), units * GRIDFINITY_BASE_UNIT + KL_GRIDFINITY_CRATE_CLEARANCE);

assert(label_fields(1) == [], "no label on one unit");
assert([for (units = [2:7]) len(label_fields(units))] == [2, 2, 3, 3, 3, 4], "labels per side");
assert(approx(label_fields(6)[1], [0, 106.6]), "label between two stations");
assert(approx(get_crate_label_fields([-30], 108.2), [[14.8, 70.2]]), "label beside a station off the middle");
assert(approx(get_crate_label_fields([], 68.2), [[0, 59.8]]), "label on a side without stations");

// long text gets smaller, short text keeps its size
assert(get_crate_label_text_size("M3", 5, KL_FONT_HEADING, 28.2) == 5, "short text");
assert(let(size = get_crate_label_text_size("M3 x 10 countersunk", 5, KL_FONT_HEADING, 28.2)) textmetrics("M3 x 10 countersunk", size = size, font = KL_FONT_HEADING).size.x < 25.5, "long text fits");

// values out of range move to the closest one that works
assert([for (value = [10, 25, 50]) _crate_limited("test value", value, 19, 40)] == [19, 25, 40], "limited values");

// one label for each kind of field
function label_widths(units_x, units_y) = [for (label = get_gridfinity_crate_labels(units_x, units_y)) label[0]];

assert(get_gridfinity_crate_labels(1, 1) == [], "no label on the smallest crate");
assert(approx(label_widths(2, 6), [106.6, 49.2, 28.2]), "three kinds of fields");
assert([for (label = get_gridfinity_crate_labels(2, 6)) label[1]] == ["label_right_1_0", "label_right_0_0", "label_front_0_0"], "one field of each kind");
for (units_x = [1:7], units_y = [1:7]) {
  _widths = label_widths(units_x, units_y);
  assert(sum(concat(_widths, [0])) + 5 * len(_widths) <= max(units_x, units_y) * GRIDFINITY_BASE_UNIT + 20, "labels fit beside the longer side");
}

// plates sit upright in their slits, on every side and in every row
left(200) gridfinity_crate(2, 2, 12)
  for (side = ["front", "right", "back", "left"], i = [0, 1], row = [0, 1])
    attach(str("label_", side, "_", i, "_", row), "seat") crate_label_plate()
      assert(apply($transform, UP).z - apply($transform, CENTER).z > 0.99, str("label is upright: ", side));

// a stacked crate adds its cavity and its bottom
crate([42, 42, 60], bottom_strength = 3) {
  $lower = parent();
  attach("stack", BOTTOM) crate([42, 42, 60])
    assert(abs(desc_dist($lower, BOTTOM, parent(), BOTTOM) - 63) < 1e-6, "stack height");
}

// a list places the stations
right(1200) crate([126, 84, 60], stations_x = [-40, 40], stations_y = [])
  assert(approx(desc_dist(parent(), "station_front_0", parent(), "station_front_1"), 80), "stations from a list");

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
  right(200) gridfinity_crate(3, 2, 6, magnet_holes = false, size_mark = false);
  right(450) gridfinity_crate(3, 1, 24)
    attach("stack", BOTTOM) gridfinity_crate_lid(3, 1, magnet_holes = true)
      attach("station_front_0", "station") crate_latch();
  right(650) crate_lid([84, 42]);
  right(950) crate_bumper([42, 84], shrinkage = 0) {
    $bumper = parent();
    attach("seat", BOTTOM) crate([42, 84, 60])
      assert(abs(desc_dist($bumper, BOTTOM, parent(), BOTTOM) - KL_CRATE_BUMPER_FLOOR_STRENGTH) < 1e-6, "crate stands on the bumper's floor");
  }
  right(800) gridfinity_crate(1, 1, 6) {
    $crate = parent();
    attach("stack", BOTTOM) gridfinity_crate_extension(1, 1, 12)
      assert(abs(desc_dist($crate, "floor", parent(), "stack") - 18 * KL_GRIDFINITY_HEIGHT_UNIT) < 1e-6, "extension adds whole units");
  }
}
