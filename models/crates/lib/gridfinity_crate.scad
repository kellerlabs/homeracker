// HomeRacker - Gridfinity Crate
//
// This file is part of HomeRacker implementation by KellerLab.
// It contains the Gridfinity crate: a crate with a baseplate and magnet pockets built into its bottom.
//
// MIT License
// Copyright (c) 2026 Patrick Pötz
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

include <BOSL2/std.scad>
include <crates.scad>
include <../../gridfinity/lib/baseplate.scad>

KL_GRIDFINITY_CRATE_MAGNET_DEPTH = 2.2;  // 6x2mm magnets and glue
KL_GRIDFINITY_CRATE_MAGNET_FLOOR = 0.6;  // three layers below the magnets
KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH = KL_GRIDFINITY_CRATE_MAGNET_DEPTH + KL_GRIDFINITY_CRATE_MAGNET_FLOOR;
KL_GRIDFINITY_CRATE_CLEARANCE = 0.2;  // between the bins and the cavity, on the full width

// Station centers in grid units from the middle, for 1 to 7 units
KL_GRIDFINITY_CRATE_STATIONS = [[0], [0], [0], [-1, 1], [-1, 1], [-1.5, 1.5], [-2, 0, 2]];
KL_GRIDFINITY_CRATE_UNITS_MAX = len(KL_GRIDFINITY_CRATE_STATIONS);
KL_GRIDFINITY_CRATE_MID_RIB_SPACING = 2 * GRIDFINITY_BASE_UNIT;  // outer height per automatic rib

/**
 * get_gridfinity_crate_units_z_min
 *
 * Parameters:
 *   bottom_strength (number): Thickness of the bottom, 0 for a wall extension.
 *
 * Returns:
 *   The lowest inner height in 7mm units that has room for the closing stations.
 */
function get_gridfinity_crate_units_z_min(bottom_strength = KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) =
  ceil((KL_CRATE_STACK_HEIGHT_MIN - bottom_strength) / KL_GRIDFINITY_HEIGHT_UNIT);

/**
 * 📦 gridfinity_crate
 *
 * BOSL2 attachable with the anchors of crate(). All units are inner measurements.
 * The magnet pockets sit in the bottom below the grid, so bins stand on the bottom and use the full inner height.
 *
 * Parameters:
 *   units_x, units_y (int): Grid units of 42mm, 1 to 7.
 *   units_z (int): Inner height in units of 7mm. Too low values grow with a warning.
 *   magnet_holes (bool, default=true): Pockets for 6x2mm magnets in each cell's corners.
 *   mid_ribs (int, default=0): Horizontal ribs, spread evenly between the two rims. 0 for one per 84mm of outer height.
 *
 * Usage:
 *   gridfinity_crate(3, 2, 6);
 *   gridfinity_crate(2, 2, 6) attach("floor", BOTTOM) bin(2, 2, 3);
 */
module gridfinity_crate(units_x = 2, units_y = 2, units_z = 6, magnet_holes = true, mid_ribs = 0,
  debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  for (units = [units_x, units_y])
    assert(is_int(units) && units >= 1 && units <= KL_GRIDFINITY_CRATE_UNITS_MAX,
      str("gridfinity_crate: units_x and units_y must be integers from 1 to ", KL_GRIDFINITY_CRATE_UNITS_MAX));
  assert(is_int(units_z), "gridfinity_crate: units_z must be an integer");
  _units_z = _crate_limited("units_z", units_z, get_gridfinity_crate_units_z_min(), INF);
  _stack_height = _units_z * KL_GRIDFINITY_HEIGHT_UNIT + KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH;
  _mid_ribs = mid_ribs == 0 ? floor(_stack_height / KL_GRIDFINITY_CRATE_MID_RIB_SPACING) : mid_ribs;
  _cavity = add_scalar(GRIDFINITY_BASE_UNIT * [units_x, units_y], KL_GRIDFINITY_CRATE_CLEARANCE);

  diff("crate_magnets") crate([_cavity.x, _cavity.y, _units_z * KL_GRIDFINITY_HEIGHT_UNIT], bottom_strength = KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH,
    stations_x = GRIDFINITY_BASE_UNIT * KL_GRIDFINITY_CRATE_STATIONS[units_x - 1],
    stations_y = GRIDFINITY_BASE_UNIT * KL_GRIDFINITY_CRATE_STATIONS[units_y - 1],
    mid_ribs = _mid_ribs, debug_colors = debug_colors, anchor = anchor, spin = spin, orient = orient) {
    attach("floor", BOTTOM) color(debug_colors ? HR_WHITE : KL_CRATE_PRIMARY_COLOR) _gridfinity_crate_grid(units_x, units_y, _cavity);
    if (magnet_holes)
      attach("floor", TOP, inside = true, overlap = HR_EPSILON) tag("crate_magnets")
        color(debug_colors ? HR_RED : KL_CRATE_PRIMARY_COLOR) _gridfinity_crate_magnets(units_x, units_y);
    children();
  }
}

// The baseplate's grid, reaching into the crate's walls
module _gridfinity_crate_grid(units_x, units_y, cavity, anchor = CENTER, spin = 0, orient = UP) {
  _into_wall = KL_CRATE_WALL_STRENGTH / 2;
  _height = BP_BOTTOM_LIP_HEIGHT + BP_MID_PART_HEIGHT + BP_TOP_PART_HEIGHT - KL_GRIDFINITY_TOP_EDGE_TRIM;
  _outline = add_scalar(cavity, 2 * _into_wall);
  attachable(anchor, spin, orient, size = [_outline.x, _outline.y, _height]) {
    difference() {
      kl_rounded_stack([[_outline, KL_CRATE_CORNER_RADIUS + _into_wall, -_height / 2], [_outline, KL_CRATE_CORNER_RADIUS + _into_wall, _height / 2]]);
      down(_height / 2) grid_copies(n = [units_x, units_y], spacing = GRIDFINITY_BASE_UNIT) baseplate_cutout();
    }
    children();
  }
}

// Magnet pockets at the bin base's magnet positions
module _gridfinity_crate_magnets(units_x, units_y, anchor = CENTER, spin = 0, orient = UP) {
  _height = KL_GRIDFINITY_CRATE_MAGNET_DEPTH + HR_EPSILON;
  attachable(anchor, spin, orient, size = [GRIDFINITY_BASE_UNIT * units_x, GRIDFINITY_BASE_UNIT * units_y, _height]) {
    grid_copies(n = [units_x, units_y], spacing = GRIDFINITY_BASE_UNIT)
      grid_copies(n = 2, spacing = KL_GRIDFINITY_MAGNET_HOLE_SPACING)
        cylinder(d = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER, h = _height, center = true);
    children();
  }
}
