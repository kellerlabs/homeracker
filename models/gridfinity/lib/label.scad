// Gridfinity - Label
//
// This file is part of the Gridfinity implementation by KellerLab
// It contains a detachable label plate for bins with top magnet islands.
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
include <../../core/lib/constants.scad>
include <../lib/bin.scad>

// all units in mm

KL_GRIDFINITY_LABEL_PLATE_ROUNDING = 2;  // front corners
KL_GRIDFINITY_LABEL_TEXT_SIZE = 6;
KL_GRIDFINITY_LABEL_TEXT_DEPTH = PRINTING_LAYER_HEIGHT * 5;
KL_GRIDFINITY_LABEL_FONT = "Liberation Sans:style=Bold";  // ships with OpenSCAD
KL_GRIDFINITY_LABEL_PRIMARY_COLOR = HR_CHARCOAL;
KL_GRIDFINITY_LABEL_TEXT_COLOR = HR_WHITE;

/** Label Plate
  A detachable label for bin(label = "detachable").
  Each unit holds it with two pins at its back edge that drop into holes in the bin, so the plate goes in from the top.
  Without magnets the whole plate carries the label and the pins sit at each unit's ends.
  With magnets its back part sits over the back top magnet islands with a notch for each, a pin beside each notch facing the plate's inside. The front part carries the label in front of the islands.
  Plates of one unit width fit any unit, wider plates span adjacent units.
  Named anchor "seat" sits on the top face at the back edge, centred on the first unit, place it on a bin's "label_<i>" anchor.
  @param units Number of grid units the plate spans
  @param text Optional text, inlaid flush into the face; longer text gets cut off at the face chamfer
  @param magnets Fits a bin with back top magnets
  @param pin_adjust Change of the pins' width, positive when the label sits loose, negative when it doesn't fit
  @param debug_colors Colors the plate yellow and the pins red
*/
module label_plate(units = 1, text = "", magnets = false, pin_adjust = 0, debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  assert(is_int(units) && units >= 1, "units must be an integer of at least 1");
  assert(pin_adjust < KL_GRIDFINITY_LABEL_PIN_CLEARANCE * 2, "pin_adjust must keep the pins smaller than their holes");
  _half = KL_GRIDFINITY_ISLAND_SIZE / 2;
  _clearance = KL_GRIDFINITY_LABEL_NOTCH_CLEARANCE;
  _notch = _half + _clearance;
  _thickness = KL_GRIDFINITY_LABEL_THICKNESS;
  _width = label_plate_width(units);
  // behind the islands the plate reaches as close to the stacking lip as at the sides
  _back = KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET - _half - KL_GRIDFINITY_STACKING_LIP_DEPTH - KL_TOLERANCE;
  _depth = magnets ? _notch + _half + KL_GRIDFINITY_LABEL_DEPTH + _back : KL_GRIDFINITY_LABEL_DEPTH;
  _height = _thickness + KL_GRIDFINITY_LABEL_PIN_HEIGHT;
  _top = _height / 2;
  _bottom = _top - _thickness;
  _island_y = _depth / 2 - _back - _half;
  _pin = KL_GRIDFINITY_LABEL_PIN_SIZE;
  _pin_size = _pin + pin_adjust;
  _islands = [for (k = [0:units * 2 - 1])(floor(k / 2) - (units - 1) / 2) * GRIDFINITY_BASE_UNIT + (k % 2 - 0.5) * KL_GRIDFINITY_MAGNET_HOLE_SPACING];
  // [first, last] magnet x of each island under the plate, the magnets on either side of a unit boundary share one island
  _segments = concat([[_islands[0], _islands[0]]], [for (j = [1:1:units - 1])[_islands[j * 2 - 1], _islands[j * 2]]], [[last(_islands), last(_islands)]]);
  _text_y = -_depth / 2 + KL_GRIDFINITY_LABEL_DEPTH / 2;
  _seat = named_anchor("seat", [-(units - 1) / 2 * GRIDFINITY_BASE_UNIT, _depth / 2, _top], UP);
  _plate_color = debug_colors ? HR_YELLOW : KL_GRIDFINITY_LABEL_PRIMARY_COLOR;
  _pin_color = debug_colors ? HR_RED : KL_GRIDFINITY_LABEL_PRIMARY_COLOR;

  attachable(anchor, spin, orient, size = [_width, _depth, _height], anchors = [_seat]) {
    // cutters carry the plate color, so their faces preview like the plate
    color_this(_plate_color) tag_scope() diff() {
      // rounded front corners, the face chamfer runs all around and into the notches
      up(_bottom) kl_cuboid(
        [_width, _depth, _thickness], rounding = KL_GRIDFINITY_LABEL_PLATE_ROUNDING, rounding_edges = [FRONT + LEFT, FRONT + RIGHT],
        chamfer = KL_BASE_CHAMFER, chamfer_edges = [TOP + FRONT, TOP + BACK], anchor = BOTTOM
      );
      if (!magnets) {
        for (side = [-1, 1])
          tag("remove") color(_plate_color) move([side * _width / 2, _depth / 2, _bottom - HR_EPSILON]) zrot(atan2(-1, -side) - 45)
            linear_extrude(_thickness + HR_EPSILON * 2) mask2d_roundover(KL_GRIDFINITY_LABEL_PIN_ROUNDING);
        for (k = [0:units - 1], side = [-1, 1])
          let(_unit_end = (k - (units - 1) / 2) * GRIDFINITY_BASE_UNIT + side * label_plate_width(1) / 2)
            color(_pin_color) label_pin([_unit_end - (side + 1) / 2 * _pin, _depth / 2 - _pin, _bottom], _pin_size);
      } else for (k = idx(_segments))
        let(
          _segment = _segments[k], _left = k > 0, _right = k < len(_segments) - 1,
          // the outermost islands' notches run out to the plate edge
          _notch_p1 = [_left ? _segment[0] - _notch : -_width / 2 - HR_EPSILON, _island_y - _notch],
          _notch_p2 = [_right ? _segment[1] + _notch : _width / 2 + HR_EPSILON, _depth / 2 + HR_EPSILON],
          _flare = [1, 1] * (KL_BASE_CHAMFER + HR_EPSILON)
        ) {
          // the notch flares into the face chamfer at the top
          tag("remove") color(_plate_color) kl_rounded_stack([
            kl_rounded_level(_notch_p1, _notch_p2, _bottom - HR_EPSILON),
            kl_rounded_level(_notch_p1, _notch_p2, _top - KL_BASE_CHAMFER),
            kl_rounded_level(_notch_p1 - _flare, _notch_p2 + _flare, _top + HR_EPSILON)
          ]);
          // outer plate corners at the notch are rounded, [corner, direction into the plate]
          for (corner = [_left ? [[_notch_p1.x, _depth / 2], [-1, -1]] : [[-_width / 2, _notch_p1.y], [1, -1]], _right ? [[_notch_p2.x, _depth / 2], [1, -1]] : [[_width / 2, _notch_p1.y], [-1, -1]]])
            tag("remove") color(_plate_color) move([corner[0].x, corner[0].y, _bottom - HR_EPSILON]) zrot(atan2(corner[1].y, corner[1].x) - 45)
              linear_extrude(_thickness + HR_EPSILON * 2) mask2d_roundover(KL_GRIDFINITY_ISLAND_ROUNDING);
          for (x = [if (_left) _segment[0] - _half - KL_GRIDFINITY_LABEL_PIN_ISLAND_GAP - _pin, if (_right) _segment[1] + _half + KL_GRIDFINITY_LABEL_PIN_ISLAND_GAP])
            color(_pin_color) label_pin([x, _depth / 2 - _pin, _bottom], _pin_size);
        }
      if (text != "") {
        force_tag("remove") up(_top - KL_GRIDFINITY_LABEL_TEXT_DEPTH) linear_extrude(KL_GRIDFINITY_LABEL_TEXT_DEPTH + HR_EPSILON) label_text_2d(text, _width - KL_BASE_CHAMFER * 2, _text_y);
        force_tag("keep") color(KL_GRIDFINITY_LABEL_TEXT_COLOR) up(_top - KL_GRIDFINITY_LABEL_TEXT_DEPTH) linear_extrude(KL_GRIDFINITY_LABEL_TEXT_DEPTH) label_text_2d(text, _width - KL_BASE_CHAMFER * 2, _text_y);
      }
    }
    children();
  }
}

/** Label Pin
  A square pin with rounded vertical edges and a chamfered tip, centred on the nominal pin.
  @param position [x, y] of the nominal pin's left front corner and z of its top, on the plate's underside
  @param size Width of the pin
*/
module label_pin(position, size = KL_GRIDFINITY_LABEL_PIN_SIZE) {
  _offset = (KL_GRIDFINITY_LABEL_PIN_SIZE - size) / 2;
  _chamfer = KL_GRIDFINITY_LABEL_PIN_CHAMFER;
  _level = function (z, inset) kl_rounded_level([position.x + _offset + inset, position.y + _offset + inset], [position.x + _offset + size - inset, position.y + _offset + size - inset], z, KL_GRIDFINITY_LABEL_PIN_ROUNDING - inset);

  kl_rounded_stack([_level(position.z + HR_EPSILON, 0), _level(position.z - KL_GRIDFINITY_LABEL_PIN_HEIGHT + _chamfer, 0), _level(position.z - KL_GRIDFINITY_LABEL_PIN_HEIGHT, _chamfer)]);
}

/** Label Text 2D
  The label text centred on the label area, cut off at the plate edges.
*/
module label_text_2d(text, width, center_y) {
  intersection() {
    back(center_y) text(text, size = KL_GRIDFINITY_LABEL_TEXT_SIZE, font = KL_GRIDFINITY_LABEL_FONT, halign = "center", valign = "center");
    back(center_y) square([width, KL_GRIDFINITY_LABEL_DEPTH], center = true);
  }
}
