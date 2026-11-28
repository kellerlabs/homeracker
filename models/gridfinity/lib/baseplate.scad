// Gridfinity - Baseplate
//
// This file is part of the Gridfinity implementation by KellerLab
// It contains the baseplate module to create baseplates of arbitrary size
//
// MIT License
// Copyright (c) 2025 Patrick Pötz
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


// IMPORTANT
//
// The specification has been taken from Printables
// grizzie17's specification was the most precise available, specifically regarding the roundings
// https://www.printables.com/model/417152-gridfinity-specification

include <BOSL2/std.scad>
include <../../core/lib/constants.scad>
include <../lib/constants.scad>

// all units in mm
BP_BOTTOM_LIP_SIDE_LENGTH = 36.3;  // mid part side length - bottom lip height * 2
BP_BOTTOM_LIP_ROUNDING = 1.15;     // radius
BP_BOTTOM_LIP_HEIGHT = 0.7;

BP_MID_PART_SIDE_LENGTH = 37.7;  // top side length - top height * 2
BP_MID_PART_ROUNDING = 1.85;     // radius
BP_MID_PART_HEIGHT = 1.8;

BP_TOP_PART_SIDE_LENGTH = GRIDFINITY_BASE_UNIT;
BP_TOP_PART_ROUNDING = 4;  // radius
BP_TOP_PART_HEIGHT = 2.15;

KL_GRIDFINITY_BP_MAGNET_HOLE_DEPTH = 2 + PRINTING_LAYER_HEIGHT * 2;  // 2mm magnet plus glue clearance
KL_GRIDFINITY_BP_MAGNET_FLOOR_HEIGHT = 1;
KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT = KL_GRIDFINITY_BP_MAGNET_HOLE_DEPTH + KL_GRIDFINITY_BP_MAGNET_FLOOR_HEIGHT;
KL_GRIDFINITY_BP_MAGNET_PAD_RADIUS = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER / 2 + BASE_STRENGTH;
KL_GRIDFINITY_BP_MAGNET_PUSHOUT_HOLE_DIAMETER = 2;

/** Baseplate Profile Cutout
  The stair-stepped negative that receives a bin base.
  @param units_x Merged cells in X direction, e.g. a stacking lip receiving a multi-unit bin
  @param units_y Merged cells in Y direction
*/
module baseplate_profile_cutout(units_x = 1, units_y = 1, anchor = BOTTOM, spin = 0, orient = UP) {
  _grow = [GRIDFINITY_BASE_UNIT * (units_x - 1), GRIDFINITY_BASE_UNIT * (units_y - 1)];
  _bottom_lip_size = [BP_BOTTOM_LIP_SIDE_LENGTH, BP_BOTTOM_LIP_SIDE_LENGTH] + _grow;
  _mid_part_size = [BP_MID_PART_SIDE_LENGTH, BP_MID_PART_SIDE_LENGTH] + _grow;
  _top_part_size = [BP_TOP_PART_SIDE_LENGTH, BP_TOP_PART_SIDE_LENGTH] + _grow;
  _lower_height = BP_BOTTOM_LIP_HEIGHT + BP_MID_PART_HEIGHT;
  _height = _lower_height + BP_TOP_PART_HEIGHT;
  attachable(anchor, spin, orient, size = [_top_part_size.x, _top_part_size.y, _height]) {
    down(_height / 2) {
      // bottom lip and mid part form one convex solid, the hull leaves no seam between them
      // the mid part reaches HR_EPSILON into the wider top part, so previews show no seam there either
      hull() prismoid(_bottom_lip_size, _mid_part_size, rounding1 = BP_BOTTOM_LIP_ROUNDING, rounding2 = BP_MID_PART_ROUNDING, h = BP_BOTTOM_LIP_HEIGHT, anchor = BOTTOM)
        attach(TOP, BOTTOM) cuboid([_mid_part_size.x, _mid_part_size.y, BP_MID_PART_HEIGHT + HR_EPSILON], rounding = BP_MID_PART_ROUNDING, except = [BOTTOM, TOP]);
      up(_lower_height) prismoid(_mid_part_size, _top_part_size, rounding1 = BP_MID_PART_ROUNDING, rounding2 = BP_TOP_PART_ROUNDING, h = BP_TOP_PART_HEIGHT, anchor = BOTTOM);
    }
    children();
  }
}

/** Baseplate Magnet Opening
  2D outline of a cell's opening through the magnet layer: the bottom lip square minus a pad in each corner.
  Each pad's inner corner is an arc around its magnet hole.
*/
function baseplate_magnet_opening() =
  let(
    _lip_half = BP_BOTTOM_LIP_SIDE_LENGTH / 2,
    _hole_offset = KL_GRIDFINITY_MAGNET_HOLE_SPACING / 2,
    _pad_edge = _hole_offset - KL_GRIDFINITY_BP_MAGNET_PAD_RADIUS,
    _corner = concat(
      [[_lip_half, _pad_edge]],
      arc(cp = [_hole_offset, _hole_offset], r = KL_GRIDFINITY_BP_MAGNET_PAD_RADIUS, start = 270, angle = -90),
      [[_pad_edge, _lip_half]]
    )
  )
  [for (quarter = [0:3]) each zrot(quarter * 90, p = _corner)];

/** Baseplate Magnet Layer Cutout
  The opening through the magnet layer. Native linear_extrude keeps per-cell evaluation fast.
*/
module baseplate_magnet_layer_cutout(anchor = CENTER, spin = 0, orient = UP) {
  attachable(anchor, spin, orient, size = [BP_BOTTOM_LIP_SIDE_LENGTH, BP_BOTTOM_LIP_SIDE_LENGTH, KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT]) {
    // overshoots its box by HR_EPSILON at both ends to fuse with the profile and cut through the bottom
    down(KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT / 2 + HR_EPSILON)
      linear_extrude(KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT + HR_EPSILON * 2, convexity = 10) polygon(baseplate_magnet_opening());
    children();
  }
}

/** Baseplate Cutout
  The negative of a single baseplate cell, a plain union that keeps grids fast to preview and render.
  @param magnet_holes Adds a magnet layer below the profile with a magnet pocket on a pad in each corner
  @param magnet_pushout_holes Adds a hole through each pad's floor to push magnets out with a pin
  @param units_x Merged cells in X direction without magnets, e.g. a stacking lip receiving a multi-unit bin
  @param units_y Merged cells in Y direction without magnets
*/
module baseplate_cutout(magnet_holes = false, magnet_pushout_holes = false, units_x = 1, units_y = 1) {
  if (magnet_holes) {
    baseplate_magnet_layer_cutout(anchor = BOTTOM) {
      attach(TOP, BOTTOM) baseplate_profile_cutout();
      position(TOP) grid_copies(n = 2, spacing = KL_GRIDFINITY_MAGNET_HOLE_SPACING)
        up(HR_EPSILON) cyl(d = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER, h = KL_GRIDFINITY_BP_MAGNET_HOLE_DEPTH + HR_EPSILON, anchor = TOP);
      if (magnet_pushout_holes)
        position(BOTTOM) grid_copies(n = 2, spacing = KL_GRIDFINITY_MAGNET_HOLE_SPACING)
          down(HR_EPSILON) cyl(d = KL_GRIDFINITY_BP_MAGNET_PUSHOUT_HOLE_DIAMETER, h = KL_GRIDFINITY_BP_MAGNET_FLOOR_HEIGHT + HR_EPSILON * 2, anchor = BOTTOM);
    }
  } else {
    // straddles the bottom plane by HR_EPSILON to cut cleanly through the baseplate's bottom
    baseplate_profile_cutout(units_x, units_y)
      position(BOTTOM)
        linear_extrude(HR_EPSILON * 2, center = true)
          polygon(rect([BP_BOTTOM_LIP_SIDE_LENGTH + GRIDFINITY_BASE_UNIT * (units_x - 1), BP_BOTTOM_LIP_SIDE_LENGTH + GRIDFINITY_BASE_UNIT * (units_y - 1)], rounding = BP_BOTTOM_LIP_ROUNDING));
  }
}

/** Baseplate
  Creates a grid of baseplate cells according to the Gridfinity specification.
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param units_y Number of grid units in Y direction (1 unit = 42mm)
  @param magnet_holes Adds a magnet layer below the profile with magnet pockets matching the bin base
  @param magnet_pushout_holes Adds a hole below each magnet pocket to push magnets out with a pin
  Anchor "binbase" points up from where a bin base's bottom rests: the floor, or the pad tops with magnets.
*/
module baseplate(units_x = 1, units_y = 1, magnet_holes = false, magnet_pushout_holes = false, anchor = CENTER, spin = 0, orient = UP) {
  assert(is_int(units_x), "units_x must be an integer");
  assert(is_int(units_y), "units_y must be an integer");
  assert(units_x >= 1, "units_x must be at least 1");
  assert(units_y >= 1, "units_y must be at least 1");
  magnet_layer_height = magnet_holes ? KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT : 0;
  BASEPLATE_HEIGHT = BP_BOTTOM_LIP_HEIGHT + BP_MID_PART_HEIGHT + BP_TOP_PART_HEIGHT - KL_GRIDFINITY_TOP_EDGE_TRIM + magnet_layer_height;
  baseplate_dimensions = [BP_TOP_PART_SIDE_LENGTH * units_x, BP_TOP_PART_SIDE_LENGTH * units_y, BASEPLATE_HEIGHT];
  anchors = [named_anchor("binbase", [0, 0, magnet_layer_height - BASEPLATE_HEIGHT / 2], UP)];

  attachable(anchor, spin, orient, size = baseplate_dimensions, anchors = anchors) {
    // went with difference() instead of diff() to increase performance
    difference() {
      // Single baseplate block
      cuboid(baseplate_dimensions, rounding = BP_TOP_PART_ROUNDING, except = [TOP, BOTTOM]);

      // Grid of cutouts, anchored to the block's bottom
      down(BASEPLATE_HEIGHT / 2) grid_copies(n = [units_x, units_y], spacing = BP_TOP_PART_SIDE_LENGTH)
        baseplate_cutout(magnet_holes, magnet_pushout_holes);
    }
    children();
  }
}
