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

/** Label Plate Width
  Width of a label plate spanning the given grid units, clear of the stacking lip on both sides.
*/
function label_plate_width(units = 1) = bin_outline(units, 1).x - (KL_GRIDFINITY_STACKING_LIP_DEPTH + KL_TOLERANCE) * 2;

/** Label Plate
  A detachable label for bins with back top magnet islands (see bin()).
  Its back part sits over the islands with a notch for each, ribs drop into the island grooves. The front part carries the label in front of the islands.
  Plates of one unit width fit any unit, wider plates span adjacent units.
  Named anchor "seat" sits at the back top edge above the first unit's centre, place it on a bin's "label_<i>" anchor.
  @param units Number of grid units the plate spans
  @param text Optional text, inlaid flush into the face; longer text gets cut off at the face chamfer
  @param debug_colors Colors the plate yellow and the ribs red
*/
module label_plate(units = 1, text = "", debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  assert(is_int(units) && units >= 1, "units must be an integer of at least 1");
  _half = KL_GRIDFINITY_ISLAND_SIZE / 2;
  _clearance = KL_TOLERANCE / 2;
  _notch = _half + _clearance;
  _rib = KL_GRIDFINITY_LABEL_RIB_THICKNESS;
  _rounding = KL_GRIDFINITY_ISLAND_ROUNDING;
  _thickness = KL_GRIDFINITY_LABEL_THICKNESS;
  _pad = _half + KL_GRIDFINITY_LABEL_GROOVE_WIDTH + KL_GRIDFINITY_ISLAND_WALL_THICKNESS;
  _width = label_plate_width(units);
  _depth = _half + _pad + KL_GRIDFINITY_LABEL_DEPTH;
  _height = _thickness + KL_GRIDFINITY_LABEL_RIB_HEIGHT;
  _top = _height / 2;
  _bottom = _top - _thickness;
  _island_y = _depth / 2 - _half;
  _islands = [for (k = [0:units * 2 - 1])(floor(k / 2) - (units - 1) / 2) * GRIDFINITY_BASE_UNIT + (k % 2 - 0.5) * KL_GRIDFINITY_MAGNET_HOLE_SPACING];
  // [first, last] magnet x of each island under the plate, the magnets on either side of a unit boundary share one island
  _segments = concat([[_islands[0], _islands[0]]], [for (j = [1:1:units - 1])[_islands[j * 2 - 1], _islands[j * 2]]], [[last(_islands), last(_islands)]]);
  _text_y = -_depth / 2 + KL_GRIDFINITY_LABEL_DEPTH / 2;
  _seat = named_anchor("seat", [-(units - 1) / 2 * GRIDFINITY_BASE_UNIT, _depth / 2, _top], UP);

  attachable(anchor, spin, orient, size = [_width, _depth, _height], anchors = [_seat]) {
    color_this(debug_colors ? HR_YELLOW : KL_GRIDFINITY_LABEL_PRIMARY_COLOR) tag_scope() diff() {
      // rounded front corners, the face chamfer runs all around and into the notches
      up(_bottom) kl_cuboid(
        [_width, _depth, _thickness], rounding = KL_GRIDFINITY_LABEL_PLATE_ROUNDING, rounding_edges = [FRONT + LEFT, FRONT + RIGHT],
        chamfer = KL_BASE_CHAMFER, chamfer_edges = [TOP + FRONT, TOP + BACK], anchor = BOTTOM
      );
      for (k = idx(_segments))
        let(
          _segment = _segments[k], _left = k > 0, _right = k < len(_segments) - 1, _rib_bottom = _bottom - KL_GRIDFINITY_LABEL_RIB_HEIGHT,
          // the plate back acts as a wall, and so do the plate edges next to the outermost islands
          _edges = top_magnet_island_rounded_edges([!_left, !_right, false, true])
        ) {
          // the outermost islands' notches run out to the plate edge, the notch also hollows the rib below
          tag("remove") cuboid(
            p1 = [_left ? _segment[0] - _notch : -_width / 2 - HR_EPSILON, _island_y - _notch, _rib_bottom - HR_EPSILON],
            p2 = [_right ? _segment[1] + _notch : _width / 2 + HR_EPSILON, _depth / 2 + HR_EPSILON, _top + HR_EPSILON],
            rounding = _rounding + _clearance, edges = _edges
          );
          let(
            _notch_p1 = [_left ? _segment[0] - _notch : -_width / 2 - HR_EPSILON, _island_y - _notch],
            _notch_p2 = [_right ? _segment[1] + _notch : _width / 2 + HR_EPSILON, _depth / 2 + HR_EPSILON],
            _corners = [false, false, _left, _right]  // [X+Y+, X-Y+, X-Y-, X+Y-]
          )
            tag("remove") move(concat((_notch_p1 + _notch_p2) / 2, [_top - KL_BASE_CHAMFER]))
              prismoid(
                _notch_p2 - _notch_p1, _notch_p2 - _notch_p1 + [2, 2] * (KL_BASE_CHAMFER + HR_EPSILON), h = KL_BASE_CHAMFER + HR_EPSILON,
                rounding1 = [for (rounded = _corners) rounded ? _rounding + _clearance : 0], rounding2 = [for (rounded = _corners) rounded ? _rounding + _clearance + KL_BASE_CHAMFER + HR_EPSILON : 0], anchor = BOTTOM
              );
          // a rib on each island side facing the plate's inside, joined by one along the island's front, which stops short of the groove rounding of a single-magnet island
          let(
            _rib_p1 = [_left ? _segment[0] - _notch - _rib : _segment[0] - _half + _rounding, _island_y - _notch - _rib, _rib_bottom],
            _rib_p2 = [_right ? _segment[1] + _notch + _rib : _segment[1] + _half - _rounding, _island_y + _half - _clearance, _bottom + HR_EPSILON]
          )
            // chamfered tips, the notch cuts the inner side square
            color_this(debug_colors ? HR_RED : KL_GRIDFINITY_LABEL_PRIMARY_COLOR) move(_rib_p1)
              kl_cuboid(
                _rib_p2 - _rib_p1, rounding = _rounding + _clearance + _rib, rounding_edges = _edges,
                chamfer = KL_GRIDFINITY_ISLAND_CHAMFER, chamfer_edges = [BOTTOM], anchor = BOTTOM + LEFT + FRONT
              );
        }
      if (text != "") {
        force_tag("remove") up(_top - KL_GRIDFINITY_LABEL_TEXT_DEPTH) linear_extrude(KL_GRIDFINITY_LABEL_TEXT_DEPTH + HR_EPSILON) label_text_2d(text, _width - KL_BASE_CHAMFER * 2, _text_y);
        force_tag("keep") color(KL_GRIDFINITY_LABEL_TEXT_COLOR) up(_top - KL_GRIDFINITY_LABEL_TEXT_DEPTH) linear_extrude(KL_GRIDFINITY_LABEL_TEXT_DEPTH) label_text_2d(text, _width - KL_BASE_CHAMFER * 2, _text_y);
      }
    }
    children();
  }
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
