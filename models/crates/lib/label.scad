// HomeRacker - Crate Labels
//
// This file is part of HomeRacker implementation by KellerLab.
// It contains the detachable label plate and its holder on the crate: a slit in the rib below it.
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
// y = 0. z = 0 is where the slope on top of the rib below starts. A "distance" counts outwards from the cavity.

include <BOSL2/std.scad>
include <station.scad>
include <../../core/lib/constants.scad>
include <../../essentials/lib/kl_fonts.scad>
include <../../essentials/lib/kl_rounded_stack.scad>

KL_CRATE_LABEL_PRIMARY_COLOR = HR_CHARCOAL;
KL_CRATE_LABEL_TEXT_COLOR = HR_WHITE;

KL_CRATE_LABEL_THICKNESS = 2;
KL_CRATE_LABEL_HEIGHT = 24.9;    // fits every field from KL_CRATE_LABEL_FIELD_HEIGHT_MIN up
KL_CRATE_LABEL_FOOT_WIDTH = 17;  // the same on every plate, so any plate fits any slit
KL_CRATE_LABEL_WIDTH_MIN = 19;
KL_CRATE_LABEL_ROUNDING = 2;
KL_CRATE_LABEL_CHAMFER = 0.4;
KL_CRATE_LABEL_TOP_CHAMFER = 1;  // at the back, room to lift the plate below the upper rib
KL_CRATE_LABEL_TEXT_SIZE = 6;
KL_CRATE_LABEL_TEXT_DEPTH = PRINTING_LAYER_HEIGHT * 5;  // dark plates shine through thinner text
KL_CRATE_LABEL_TEXT_MARGIN = 1.6;                       // to the left and right edge

KL_CRATE_LABEL_SLIT_TOLERANCE = 0.3;
KL_CRATE_LABEL_SLIT_WIDTH = KL_CRATE_LABEL_FOOT_WIDTH + KL_CRATE_LABEL_SLIT_TOLERANCE;
KL_CRATE_LABEL_SLIT_DEPTH = 5;                                                                                  // at its front
KL_CRATE_LABEL_SLIT_FRONT = KL_CRATE_WALL_STRENGTH + KL_CRATE_LABEL_THICKNESS + KL_CRATE_LABEL_SLIT_TOLERANCE;  // distance
KL_CRATE_LABEL_SLIT_LEDGE = 2 * PRINTING_LAYER_HEIGHT;                                                          // the slit's front ends flat where the slope would leave a sharp edge
KL_CRATE_LABEL_SLIT_ROUNDING = 1;                                                                               // where the slit's ends open into the slope
KL_CRATE_LABEL_SLIT_Z = KL_CRATE_RIB_DEPTH - KL_CRATE_LABEL_SLIT_FRONT - KL_CRATE_LABEL_SLIT_LEDGE - KL_CRATE_LABEL_SLIT_DEPTH;

// the slit's ends and the foot bulge in parallel, the bulge starts below the rounding of the slit's ends and is deepest in its middle
KL_CRATE_LABEL_BULGE = 0.4;
KL_CRATE_LABEL_BULGE_TOP = 5.9;  // above the slit's bottom
// the foot is one closed loop: sides, round turns and a dome that rises when the sides move in
KL_CRATE_LABEL_LOOP_THICKNESS = 1.2;  // three lines
KL_CRATE_LABEL_LOOP_TURN_WIDTH = 2;   // of the center line
KL_CRATE_LABEL_LOOP_TURN_Z = 1.4;     // where the turns start
KL_CRATE_LABEL_LOOP_DOME_TOP = 4.4;
KL_CRATE_LABEL_LOOP_FILLET = 0.3;  // of the inner corners

KL_CRATE_LABEL_Z = KL_CRATE_LABEL_SLIT_Z + KL_TOLERANCE;                                // bottom edge of the plate, it rests on the slope
KL_CRATE_LABEL_SLOPE = KL_CRATE_RIB_DEPTH - KL_CRATE_WALL_STRENGTH - KL_CRATE_LABEL_Z;  // the slope meets the plate's back this far above its bottom edge
KL_CRATE_LABEL_LIFT = KL_CRATE_LABEL_SLIT_DEPTH - KL_TOLERANCE;                         // until the plate can move out
KL_CRATE_LABEL_FIELD_WIDTH_MIN = KL_CRATE_LABEL_SLIT_WIDTH + 2 * KL_CRATE_LABEL_SLIT_ROUNDING + 0.4;
KL_CRATE_LABEL_FIELD_HEIGHT_MIN = KL_CRATE_LABEL_Z + KL_CRATE_LABEL_LIFT + KL_CRATE_LABEL_HEIGHT + KL_TOLERANCE + KL_CRATE_RIB_DEPTH - KL_CRATE_WALL_STRENGTH - KL_CRATE_LABEL_TOP_CHAMFER;

/**
 * get_crate_label_fields
 *
 * Parameters:
 *   stations (list): Centers of the closing stations along a side.
 *   straight_length (number): Length of the side between its rounded corners.
 *
 * Returns:
 *   [middle, widest plate] of every field beside and between the stations that has room for a label.
 */
function get_crate_label_fields(stations, straight_length) =
  let(
    _half = KL_CRATE_STATION_WIDTH / 2,
    _starts = [-straight_length / 2, for (station = sort(stations)) station + _half],
    _ends = [for (station = sort(stations)) station - _half, straight_length / 2]
  )
  [
    for (i = idx(_starts)) if (_ends[i] - _starts[i] >= KL_CRATE_LABEL_FIELD_WIDTH_MIN)
    [(_starts[i] + _ends[i]) / 2, _ends[i] - _starts[i] - KL_TOLERANCE]
  ];

/**
 * crate_label_slits
 *
 * Internal. BOSL2 attachable. The slits for a side's label plates. They run along the wall, their ends bulge outwards.
 *
 * Parameters:
 *   positions (list): Middles of the fields along the side, seen from outside.
 *   heights (list): z of every rib's slope above the crate's bottom face.
 */
module crate_label_slits(positions, heights, anchor = CENTER, spin = 0, orient = UP) {
  _back = KL_CRATE_WALL_STRENGTH - HR_EPSILON;  // clears the rib off the wall completely
  _front = KL_CRATE_LABEL_SLIT_FRONT;
  _lip_z = KL_CRATE_LABEL_SLIT_DEPTH;
  _slope = _front + KL_CRATE_LABEL_SLIT_LEDGE;  // distance of the rib's slope at the lip
  _top = _lip_z + _slope - _back;               // the slope meets the wall here
  _overshoot = 0.2;
  _size = [KL_CRATE_LABEL_SLIT_WIDTH, KL_CRATE_RIB_DEPTH, KL_CRATE_LABEL_HEIGHT];
  attachable(anchor, spin, orient, size = _size) {
    // the box's BACK + BOTTOM edge lies on the wall's cavity side at the crate's bottom face
    move([0, _size.y / 2, -_size.z / 2]) render(convexity = KL_CRATE_CONVEXITY) for (height = heights) up(height + KL_CRATE_LABEL_SLIT_Z) {
      for (x = positions) right(x) {
        // side view, x is the distance
        zrot(-90) xrot(90) linear_extrude(_size.x, center = true)
          polygon([[_back, 0], [_front, 0], [_front, _lip_z], [_slope + _overshoot, _lip_z], [_back, _top + _overshoot]]);
        _crate_extrude_outwards(_back, _front) xflip_copy()
          polygon([[0, 0], [_size.x / 2, 0], [_size.x / 2 + KL_CRATE_LABEL_BULGE, KL_CRATE_LABEL_BULGE_TOP / 2], [_size.x / 2, KL_CRATE_LABEL_BULGE_TOP], [0, KL_CRATE_LABEL_BULGE_TOP]]);
      }
      // rounded ends, a top view that follows the slope up to the wall
      intersection() {
        up(_lip_z) multmatrix([[1, 0, 0, 0], [0, 1, 1, 0], [0, 0, 1, 0]]) linear_extrude(_top - _lip_z)
          for (x = positions) translate([x, -_slope]) _crate_label_slit_opening(_size.x / 2, _overshoot);
        fwd(_back) cuboid([2 * max([0, for (x = positions) abs(x)]) + 2 * _size.x, _size.y, 2 * _top], anchor = BACK);
      }
    }
    children();
  }
}

// Top view of a slit's opening with rounded ends, y = 0 is the slope
module _crate_label_slit_opening(half_width, overshoot) {
  _rounding = KL_CRATE_LABEL_SLIT_ROUNDING;
  difference() {
    translate([0, -overshoot]) rect([2 * (half_width + _rounding), _rounding + overshoot], anchor = FRONT);
    xflip_copy() translate([half_width + _rounding, _rounding]) circle(_rounding);
  }
}

/**
 * get_crate_label_text_size
 *
 * Returns:
 *   The text size, reduced as far as the text needs to fit the plate's width.
 */
function get_crate_label_text_size(text, size, font, width) =
  let(_text_width = textmetrics(text, size = size, font = font).size.x, _room = width - 2 * KL_CRATE_LABEL_TEXT_MARGIN)
  _text_width > _room ? size * _room / _text_width : size;

/**
 * 🏷️ crate_label_plate
 *
 * BOSL2 attachable. Detachable label for a crate's label slits. Its foot is a springy loop that clicks into the
 * slit, the wide part rests on the rib's slope and lies flat on the wall. To take it off, tilt one side up and pull it out.
 * Print it lying on its FRONT.
 *
 * Parameters:
 *   width (number, default=28.2): Width in mm, the foot is the same on all plates.
 *   text (string, default=""): Inlaid flush into the front, text wider than the plate gets smaller until it fits.
 *   text_size (number, default=6): Height of the capital letters is about the same in mm.
 *   font (string, default=KL_FONT_HEADING): Any font OpenSCAD finds, see kl_fonts.scad.
 *   plate_color (string, default=KL_CRATE_LABEL_PRIMARY_COLOR): Color of the plate.
 *
 * Anchors:
 *   "seat": meets the crate's "label_<side>_<i>_<row>" anchors.
 *
 * Usage:
 *   crate_label_plate(28.2, "M3 x 10");
 *   gridfinity_crate(2, 2, 6) attach("label_front_0_0", "seat") crate_label_plate(28.2, "M3 x 10");
 */
module crate_label_plate(width = 28.2, text = "", text_size = KL_CRATE_LABEL_TEXT_SIZE, font = KL_FONT_HEADING,
  plate_color = KL_CRATE_LABEL_PRIMARY_COLOR, debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  assert(width >= KL_CRATE_LABEL_WIDTH_MIN, str("width must be at least ", KL_CRATE_LABEL_WIDTH_MIN));
  _size = [width, KL_CRATE_LABEL_THICKNESS, KL_CRATE_LABEL_HEIGHT];
  _chamfer = KL_CRATE_LABEL_CHAMFER;
  _shoulder_front = KL_CRATE_LABEL_SLOPE - _size.y;
  // from back to front: [distance from the back, inset, lower edge of the wide part, inset at the top]
  _levels = [[0, 0, KL_CRATE_LABEL_SLOPE, KL_CRATE_LABEL_TOP_CHAMFER], [KL_CRATE_LABEL_TOP_CHAMFER, 0, KL_CRATE_LABEL_SLOPE - KL_CRATE_LABEL_TOP_CHAMFER], [_size.y - _chamfer, 0, _shoulder_front + _chamfer], [_size.y, _chamfer, _shoulder_front + _chamfer]];
  _text_z = (_shoulder_front + _size.z) / 2;
  _plate_color = debug_colors ? HR_YELLOW : plate_color;
  _seat = named_anchor("seat", [0, _size.y / 2, -_size.z / 2], BACK, 180);

  attachable(anchor, spin, orient, size = _size, anchors = [_seat]) {
    // front view, y = 0 is the back of the plate
    move([0, _size.y / 2, -_size.z / 2]) {
      color(_plate_color) render(convexity = KL_CRATE_CONVEXITY) difference() {
        xrot(90) {
          _crate_label_stack(width, _levels, KL_CRATE_LABEL_ROUNDING);
          _crate_label_foot();
        }
        if (text != "") _crate_extrude_outwards(_size.y - KL_CRATE_LABEL_TEXT_DEPTH, _size.y + HR_EPSILON) _crate_label_text(text, text_size, font, width, _text_z);
      }
      if (text != "") color(debug_colors ? HR_RED : KL_CRATE_LABEL_TEXT_COLOR)
        _crate_extrude_outwards(_size.y - KL_CRATE_LABEL_TEXT_DEPTH, _size.y) _crate_label_text(text, text_size, font, width, _text_z);
    }
    children();
  }
}

// Rounded slab from [z, inset, lower edge, inset at the top] levels, without the last one the inset is the same all around
module _crate_label_stack(width, levels, rounding) {
  kl_rounded_stack([
    for (level = levels) let(_half = width / 2 - level[1])
    kl_rounded_level([-_half, level[2]], [_half, KL_CRATE_LABEL_HEIGHT - default(level[3], level[1])], level[0], rounding - level[1])
  ]);
}

// Outside of the foot's right side, parallel to the end of the slit
function _crate_label_foot_x(z) =
  let(_middle = KL_CRATE_LABEL_BULGE_TOP / 2) KL_CRATE_LABEL_FOOT_WIDTH / 2 + KL_CRATE_LABEL_BULGE * (1 - abs(z + KL_TOLERANCE - _middle) / _middle);

// Center line of the right half of the foot's loop from inside the wide part to the middle, y = 0 is its lower edge
function _crate_label_loop() =
  let(
    _radius = KL_CRATE_LABEL_LOOP_THICKNESS / 2,
    _widest_z = KL_CRATE_LABEL_BULGE_TOP / 2 - KL_TOLERANCE,
    _turn_z = KL_CRATE_LABEL_LOOP_TURN_Z,
    _turn_width = KL_CRATE_LABEL_LOOP_TURN_WIDTH,
    _dome_width = _crate_label_foot_x(_turn_z) - _radius - _turn_width,
    _side = [for (z = [KL_CRATE_LABEL_SLOPE + 1, _widest_z, _turn_z])[_crate_label_foot_x(z) - _radius, z]],
    _turn = [for (angle = [10:10:180])[_dome_width + _turn_width / 2 * (1 + cos(angle)), _turn_z - (_turn_z - _radius) * sin(angle)]],
    _dome = [for (angle = [5:5:90])[_dome_width * cos(angle), _turn_z + (KL_CRATE_LABEL_LOOP_DOME_TOP - _radius - _turn_z) * sin(angle)]]
  )
  concat(_side, _turn, _dome);

// The springy foot, z = 0 is the back of the plate and y = 0 its lower edge
module _crate_label_foot() {
  _depth = KL_CRATE_LABEL_THICKNESS;
  _chamfer = KL_CRATE_LABEL_CHAMFER;
  _slope_depth = _depth - _chamfer;  // the wide part's lower edge slopes down to here
  _front_z = KL_CRATE_LABEL_SLOPE - _slope_depth;
  difference() {
    linear_extrude(_depth) xflip_copy() for (segment = pair(_crate_label_loop())) hull() for (point = segment) translate(point) circle(d = KL_CRATE_LABEL_LOOP_THICKNESS);
    // leads the foot into the slit
    up(_depth) xrot(45) cuboid([2 * KL_CRATE_LABEL_FOOT_WIDTH, sqrt(2) * _chamfer, sqrt(2) * _chamfer]);
  }
  // fillets where the loop meets the wide part, they follow its lower edge and the loop's leaning sides
  _lean = KL_CRATE_LABEL_BULGE / (KL_CRATE_LABEL_BULGE_TOP / 2);
  xflip_copy() {
    multmatrix([[1, 0, _lean, 0], [0, 1, -1, 0], [0, 0, 1, 0]]) linear_extrude(_slope_depth) _crate_label_foot_fillet(KL_CRATE_LABEL_SLOPE);
    up(_slope_depth) linear_extrude(_chamfer) _crate_label_foot_fillet(_front_z);
  }
}

// Fillet on the right side of the loop's hollow, z is the lower edge of the wide part
module _crate_label_foot_fillet(z) {
  _fillet = KL_CRATE_LABEL_LOOP_FILLET;
  _center = [_crate_label_foot_x(z - _fillet) - KL_CRATE_LABEL_LOOP_THICKNESS - _fillet, z - _fillet];
  translate(_center) difference() {
    square(2 * _fillet);
    circle(_fillet);
  }
}

// Text in the middle of the plate's wide part, cut off before its edges
module _crate_label_text(text, size, font, width, center_z) {
  _height = 2 * (KL_CRATE_LABEL_HEIGHT - center_z);
  translate([0, center_z]) intersection() {
    text(text, size = get_crate_label_text_size(text, size, font, width), font = font, halign = "center", valign = "center");
    rect(add_scalar([width, _height], -3 * KL_CRATE_LABEL_CHAMFER), rounding = KL_CRATE_LABEL_ROUNDING - 1);
  }
}
