// HomeRacker - Crate Connectors
//
// This file is part of HomeRacker implementation by KellerLab.
// It contains the TPU latch and the splice bar that join two stacked crates at a closing station.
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
include <../../core/lib/support.scad>

KL_CRATE_LATCH_PRIMARY_COLOR = HR_RED;
KL_CRATE_SPLICE_BAR_PRIMARY_COLOR = HR_YELLOW;

KL_CRATE_BAR_WIDTH = KL_CRATE_CRADLE_WIDTH - 0.8;
KL_CRATE_BAR_FLAT = KL_CRATE_CRADLE_BAR_DIAMETER / 2 * cos(45);  // the bar is cut flat front and back, so it prints lying down
KL_CRATE_BAR_ROUNDING = 1.5;
KL_CRATE_HEAD_ROUNDING = 2;

KL_CRATE_LATCH_STRETCH = 0.6;  // how much a closed latch is stretched
KL_CRATE_LATCH_TOOTH = 0.8;
KL_CRATE_LATCH_HEAD_CLEARANCE = 0.3;   // to the pocket, on each side
KL_CRATE_LATCH_STRAP_CLEARANCE = 0.4;  // to the notch, on each side
KL_CRATE_LATCH_BOTTOM = -19;
KL_CRATE_LATCH_BACK = KL_CRATE_CRADLE_BAR_DISTANCE - KL_CRATE_BAR_FLAT;
KL_CRATE_LATCH_FRONT = KL_CRATE_CRADLE_BAR_DISTANCE + KL_CRATE_BAR_FLAT;

KL_CRATE_SPLICE_BAR_CLEARANCE = 0.2;    // to pocket and notch, on each side
KL_CRATE_SPLICE_BAR_SHOULDER = -11.3;   // low enough to stay in the deep part of the pocket while the bar is lifted out
KL_CRATE_SPLICE_BAR_FOOT = [5.6, 7.1];  // lowest and highest point of the strip that carries the round bar down to the print bed
KL_CRATE_SPLICE_BAR_BACK = 1.7;
KL_CRATE_SPLICE_BAR_CHAMFER = 1;  // around back and front, guides the bar into pocket and notch
KL_CRATE_SPLICE_BAR_TOP = 9.8;
KL_CRATE_SPLICE_BAR_BOTTOM = -24.5;

// Horizontal bar that hangs in the upper crate's cradle
module _crate_bar() {
  intersection() {
    move([0, -KL_CRATE_CRADLE_BAR_DISTANCE, KL_CRATE_CRADLE_BAR_Z]) xcyl(d = KL_CRATE_CRADLE_BAR_DIAMETER, l = KL_CRATE_BAR_WIDTH);
    _crate_extrude_outwards(KL_CRATE_LATCH_BACK, KL_CRATE_LATCH_FRONT) square(4 * KL_CRATE_BAR_WIDTH, center = true);
  }
}

// Front view of a connector with rounded corners; widths of head and strap, lowest and highest point
module _crate_connector_outline(head_width, strap_width, bottom, top) {
  _bar_half = KL_CRATE_CRADLE_BAR_DIAMETER / 2;
  _bar_z = KL_CRATE_CRADLE_BAR_Z;
  translate([0, _bar_z]) rect([KL_CRATE_BAR_WIDTH, 2 * _bar_half], rounding = KL_CRATE_BAR_ROUNDING);
  translate([0, bottom]) rect([head_width, -bottom], rounding = KL_CRATE_HEAD_ROUNDING, anchor = FRONT);
  translate([0, bottom + KL_CRATE_HEAD_ROUNDING])
    rect([strap_width, top - bottom - KL_CRATE_HEAD_ROUNDING], rounding = KL_CRATE_BAR_ROUNDING, anchor = FRONT);
}

// Front view of strap and head with 45 degree shoulders
function _crate_strap_outline(strap_half, head_half, top, shoulder_z, bottom) =
  _crate_mirrored_outline([[strap_half, top], [strap_half, shoulder_z], [head_half, shoulder_z - (head_half - strap_half)], [head_half, bottom]]);

// Extrudes a convex front view between two distances from the cavity, with the splice bar's chamfer around both faces
module _crate_extrude_chamfered(from, to) {
  _chamfer = KL_CRATE_SPLICE_BAR_CHAMFER;
  hull() {
    _crate_extrude_outwards(from + _chamfer, to - _chamfer) children();
    _crate_extrude_outwards(from, to) offset(delta = -_chamfer) children();
  }
}

/**
 * _crate_connector
 *
 * Internal. Attachable box of a connector. Children 0 is the geometry in station coordinates.
 * Its "station" anchor meets the crate anchors "station_<side>_<i>".
 */
module _crate_connector(back_distance, front_distance, bottom, top, anchor, spin, orient) {
  _center = [0, -(back_distance + front_distance) / 2, (top + bottom) / 2];
  attachable(anchor, spin, orient, size = [KL_CRATE_BAR_WIDTH, front_distance - back_distance, top - bottom],
    anchors = [named_anchor("station", -_center, BACK, 180)]) {
    move(-_center) children(0);
    children([1:1:$children - 1]);
  }
}

/**
 * 🔴 crate_latch
 *
 * BOSL2 attachable. TPU latch that pulls two stacked crates together.
 * The bar hangs in the upper crate's cradle, the head snaps into the lower crate's pocket.
 * Print it lying on its FRONT.
 */
module crate_latch(debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  _back = KL_CRATE_LATCH_BACK;
  _front = KL_CRATE_LATCH_FRONT;
  _bottom = KL_CRATE_LATCH_BOTTOM;
  _top = KL_CRATE_CRADLE_BAR_Z + KL_CRATE_CRADLE_BAR_DIAMETER / 2;
  _head_half = KL_CRATE_STATION_POCKET_WIDTH / 2 - KL_CRATE_LATCH_HEAD_CLEARANCE;
  _strap_half = KL_CRATE_STATION_NOTCH_WIDTH / 2 - KL_CRATE_LATCH_STRAP_CLEARANCE;
  _shoulder_z = KL_CRATE_STATION_POCKET_TOP + KL_CRATE_LATCH_STRETCH;
  _thumb = [2.2, 5.5];  // chamfer behind the bottom edge to get a finger under
  _crate_connector(_back, _front, _bottom, _top, anchor, spin, orient) {
    color(debug_colors ? HR_GREEN : KL_CRATE_LATCH_PRIMARY_COLOR)
      intersection() {
        difference() {
          union() {
            _crate_bar();
            _crate_extrude_outwards(_back, _front)
              polygon(_crate_strap_outline(_strap_half, _head_half, KL_CRATE_CRADLE_BAR_Z, _shoulder_z, _bottom));
            _crate_tooth(_strap_half - HR_EPSILON, _head_half, _shoulder_z, KL_CRATE_LATCH_TOOTH, _back);
          }
          move([0, -_back, _bottom - HR_EPSILON]) _crate_extrude_sideways(2 * KL_CRATE_BAR_WIDTH)
            polygon([[-0.1, -0.1], [_thumb.x, -0.1], [_thumb.x, 0], [-0.1, _thumb.y]]);
        }
        _crate_extrude_outwards(0, KL_CRATE_RIB_DEPTH) _crate_connector_outline(2 * _head_half, 2 * _strap_half, _bottom, _top);
      }
    children();
  }
}

/**
 * 🟣 crate_splice_bar
 *
 * BOSL2 attachable. Rigid connector for joints that stay closed, held by a HomeRacker lock pin.
 * The bar hangs in the upper crate's cradle, the lock pin goes through the lower crate's ribs.
 * Print it lying on its BACK.
 */
module crate_splice_bar(debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  _back = KL_CRATE_SPLICE_BAR_BACK;
  _front = KL_CRATE_RIB_DEPTH;
  _bottom = KL_CRATE_SPLICE_BAR_BOTTOM;
  _top = KL_CRATE_SPLICE_BAR_TOP;
  _head_half = KL_CRATE_STATION_POCKET_WIDTH / 2 - KL_CRATE_SPLICE_BAR_CLEARANCE;
  _strap_half = KL_CRATE_STATION_NOTCH_WIDTH / 2 - KL_CRATE_SPLICE_BAR_CLEARANCE;
  _head_top = KL_CRATE_SPLICE_BAR_SHOULDER - (_head_half - _strap_half);
  _crate_connector(_back, _front, _bottom, _top, anchor, spin, orient) {
    color(debug_colors ? HR_GREEN : KL_CRATE_SPLICE_BAR_PRIMARY_COLOR)
      difference() {
        union() {
          intersection() {
            hull() {
              _crate_bar();
              _crate_extrude_outwards(_back, _back + HR_EPSILON) translate([0, KL_CRATE_SPLICE_BAR_FOOT[0]]) rect([KL_CRATE_BAR_WIDTH, KL_CRATE_SPLICE_BAR_FOOT[1] - KL_CRATE_SPLICE_BAR_FOOT[0]], anchor = FRONT);
            }
            _crate_extrude_chamfered(_back, KL_CRATE_LATCH_FRONT)
              translate([0, KL_CRATE_CRADLE_BAR_Z]) rect([KL_CRATE_BAR_WIDTH, KL_CRATE_CRADLE_BAR_DIAMETER], rounding = KL_CRATE_BAR_ROUNDING);
          }
          _crate_extrude_chamfered(_back, _front)
            translate([0, _bottom + KL_CRATE_HEAD_ROUNDING]) rect([2 * _strap_half, _top - _bottom - KL_CRATE_HEAD_ROUNDING], rounding = KL_CRATE_BAR_ROUNDING, anchor = FRONT);
          _crate_extrude_chamfered(_back, _front) hull() {
            translate([0, _bottom]) rect([2 * _head_half, _head_top - _bottom], rounding = [0, 0, KL_CRATE_HEAD_ROUNDING, KL_CRATE_HEAD_ROUNDING], anchor = FRONT);
            translate([0, _head_top]) polygon([[-_head_half, 0], [0, _head_half], [_head_half, 0]]);  // 45 degree shoulders, they meet inside the strap
          }
        }
        move([0, -KL_CRATE_STATION_PIN_DISTANCE, KL_CRATE_STATION_PIN_Z]) yrot(90) lockpin_hole_support();
      }
    children();
  }
}
