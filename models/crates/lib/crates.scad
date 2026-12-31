// HomeRacker - Crates Library
//
// This file is part of HomeRacker implementation by KellerLab.
// It contains the crate: a thin-walled box with rims that stack and closing stations for latches and splice bars.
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
include <station.scad>
include <label.scad>
include <../../core/lib/constants.scad>
include <../../essentials/lib/kl_rounded_stack.scad>

KL_CRATE_PRIMARY_COLOR = HR_CHARCOAL;  // walls and bottom
KL_CRATE_SECONDARY_COLOR = HR_YELLOW;  // rims, ribs and closing stations

KL_CRATE_BOTTOM_STRENGTH = 2;
KL_CRATE_LIP_HEIGHT = 1.4;  // the top rim ends this far above the seam
KL_CRATE_RIM_STRENGTH = 2;  // flat part between the rims' 45 degree slopes
KL_CRATE_RIM_SEAT = 1.6;    // height above the seam where the seat for the crate above would reach full depth
KL_CRATE_LID_HEIGHT = KL_CRATE_SINK + KL_CRATE_CRADLE_COLUMN_Z;
KL_CRATE_STACK_HEIGHT_MIN = 42;  // seam to seam, below 41mm the lock pin hole runs into the cradle

_KL_CRATE_RIM_REACH = KL_CRATE_RIB_DEPTH - _KL_CRATE_INSIDE_WALL;
_KL_CRATE_BOTTOM_RIM_SEAT = KL_CRATE_RIM_SEAT + KL_TOLERANCE;                   // full depth, with play in the rim below and flush with the ribs above it
_KL_CRATE_SEAT_DEPTH = KL_CRATE_RIB_DEPTH - KL_CRATE_RIM_SEAT - KL_CRATE_SINK;  // seat of the crate above, at its bottom face
_KL_CRATE_BOTTOM_RIM_TOP = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH;               // where the bottom rim's upper slope starts, above the bottom face
_KL_CRATE_MID_RIB_HEIGHT = 2 * _KL_CRATE_RIM_SLOPE + KL_CRATE_RIM_STRENGTH;
_KL_CRATE_RIM_CENTER = KL_CRATE_LIP_HEIGHT / 2;  // middle of two stacked rims, above the seam

// Entries of a side from _crate_sides()
_KL_CRATE_SIDE_OUTSIDE = 0;  // direction it faces
_KL_CRATE_SIDE_NAME = 1;
_KL_CRATE_SIDE_STATIONS = 2;  // centers
_KL_CRATE_SIDE_SPIN = 3;      // of an anchor, keeps connectors upright
_KL_CRATE_SIDE_RIGHT = 4;     // direction to the right as seen from outside

/**
 * get_crate_stations_max
 *
 * Returns:
 *   The number of closing stations that fit a side with the given cavity length.
 */
function get_crate_stations_max(length_inner) =
  length_inner < KL_CRATE_STATION_WIDTH + 2 * KL_CRATE_CORNER_RADIUS ? 0 : max(1, floor(length_inner / KL_CRATE_STATION_SPACING_MIN));

/**
 * get_crate_mid_ribs_max
 *
 * Returns:
 *   The number of evenly spaced horizontal ribs that fit, the highest one stays below the pockets so lock pins remain reachable.
 */
function get_crate_mid_ribs_max(stack_height) =
  max(0, floor(stack_height / (_KL_CRATE_RIM_CENTER + _KL_CRATE_MID_RIB_HEIGHT / 2 - KL_CRATE_STATION_POCKET_BOTTOM)) - 1);

// Centers of the stations along a side: the given positions, or a number of them spread evenly
function _crate_station_positions(stations, length_inner) =
  is_list(stations) ? stations : [for (i = [0:1:stations - 1]) length_inner * ((i + 0.5) / stations - 0.5)];

// The four sides, their entries are the _KL_CRATE_SIDE_ constants
function _crate_sides(size_inner, stations_x, stations_y) =
  let(
    _positions = [
      for (axis = [["stations_x", stations_x, size_inner.x], ["stations_y", stations_y, size_inner.y]])
      let(_max = get_crate_stations_max(axis[2]))
      _crate_station_positions(axis[1] == 0 ? _max : is_list(axis[1]) ? axis[1] : _crate_limited(axis[0], axis[1], 0, _max), axis[2])
    ]
  )
  [
    for (side = [[FRONT, "front", RIGHT, 0], [RIGHT, "right", BACK, 90], [BACK, "back", LEFT, 180], [LEFT, "left", FRONT, 270]])
    [side[0], side[1], [for (position = side[2].x != 0 ? _positions.x : _positions.y) side[2] * position], side[3], side[2]]
  ];

// Middles of the label fields along a side, seen from outside
function _crate_label_positions(side, size_inner) =
  let(
    _right = side[_KL_CRATE_SIDE_RIGHT],
    _stations = [for (center = side[_KL_CRATE_SIDE_STATIONS]) center * _right]
  )
  [for (field = get_crate_label_fields(_stations, abs(point3d(size_inner) * _right))) field[0]];

// Named anchors "station_<side>_<i>" at the given height
function _crate_station_anchors(sides, size_inner, z) = [
  for (side = sides, i = idx(side[_KL_CRATE_SIDE_STATIONS]))
  named_anchor(
    str("station_", side[_KL_CRATE_SIDE_NAME], "_", i),
    v_mul(side[_KL_CRATE_SIDE_OUTSIDE], [size_inner.x, size_inner.y, 0]) / 2 + side[_KL_CRATE_SIDE_STATIONS][i] + UP * z,
    side[_KL_CRATE_SIDE_OUTSIDE], side[_KL_CRATE_SIDE_SPIN]
  )
];

// Named anchors "label_<side>_<i>_<row>" for the plates, at the given slope heights above the bottom face
function _crate_label_anchors(sides, size, size_inner, heights) = [
  for (side = sides)
  let(_outside = side[_KL_CRATE_SIDE_OUTSIDE], _positions = _crate_label_positions(side, size_inner))
  for (i = idx(_positions), row = idx(heights))
  named_anchor(
    str("label_", side[_KL_CRATE_SIDE_NAME], "_", i, "_", row),
    v_mul(_outside, [size.x, size.y, 0]) / 2 - _outside * _KL_CRATE_RIM_SLOPE + side[_KL_CRATE_SIDE_RIGHT] * _positions[i] + UP * (heights[row] + KL_CRATE_LABEL_Z - size.z / 2),
    _outside, side[_KL_CRATE_SIDE_SPIN]
  )
];

// Attaches the children to every station of the parent
module _crate_at_stations(sides) {
  for (side = sides, position = side[_KL_CRATE_SIDE_STATIONS])
    move(position) attach(side[_KL_CRATE_SIDE_OUTSIDE], FRONT, align = BOTTOM, inside = true) children();
}

// The value, or the closest one in range with a warning
function _crate_limited(name, value, low, high) =
  let(_limited = max(low, min(high, value)))
  _limited == value ? value : echo(str("WARNING: crate ", name, " = ", value, " doesn't work, using ", _limited)) _limited;

// Width and depth of the cavity, at least as long as its rounded corners need
function _crate_footprint(size_inner) =
  [for (i = [0, 1]) _crate_limited(str("size_inner.", ["x", "y"][i]), size_inner[i], 2 * KL_CRATE_CORNER_RADIUS + 1, INF)];

// Profile of the bottom rim up to its upper slope, [distance from the cavity, z above the bottom face]. It starts at the given height.
function _crate_bottom_rim(width = KL_CRATE_RIB_DEPTH, start = 0) = [
  [_KL_CRATE_SEAT_DEPTH - KL_TOLERANCE + start, start],
  [width, KL_CRATE_SINK + _KL_CRATE_BOTTOM_RIM_SEAT],
  [width, _KL_CRATE_BOTTOM_RIM_TOP]
];

// Levels for kl_rounded_stack from [distance from the cavity, z] pairs
function _crate_levels(size_inner, profile) =
  [for (point = profile)[add_scalar([size_inner.x, size_inner.y], 2 * point[0]), KL_CRATE_CORNER_RADIUS + point[0], point[1]]];

/**
 * 📦 crate
 *
 * BOSL2 attachable. Open crate that stacks on others of the same footprint, with closing stations on all four sides.
 * Values that don't work are moved to the closest one that does, with a warning.
 *
 * Parameters:
 *   size_inner (vector): [x, y, z] of the cavity. The footprint is 20mm larger, a stacked crate adds z + bottom_strength.
 *   bottom_strength (number, default=2): Thickness of the bottom, 0 for a wall extension that is open at the bottom.
 *   stations_x (int|list, default=0): Closing stations on the front and on the back, 0 for as many as fit. A number spreads
 *     them evenly, a list gives positions in mm from the middle, symmetric so that crates also stack turned around. [] for none.
 *     Positions in a list are used unchecked.
 *   stations_y (int|list, default=0): Closing stations on the left and on the right.
 *   mid_ribs (int, default=0): Horizontal ribs, spread evenly between the two rims.
 *   label_slits (bool, default=true): Slits for crate_label_plate() in the middle of each field beside and between the
 *     stations, where at least 19.7mm of width and 39mm of height are free.
 *
 * Anchors:
 *   "floor": the bottom's upper face inside the cavity.
 *   "stack": where the BOTTOM of the next crate goes.
 *   "station_front_0", "station_right_0", ...: lower seam of each station, for the connectors' "station" anchor.
 *   "label_front_0_0", "label_front_0_1", ...: label slits by side, position and row, for the plates' "seat" anchor.
 *
 * Usage:
 *   crate([84, 84, 82]);
 *   crate([84, 84, 82]) attach("stack", BOTTOM) crate([84, 84, 42], bottom_strength = 0);  // with a wall extension
 *   crate([84, 84, 82]) attach("stack", BOTTOM) crate([84, 84, 40]) attach("station_front_0", "station") crate_latch();
 */
module crate(size_inner = [84, 84, 84], bottom_strength = KL_CRATE_BOTTOM_STRENGTH,
  stations_x = 0, stations_y = 0, mid_ribs = 0, label_slits = true,
  debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  assert(bottom_strength >= 0, "crate: bottom_strength must not be negative");
  _size_inner = [
    each _crate_footprint(size_inner),
    _crate_limited("size_inner.z", size_inner.z, KL_CRATE_STACK_HEIGHT_MIN - bottom_strength, INF)
  ];
  _sides = _crate_sides(_size_inner, stations_x, stations_y);
  _stack_height = _size_inner.z + bottom_strength;
  _mid_ribs = _crate_limited("mid_ribs", mid_ribs, 0, get_crate_mid_ribs_max(_stack_height));

  // z = 0 is the crate's bottom face until the geometry is centered in the attachable box
  _size = [_size_inner.x + 2 * KL_CRATE_RIB_DEPTH, _size_inner.y + 2 * KL_CRATE_RIB_DEPTH, _stack_height + KL_CRATE_SINK + KL_CRATE_LIP_HEIGHT];
  _seam_bottom = KL_CRATE_SINK;
  _seam_top = KL_CRATE_SINK + _stack_height;

  _mid_rib_centers = [for (i = [0:1:_mid_ribs - 1]) _seam_bottom + _KL_CRATE_RIM_CENTER + _stack_height * (i + 1) / (_mid_ribs + 1)];
  // between two ribs, [where the slope of the lower one starts, where the slope of the upper one ends]
  _fields = [
    for (i = [0:1:_mid_ribs])
    [
      i == 0 ? _KL_CRATE_BOTTOM_RIM_TOP : _mid_rib_centers[i - 1] + KL_CRATE_RIM_STRENGTH / 2,
      i == _mid_ribs ? _seam_top + KL_CRATE_LIP_HEIGHT - KL_CRATE_RIM_STRENGTH : _mid_rib_centers[i] - KL_CRATE_RIM_STRENGTH / 2
    ]
  ];
  _label_heights = label_slits ? [for (field = _fields) if (field[1] - field[0] >= KL_CRATE_LABEL_FIELD_HEIGHT_MIN) field[0]] : [];
  // rims stay HR_EPSILON behind the walls' ends, a color border in one plane exports jagged
  _rims = [
    [
      each _crate_bottom_rim(start = HR_EPSILON),
      [_KL_CRATE_INSIDE_WALL, _KL_CRATE_BOTTOM_RIM_TOP + _KL_CRATE_RIM_REACH]
    ],
    for (center = _mid_rib_centers)[
      [_KL_CRATE_INSIDE_WALL, center - KL_CRATE_RIM_STRENGTH / 2 - _KL_CRATE_RIM_REACH],
      [KL_CRATE_RIB_DEPTH, center - KL_CRATE_RIM_STRENGTH / 2],
      [KL_CRATE_RIB_DEPTH, center + KL_CRATE_RIM_STRENGTH / 2],
      [_KL_CRATE_INSIDE_WALL, center + KL_CRATE_RIM_STRENGTH / 2 + _KL_CRATE_RIM_REACH]
    ],
    [
      [_KL_CRATE_INSIDE_WALL, _seam_top + KL_CRATE_LIP_HEIGHT - KL_CRATE_RIM_STRENGTH - _KL_CRATE_RIM_REACH],
      [KL_CRATE_RIB_DEPTH, _seam_top + KL_CRATE_LIP_HEIGHT - KL_CRATE_RIM_STRENGTH],
      [KL_CRATE_RIB_DEPTH, _seam_top + KL_CRATE_LIP_HEIGHT]
    ]
  ];
  _walls = [[KL_CRATE_WALL_STRENGTH, 0], [KL_CRATE_WALL_STRENGTH, _seam_top]];
  _cavity = [[0, bottom_strength > 0 ? bottom_strength : -HR_EPSILON], [0, _stack_height + HR_EPSILON]];
  _seat = [[_KL_CRATE_SEAT_DEPTH, _stack_height], [KL_CRATE_RIB_DEPTH, _seam_top + KL_CRATE_RIM_SEAT]];

  $kl_crate_label_rows = len(_label_heights);  // tells children whether the crate has label anchors
  _anchors = [
    named_anchor("floor", [0, 0, bottom_strength - _size.z / 2], UP),
    named_anchor("stack", [0, 0, _stack_height - _size.z / 2], UP),
    each _crate_station_anchors(_sides, _size_inner, _seam_bottom - _size.z / 2),
    each _crate_label_anchors(_sides, _size, _size_inner, _label_heights)
  ];

  attachable(anchor, spin, orient, size = _size, anchors = _anchors) {
    tag_scope("crate") diff() _crate_stack(_size, _size_inner, _walls, debug_colors ? HR_BLUE : KL_CRATE_PRIMARY_COLOR) {
      for (rim = _rims) _crate_rim(_size, _size_inner, rim, debug_colors);
      tag("remove") _crate_stack(_size, _size_inner, _cavity, debug_colors ? HR_YELLOW : KL_CRATE_PRIMARY_COLOR);
      tag("remove") _crate_stack(_size, _size_inner, _seat, debug_colors ? HR_YELLOW : KL_CRATE_SECONDARY_COLOR);
      _crate_at_stations(_sides) {
        tag("") color(debug_colors ? HR_GREEN : KL_CRATE_SECONDARY_COLOR) crate_station_ribs(_stack_height, _KL_CRATE_BOTTOM_RIM_SEAT);
        tag("remove") color(debug_colors ? HR_RED : KL_CRATE_SECONDARY_COLOR) crate_station_cutout(_stack_height);
      }
      if (len(_label_heights) > 0)
        for (side = _sides)
          attach(side[_KL_CRATE_SIDE_OUTSIDE], FRONT, align = BOTTOM, inside = true) tag("remove")
            color(debug_colors ? HR_RED : KL_CRATE_SECONDARY_COLOR) _crate_label_slits(_crate_label_positions(side, _size_inner), _label_heights);
    }
    children();
  }
}

/**
 * 🎩 crate_lid
 *
 * BOSL2 attachable. Closes a crate of the same footprint and takes latches and splice bars like a crate on top would.
 * The top ends flush with the cradles, so the lid prints upside down without supports.
 *
 * Parameters:
 *   size_inner (vector): [x, y] of the crate's cavity.
 *   stations_x, stations_y (int|list, default=0): Closing stations, the same as on the crate.
 *
 * Anchors:
 *   "station_front_0", "station_right_0", ...: like on a crate.
 *
 * Usage:
 *   crate([84, 84, 82]) attach("stack", BOTTOM) crate_lid([84, 84]);
 */
module crate_lid(size_inner = [84, 84], stations_x = 0, stations_y = 0,
  debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  _size_inner = _crate_footprint(size_inner);
  _sides = _crate_sides(_size_inner, stations_x, stations_y);
  _size = [_size_inner.x + 2 * KL_CRATE_RIB_DEPTH, _size_inner.y + 2 * KL_CRATE_RIB_DEPTH, KL_CRATE_LID_HEIGHT];
  _above_seam = KL_CRATE_LID_HEIGHT - KL_CRATE_SINK;
  // rims stay HR_EPSILON behind the walls' ends, a color border in one plane exports jagged
  _rim = [
    each _crate_bottom_rim(start = HR_EPSILON),
    [KL_CRATE_RIB_DEPTH + KL_CRATE_RIM_STRENGTH - _above_seam + HR_EPSILON, KL_CRATE_LID_HEIGHT - HR_EPSILON]
  ];
  _plate = [[KL_CRATE_WALL_STRENGTH, 0], [KL_CRATE_WALL_STRENGTH, KL_CRATE_LID_HEIGHT]];
  attachable(anchor, spin, orient, size = _size, anchors = _crate_station_anchors(_sides, _size_inner, KL_CRATE_SINK - _size.z / 2)) {
    tag_scope("crate_lid") diff() _crate_stack(_size, _size_inner, _plate, debug_colors ? HR_BLUE : KL_CRATE_PRIMARY_COLOR) {
      _crate_rim(_size, _size_inner, _rim, debug_colors);
      _crate_at_stations(_sides) {
        tag("") color(debug_colors ? HR_GREEN : KL_CRATE_SECONDARY_COLOR) crate_station_ribs(_above_seam, _KL_CRATE_BOTTOM_RIM_SEAT);
        tag("remove") color(debug_colors ? HR_RED : KL_CRATE_SECONDARY_COLOR) crate_station_cutout(_above_seam, pocket = false);
      }
    }
    children();
  }
}

// Rounded stack from a profile of [distance from the cavity, z above the bottom face], in the crate's attachable box
module _crate_stack(size, size_inner, profile, stack_color, anchor = CENTER, spin = 0, orient = UP) {
  attachable(anchor, spin, orient, size = size) {
    color(stack_color) down(size.z / 2) kl_rounded_stack(_crate_levels(size_inner, profile));
    children();
  }
}

// Ring around the walls with the given outside profile
module _crate_rim(size, size_inner, profile, debug_colors, anchor = CENTER, spin = 0, orient = UP) {
  _inside = [[_KL_CRATE_INSIDE_WALL, profile[0][1] - 1], [_KL_CRATE_INSIDE_WALL, last(profile)[1] + 1]];
  attachable(anchor, spin, orient, size = size) {
    color(debug_colors ? HR_WHITE : KL_CRATE_SECONDARY_COLOR) down(size.z / 2) render(convexity = KL_CRATE_CONVEXITY) difference() {
      kl_rounded_stack(_crate_levels(size_inner, profile));
      kl_rounded_stack(_crate_levels(size_inner, _inside));
    }
    children();
  }
}
