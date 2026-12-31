// HomeRacker - Crate Closing Station
//
// This file is part of HomeRacker implementation by KellerLab.
// It contains the closing station: the rib pair on a crate that takes a latch or a splice bar.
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

// Coordinates in this file: X runs along the wall, FRONT points away from the crate, the cavity side of the wall is at
// y = 0 and the seam between two stacked crates is at z = 0. A "distance" counts outwards from the cavity, so y = -distance.

include <BOSL2/std.scad>
include <../../core/lib/constants.scad>
include <../../core/lib/lockpin.scad>

KL_CRATE_CONVEXITY = 10;  // each cutter is one render(), the preview gives up on too many single pieces

KL_CRATE_WALL_STRENGTH = 1.2;
KL_CRATE_RIB_DEPTH = 10;       // rims and ribs, measured from the cavity
KL_CRATE_SINK = 1;             // how deep a crate sinks into the one below
KL_CRATE_CORNER_RADIUS = 4.1;  // of the cavity, a Gridfinity baseplate fits with 0.1mm to spare

_KL_CRATE_INSIDE_WALL = KL_CRATE_WALL_STRENGTH / 2;  // parts on the wall overlap it up to here
_KL_CRATE_RIM_SLOPE = KL_CRATE_RIB_DEPTH - KL_CRATE_WALL_STRENGTH;

KL_CRATE_STATION_WIDTH = 19.2;         // both ribs and the notch between them
KL_CRATE_STATION_NOTCH_WIDTH = 8;      // gap between the ribs
KL_CRATE_STATION_POCKET_WIDTH = 15.2;  // wider part of the gap that holds the connector head
KL_CRATE_STATION_ROUNDING = 1;         // edges that stand upright on the print bed bulge when sharp
KL_CRATE_STATION_SPACING_MIN = 39;     // a gripless lock pin fits between two stations
KL_CRATE_STATION_POCKET_TOP = -3;
KL_CRATE_STATION_POCKET_BOTTOM = -27;
KL_CRATE_STATION_POCKET_WALL_TOP = -6.2;  // the pocket reaches back to the wall below this height
KL_CRATE_STATION_POCKET_CHAMFER = 1;
KL_CRATE_STATION_POCKET_BACK = KL_CRATE_WALL_STRENGTH + 1.15;  // the latch rests against this distance
KL_CRATE_STATION_GROOVE = 0.9;                                 // takes the latch's tooth
KL_CRATE_STATION_PIN_DISTANCE = 5.4;
KL_CRATE_STATION_PIN_Z = -18.5;

KL_CRATE_CRADLE_BAR_DIAMETER = 5;
KL_CRATE_CRADLE_BAR_DISTANCE = 5.35;
KL_CRATE_CRADLE_BAR_Z = 6.3;
KL_CRATE_CRADLE_SIDE_WALL = 1.2;  // closes the cradle to the sides and carries the ribs past it
KL_CRATE_CRADLE_WIDTH = KL_CRATE_STATION_WIDTH - 2 * KL_CRATE_CRADLE_SIDE_WALL;
KL_CRATE_CRADLE_CLEARANCE = 0.3;  // on the bar's diameter
KL_CRATE_CRADLE_LIFT = 3;         // the bar has to rise this far before it can slide out
KL_CRATE_CRADLE_COLUMN_Z = 8.2;   // top of the columns that hold the bar
KL_CRATE_CRADLE_COLUMN_ROUNDING = 0.6;

/**
 * _crate_station_box
 *
 * Internal. Attachable box of a station, from the crate's bottom face to the top seam.
 * Children 0 is the geometry in station coordinates of the top seam, the other children attach to the box.
 */
module _crate_station_box(stack_height, anchor, spin, orient) {
  _height = stack_height + KL_CRATE_SINK;
  attachable(anchor, spin, orient, size = [KL_CRATE_STATION_WIDTH, KL_CRATE_RIB_DEPTH, _height]) {
    move([0, KL_CRATE_RIB_DEPTH / 2, _height / 2]) children(0);
    children([1:1:$children - 1]);
  }
}

/**
 * _crate_extrude_outwards
 *
 * Internal. Extrudes a front view (x, z) between two distances from the cavity.
 */
module _crate_extrude_outwards(from, to) {
  back(-from) xrot(90) linear_extrude(to - from) children();
}

// The value, or the closest one in range with a warning
function _crate_limited(name, value, low, high) =
  let(_limited = max(low, min(high, value)))
  _limited == value ? value : echo(str("WARNING: crate ", name, " = ", value, " doesn't work, using ", _limited)) _limited;

// Extrudes a side view (distance, z) along the wall, centered
module _crate_extrude_sideways(width) {
  zrot(-90) xrot(90) linear_extrude(width, center = true) children();
}

// Outline from its right half, mirrored to the left
function _crate_mirrored_outline(right) = concat(right, reverse([for (point = right)[-point.x, point.y]]));

// 2D cutter that widens an opening towards its edge at y = 0 with rounded corners
module _crate_rounded_opening(half_width, rounding, overshoot) {
  difference() {
    translate([0, -overshoot]) rect([2 * (half_width + rounding), rounding + overshoot], anchor = FRONT);
    xflip_copy() translate([half_width + rounding, rounding]) circle(rounding);
  }
}

/**
 * crate_station_ribs
 *
 * BOSL2 attachable. The solid block a station is cut from, rounded at the front.
 *
 * Parameters:
 *   stack_height (number): Height from seam to seam.
 *   rim_height (number): Height above the lower seam where the ribs start, the rim fills the space below.
 */
module crate_station_ribs(stack_height, rim_height, anchor = CENTER, spin = 0, orient = UP) {
  _depth = KL_CRATE_RIB_DEPTH - HR_EPSILON - _KL_CRATE_INSIDE_WALL;  // coplanar rib and rim fronts give non-manifold edges
  _crate_station_box(stack_height, anchor, spin, orient) {
    fwd(_KL_CRATE_INSIDE_WALL)
      cuboid([KL_CRATE_STATION_WIDTH, _depth, stack_height - rim_height], rounding = KL_CRATE_STATION_ROUNDING,
        edges = [FRONT + LEFT, FRONT + RIGHT], anchor = BACK + TOP);
    children();
  }
}

/**
 * crate_station_cutout
 *
 * BOSL2 attachable. Everything a station removes from its ribs and from both rims: notch, connector pocket with lock pin
 * hole at the top, cradle at the bottom.
 *
 * Parameters:
 *   stack_height (number): Height from seam to seam.
 *   pocket (bool, default=true): Connector pocket and lock pin hole at the top, a lid has none.
 */
module crate_station_cutout(stack_height, pocket = true, anchor = CENTER, spin = 0, orient = UP) {
  _crate_station_box(stack_height, anchor, spin, orient) {
    render(convexity = KL_CRATE_CONVEXITY) union() {
      _crate_station_notch(stack_height);
      if (pocket) {
        _crate_station_pocket();
        move([0, -KL_CRATE_STATION_PIN_DISTANCE, KL_CRATE_STATION_PIN_Z]) yrot(90) lockpin_hole(depth = KL_CRATE_STATION_WIDTH);
      }
      down(stack_height) _crate_station_cradle();
    }
    children();
  }
}

// Gap between the ribs, open to the front with rounded edges
module _crate_station_notch(stack_height) {
  _overshoot = 2;
  _half = KL_CRATE_STATION_NOTCH_WIDTH / 2;
  down(stack_height + _overshoot) linear_extrude(stack_height + 3 * _overshoot) {
    fwd(KL_CRATE_WALL_STRENGTH) rect([2 * _half, KL_CRATE_RIB_DEPTH], anchor = BACK);
    fwd(KL_CRATE_RIB_DEPTH) _crate_rounded_opening(_half, KL_CRATE_STATION_ROUNDING, overshoot = KL_CRATE_STATION_ROUNDING);
  }
}

// Front view of the pocket's widening: straight in the notch, 45 degrees to the full width
function _crate_pocket_outline(top, bottom) =
  let(
    _inner = KL_CRATE_STATION_NOTCH_WIDTH / 2,
    _outer = KL_CRATE_STATION_POCKET_WIDTH / 2,
    _slope = _outer - _inner
  )
  _crate_mirrored_outline([[_inner, top], [_outer, top - _slope], [_outer, bottom], [_inner, bottom - _slope]]);

// Pocket for the connector head: groove for the latch's tooth in the ceiling, chamfered front edge
module _crate_station_pocket() {
  _top = KL_CRATE_STATION_POCKET_TOP;
  _bottom = KL_CRATE_STATION_POCKET_BOTTOM;
  _back = KL_CRATE_STATION_POCKET_BACK;
  _chamfer = KL_CRATE_STATION_POCKET_CHAMFER;
  _crate_extrude_outwards(_back, KL_CRATE_RIB_DEPTH + 1) polygon(_crate_pocket_outline(_top, _bottom));
  _crate_extrude_outwards(KL_CRATE_WALL_STRENGTH, _back + HR_EPSILON) polygon(_crate_pocket_outline(KL_CRATE_STATION_POCKET_WALL_TOP, _bottom));
  _crate_tooth(KL_CRATE_STATION_NOTCH_WIDTH / 2 - HR_EPSILON, KL_CRATE_STATION_POCKET_WIDTH / 2, _top, KL_CRATE_STATION_GROOVE, _back + 0.99);
  xflip_copy() hull() {
    _slope = (KL_CRATE_STATION_POCKET_WIDTH - KL_CRATE_STATION_NOTCH_WIDTH) / 2;
    for (step = [[KL_CRATE_RIB_DEPTH - _chamfer, 0], [KL_CRATE_RIB_DEPTH, _chamfer * sqrt(2)]])
      _crate_extrude_outwards(step[0], step[0] + HR_EPSILON)
        polygon([[KL_CRATE_STATION_NOTCH_WIDTH / 2 - 0.1, _top - _slope], [KL_CRATE_STATION_NOTCH_WIDTH / 2 - 0.1, _top + step[1]],
          [KL_CRATE_STATION_NOTCH_WIDTH / 2, _top + step[1]], [KL_CRATE_STATION_POCKET_WIDTH / 2, _top - _slope + step[1]],
          [KL_CRATE_STATION_POCKET_WIDTH / 2, _top - _slope]]);
  }
}

/**
 * _crate_tooth
 *
 * Internal, shared by the pocket's groove and the latch's tooth.
 * A pair of ridges along the 45 degree shoulders, full height at the back and sloping down to the front.
 *
 * Parameters:
 *   inner, outer (number): Half widths where the shoulder starts and ends.
 *   shoulder_z (number): Height of the shoulder at its inner end.
 *   height (number): Height of the ridge above the shoulder.
 *   back_distance (number): Distance of the ridge's back from the cavity.
 */
module _crate_tooth(inner, outer, shoulder_z, height, back_distance) {
  _flat = 0.8;
  _root = 6;
  _slope = outer - inner;
  xflip_copy() hull() for (step = [[height, _flat], [0, _flat + height]])
    _crate_extrude_outwards(back_distance, back_distance + step[1])
      polygon([[inner, shoulder_z + step[0]], [outer, shoulder_z + step[0] - _slope], [outer, shoulder_z - _root], [inner, shoulder_z - _root]]);
}

// Closed to the sides. Side view: round seat for the bar with a flat bottom, a straight lift, then a 45 degree way out
module _crate_station_cradle() {
  _diameter = KL_CRATE_CRADLE_BAR_DIAMETER + KL_CRATE_CRADLE_CLEARANCE;
  _seat_z = KL_CRATE_CRADLE_BAR_Z + 0.1;
  _back_distance = KL_CRATE_WALL_STRENGTH + _diameter / 2;
  _reach = KL_CRATE_RIB_DEPTH + 2;
  _crate_extrude_sideways(KL_CRATE_CRADLE_WIDTH)
    offset(r = -KL_CRATE_CRADLE_COLUMN_ROUNDING) offset(delta = KL_CRATE_CRADLE_COLUMN_ROUNDING) {
      hull() for (distance = [_back_distance, KL_CRATE_CRADLE_BAR_DISTANCE], z = [0, KL_CRATE_CRADLE_LIFT])
        translate([distance, _seat_z + z]) circle(d = _diameter);
      hull() for (offset = [0, _reach])
        translate([_back_distance + offset, _seat_z + KL_CRATE_CRADLE_LIFT + offset]) circle(d = _diameter);
      translate([KL_CRATE_CRADLE_BAR_DISTANCE, KL_CRATE_CRADLE_COLUMN_Z]) square([_reach - KL_CRATE_CRADLE_BAR_DISTANCE, 6]);
    }
}
