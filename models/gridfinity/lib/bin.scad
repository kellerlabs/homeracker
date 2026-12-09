// Gridfinity - Bin
//
// This file is part of the Gridfinity implementation by KellerLab
// It contains a bin module and its building blocks: bin wall and stacking lip.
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


// IMPORTANT
//
// The specification has been taken from Printables
// grizzie17's specification was the most precise available, specifically regarding the roundings
// https://www.printables.com/model/417152-gridfinity-specification

include <BOSL2/std.scad>
include <../../core/lib/constants.scad>
include <../../essentials/lib/kl_cuboid.scad>
include <../lib/constants.scad>
include <../lib/binbase.scad>
include <../lib/baseplate.scad>

// all units in mm

KL_GRIDFINITY_BIN_WALL_THICKNESS = 1.2;
KL_GRIDFINITY_BIN_FLOOR_THICKNESS = PRINTING_LAYER_HEIGHT * 3;          // covers the gaps between the bin base cells
KL_GRIDFINITY_STACKING_LIP_HEIGHT = 4.4 - KL_GRIDFINITY_TOP_EDGE_TRIM;  // spec 0.7 + 1.8 + 1.9, trimmed to a flat top
KL_GRIDFINITY_STACKING_LIP_DEPTH = 2.6;                                 // bin outline to the lip's inner edge
KL_GRIDFINITY_BIN_SCOOP_RADIUS = 14;
KL_GRIDFINITY_BIN_PRIMARY_COLOR = HR_YELLOW;

// Top magnets and labels
KL_GRIDFINITY_STACKING_CLEARANCE = PRINTING_LAYER_HEIGHT * 4;                                                               // wall top to the islands and the label shelf, a stacked bin's feet sink 0.35mm below the wall top
KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET = (GRIDFINITY_BASE_UNIT - KL_GRIDFINITY_MAGNET_HOLE_SPACING - BINBASE_SUBTRACTOR) / 2;  // bin outline to the nearest magnet centers
KL_GRIDFINITY_ISLAND_WALL_THICKNESS = 1.2;                                                                                  // island wall and the walls around a label pin hole
KL_GRIDFINITY_ISLAND_SIZE = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER + KL_GRIDFINITY_ISLAND_WALL_THICKNESS * 2;
KL_GRIDFINITY_ISLAND_ROUNDING = 1;                   // free vertical island edges
KL_GRIDFINITY_ISLAND_CHAMFER = KL_BASE_CHAMFER / 2;  // island top and pin hole lead-in, keeps a flat on the 1.2mm walls
KL_GRIDFINITY_LABEL_THICKNESS = 2;
KL_GRIDFINITY_LABEL_DEPTH = 12.8;                                                                                         // fits 12mm label tape
KL_GRIDFINITY_LABEL_PIN_HOLE = 5;                                                                                         // square, label_plate() adjusts its pins to the filament
KL_GRIDFINITY_LABEL_PIN_SIZE = 4.8;                                                                                       // square cross-section
KL_GRIDFINITY_LABEL_PIN_HEIGHT = 4;                                                                                       // below the label's underside
KL_GRIDFINITY_LABEL_PIN_ROUNDING = 2;                                                                                     // vertical pin edges, keeps bulging corners out of the holes
KL_GRIDFINITY_LABEL_PIN_CHAMFER = 1;                                                                                      // pin tips
KL_GRIDFINITY_LABEL_PIN_CLEARANCE = (KL_GRIDFINITY_LABEL_PIN_HOLE - KL_GRIDFINITY_LABEL_PIN_SIZE) / 2;                    // per side in the pin holes
KL_GRIDFINITY_LABEL_NOTCH_CLEARANCE = KL_TOLERANCE;                                                                       // around the islands, the pins locate the label
KL_GRIDFINITY_LABEL_PIN_ISLAND_GAP = KL_GRIDFINITY_ISLAND_CHAMFER + KL_GRIDFINITY_LABEL_PIN_CLEARANCE;                    // island to a label pin, leaves the hole its full lead-in
KL_GRIDFINITY_LABEL_PIN_HOLE_BACK = KL_GRIDFINITY_STACKING_LIP_DEPTH + KL_TOLERANCE - KL_GRIDFINITY_LABEL_PIN_CLEARANCE;  // from the bin outline, the pins sit flush with the label's back edge
KL_GRIDFINITY_LABEL_END_GAP = BINBASE_SUBTRACTOR / 2 + KL_GRIDFINITY_STACKING_LIP_DEPTH + KL_TOLERANCE;                   // unit boundary to the nearest label plate end
KL_GRIDFINITY_LABEL_LEDGE_OVERLAP = 2;                                                                                    // side wall ledges reach this far under the label plate ends
KL_GRIDFINITY_LABEL_SEAT_DEPTH = KL_GRIDFINITY_LABEL_THICKNESS + KL_TOLERANCE;                                            // island top to the label's underside
KL_GRIDFINITY_LABEL_SHELF_DEPTH = KL_GRIDFINITY_STACKING_LIP_DEPTH + KL_GRIDFINITY_LABEL_DEPTH + KL_TOLERANCE;            // from the bin outline
KL_GRIDFINITY_LABEL_SHELF_THICKNESS = 1.2;
KL_GRIDFINITY_TOP_MIN_HEIGHT = KL_GRIDFINITY_STACKING_CLEARANCE + KL_GRIDFINITY_LABEL_SEAT_DEPTH + KL_GRIDFINITY_LABEL_PIN_HEIGHT;  // wall top to the floor, fits seated label pins
KL_GRIDFINITY_TOP_MAGNETS = ["none", "back", "front_back", "sides", "corners", "perimeter"];
KL_GRIDFINITY_LABELS = ["none", "fixed", "detachable"];

/** Bin Outline
  Outer X/Y size of a bin spanning the given grid units.
*/
function bin_outline(units_x = 1, units_y = 1) = [GRIDFINITY_BASE_UNIT * units_x - BINBASE_SUBTRACTOR, GRIDFINITY_BASE_UNIT * units_y - BINBASE_SUBTRACTOR];

/** Bin Top Fits
  True when a bin is tall enough for top magnets and labels: KL_GRIDFINITY_TOP_MIN_HEIGHT from the wall top to the floor, units_z >= 2 with the default floor.
*/
function bin_top_fits(units_z, floor_thickness = KL_GRIDFINITY_BIN_FLOOR_THICKNESS) = units_z * KL_GRIDFINITY_HEIGHT_UNIT - BB_HEIGHT - floor_thickness >= KL_GRIDFINITY_TOP_MIN_HEIGHT;

/** Bin Has Label Seats
  True when bin() with these switches takes a label_plate(): detachable labels, or fixed labels turned detachable by top magnets. Both need bin_top_fits().
*/
function bin_has_label_seats(units_z, label = "none", top_magnets = "none", floor_thickness = KL_GRIDFINITY_BIN_FLOOR_THICKNESS) =
  bin_top_fits(units_z, floor_thickness) && (label == "detachable" || (label == "fixed" && bin_top_magnet_walls(top_magnets)[0]));

/** Bin Top Magnet Walls
  The walls a top_magnets option puts magnet islands along, as [back, front, sides, between], between adds the islands between the corners.
  "back" keeps the front free for scooping, "front_back" and "sides" hold long bins at both ends, "corners" leaves every wall free between the corners, "perimeter" holds on every wall.
*/
function bin_top_magnet_walls(top_magnets = "none") = [
  in_list(top_magnets, ["back", "front_back", "corners", "perimeter"]),
  in_list(top_magnets, ["front_back", "corners", "perimeter"]),
  in_list(top_magnets, ["sides", "perimeter"]),
  top_magnets != "corners"
];

/** Label Plate Width
  Width of a label plate spanning the given grid units, clear of the stacking lip on both sides.
*/
function label_plate_width(units = 1) = units * GRIDFINITY_BASE_UNIT - KL_GRIDFINITY_LABEL_END_GAP * 2;

/** Stacking Lip Support Height
  Height of the 45 degree support from the wall's inner face up to the lip's inner edge.
*/
function stacking_lip_support_height(wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS) = KL_GRIDFINITY_STACKING_LIP_DEPTH - wall_thickness;

/** Bin Inside Anchors
  Named anchors on the inside faces and bottom edges of a bin, each pointing into the bin:
  "inside_front", "inside_back", "inside_left", "inside_right", "inside_bottom" and "inside_front_bottom", "inside_back_bottom", "inside_left_bottom", "inside_right_bottom".
  @param size Inside size [x, y, z]
  @param center Inside centre relative to the attachable's centre
*/
function bin_inside_anchors(size, center = [0, 0, 0]) = [
  for (dir = [FRONT, BACK, LEFT, RIGHT, BOTTOM, FRONT + BOTTOM, BACK + BOTTOM, LEFT + BOTTOM, RIGHT + BOTTOM])
  let(
    _names = [if (dir.y < 0) "front", if (dir.y > 0) "back", if (dir.x < 0) "left", if (dir.x > 0) "right", if (dir.z < 0) "bottom"],
    // keeps an attached child's UP pointing up
    _spin = dir.x == 0 && dir.y == 0 ? 0 : atan2(-dir.y, -dir.x) + 90
  )
  named_anchor(str("inside_", str_join(_names, "_")), center + v_mul(dir, size / 2), -unit(dir), _spin)
];

/** Bin Wall
  A rounded rectangular tube along the bin outline, with inside anchors (see bin_inside_anchors()).
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param units_y Number of grid units in Y direction (1 unit = 42mm)
  @param height Wall height
  @param wall_thickness Wall thickness
*/
module bin_wall(units_x = 1, units_y = 1, height = KL_GRIDFINITY_HEIGHT_UNIT, wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS, anchor = CENTER, spin = 0, orient = UP) {
  _outline = bin_outline(units_x, units_y);
  _inside = [_outline.x - wall_thickness * 2, _outline.y - wall_thickness * 2, height];
  attachable(anchor, spin, orient, size = [_outline.x, _outline.y, height], anchors = bin_inside_anchors(_inside)) {
    tag_scope() diff()
      cuboid([_outline.x, _outline.y, height], rounding = BB_TOP_PART_ROUNDING, except = [BOTTOM, TOP])
        tag("remove") cuboid([_inside.x, _inside.y, height + HR_EPSILON * 2], rounding = BB_TOP_PART_ROUNDING - wall_thickness, except = [BOTTOM, TOP]);
    children();
  }
}

/** Stacking Lip
  The rim on top of a bin that receives the base of a bin stacked onto it.
  Its profile is the baseplate's, cut off at the bin outline and lowered to a flat top. A 45 degree support below runs from the lip's inner edge back to the wall.
  The attachable box spans support and lip, so attach it to a wall's top with overlap = stacking_lip_support_height().
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param units_y Number of grid units in Y direction (1 unit = 42mm)
  @param wall_thickness Thickness of the wall the lip sits on
*/
module stacking_lip(units_x = 1, units_y = 1, wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS, anchor = CENTER, spin = 0, orient = UP) {
  _outline = bin_outline(units_x, units_y);
  _support_height = stacking_lip_support_height(wall_thickness);
  _height = _support_height + KL_GRIDFINITY_STACKING_LIP_HEIGHT;
  attachable(anchor, spin, orient, size = [_outline.x, _outline.y, _height]) {
    tag_scope() diff()
      cuboid([_outline.x, _outline.y, _height], rounding = BB_TOP_PART_ROUNDING, except = [BOTTOM, TOP]) {
        tag("remove") position(BOTTOM) up(_support_height) baseplate_cutout(units_x = units_x, units_y = units_y);
        tag("remove") position(BOTTOM) down(HR_EPSILON)
          prismoid(
            _outline - [1, 1] * wall_thickness * 2, _outline - [1, 1] * KL_GRIDFINITY_STACKING_LIP_DEPTH * 2,
            rounding1 = BB_TOP_PART_ROUNDING - wall_thickness, rounding2 = BB_TOP_PART_ROUNDING - KL_GRIDFINITY_STACKING_LIP_DEPTH,
            h = _support_height + HR_EPSILON, anchor = BOTTOM
          );
      }
    children();
  }
}

/** Top Magnet Islands Layout
  Top magnet islands at the bin base magnet positions next to a wall, as [[x, y], walls, span, label_holes].
  Corner islands hold one magnet, the two magnets on either side of a unit boundary share one island, span is the distance between them along X or Y.
  walls = [left, right, front, back] flags of the walls next to the island, label_holes is true along the back wall, where labels go.
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param units_y Number of grid units in Y direction (1 unit = 42mm)
  @param back Includes the islands along the back wall
  @param front Includes the islands along the front wall
  @param sides Includes the islands along the left and right walls; without back, the corners in side_corners, otherwise the front corners only with front
  @param side_corners Corner rows the side walls take without a back row: -1 front, 1 back
  @param between Includes the islands between the corners
  @param between_back Includes the islands between the corners along the back wall, where label seats need them
*/
function top_magnet_islands_layout(units_x = 1, units_y = 1, back = true, front = false, sides = false, side_corners = [-1, 1], between = true, between_back = undef) =
  let(
    _span = GRIDFINITY_BASE_UNIT - KL_GRIDFINITY_MAGNET_HOLE_SPACING,
    _corner = [for (u = [units_x, units_y]) u * GRIDFINITY_BASE_UNIT / 2 - GRIDFINITY_BASE_UNIT / 2 + KL_GRIDFINITY_MAGNET_HOLE_SPACING / 2],
    _rows = [if (front) -1, if (back) 1],
    _columns = sides ? [-1, 1] : [],
    // corners belong to the magnet rows; side walls without a back row take the corners side_corners allows
    _corner_rows = sides && !back ? side_corners : _rows
  ) concat(
    [for (row = _corner_rows, side = [-1, 1])[[side * _corner.x, row * _corner.y], [side < 0, side > 0, row < 0, row > 0], [0, 0], row > 0 && back]],
    [for (row = _rows, j = [1:1:units_x - 1]) if (row > 0 ? default(between_back, between) : between)[[(j - units_x / 2) * GRIDFINITY_BASE_UNIT, row * _corner.y], [false, false, row < 0, row > 0], [_span, 0], row > 0]],
    [for (column = between ? _columns : [], j = [1:1:units_y - 1])[[column * _corner.x, (j - units_y / 2) * GRIDFINITY_BASE_UNIT], [column < 0, column > 0, false, false], [0, _span], false]]
  );

/** Top Magnet Island Level
  A kl_rounded_stack level of an island part, from its extents around the island centre.
  Corners away from every wall are rounded, the others stay square where the part meets a wall.
  @param walls [left, right, front, back] flags of the walls next to the island
  @param extents [left, right, front, back] distances from the island centre
  @param z Height of the level
  @param rounding Radius of the rounded corners
*/
function top_magnet_island_level(walls, extents, z, rounding) =
  kl_rounded_level(
    [-extents[0], -extents[2]], [extents[1], extents[3]], z,
    // rect() order: X+Y+, X-Y+, X-Y-, X+Y-
    [for (corner = [[1, 3], [0, 3], [0, 2], [1, 2]]) walls[corner[0]] || walls[corner[1]] ? 0 : rounding]
  );

/** Top Magnet Island
  Magnet pockets in one island on a 45 degree cone.
  An island with label holes stands on a base that slopes 45 degrees down to the back wall. Its top takes the label's underside, a vertical hole at the back beside each side of the island away from a wall takes a label pin and runs through the slope, so a broken pin pushes out from below.
  With knobs, an island across a unit boundary carries a knob between its magnets, the baseplate ridge profile up to the stacking lip height.
  Vertical edges away from the walls are rounded.
  Origin at the island's top centre.
  @param walls [left, right, front, back] flags of the walls next to the island
  @param wall_distance Distance from the island centre to the inner wall faces
  @param height Height from the wall top down to the floor, the cone and the base end there
  @param span [x, y] distance between the two magnets of an island across a unit boundary, [0, 0] for one magnet
  @param label_holes Adds the base with the label pin holes, for islands along the back wall
  @param knobs Adds the knob on an island across a unit boundary, for bins with a stacking lip
*/
module top_magnet_island(walls, wall_distance, height, span = [0, 0], label_holes = true, knobs = true) {
  _half = KL_GRIDFINITY_ISLAND_SIZE / 2;
  _chamfer = KL_GRIDFINITY_ISLAND_CHAMFER;
  _rounding = KL_GRIDFINITY_ISLAND_ROUNDING;
  _block = KL_GRIDFINITY_BB_MAGNET_HOLE_DEPTH + KL_GRIDFINITY_ISLAND_WALL_THICKNESS;
  _open = [for (wall = walls) wall ? 0 : 1];  // [left, right, front, back]
  // extents from the centre: the magnet span along the wall, a wall side reaches into the wall
  _core = [for (i = [0:3]) _half + [span.x, span.x, span.y, span.y][i] / 2];
  _wall = wall_distance + HR_EPSILON;
  _island = [for (i = [0:3]) walls[i] ? _wall : _core[i]];

  // island with its top chamfered on the open sides
  tag_scope() diff() {
    kl_rounded_stack([
      top_magnet_island_level(walls, _island, -_block, _rounding),
      top_magnet_island_level(walls, _island, -_chamfer, _rounding),
      top_magnet_island_level(walls, _island - _open * _chamfer, 0, _rounding - _chamfer)
    ]);
    for (pocket = span == [0, 0] ? [[0, 0]] : [-span / 2, span / 2])
      tag("remove") move(pocket) up(HR_EPSILON) cyl(d = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER, h = KL_GRIDFINITY_BB_MAGNET_HOLE_DEPTH + HR_EPSILON, anchor = TOP);
  }
  if (knobs && span != [0, 0]) top_magnet_island_knob(walls, span, _core - _open * _chamfer);
  if (label_holes) {
    _seat = KL_GRIDFINITY_LABEL_SEAT_DEPTH;
    _hole = KL_GRIDFINITY_LABEL_PIN_HOLE;
    _slope_top = _seat + KL_GRIDFINITY_ISLAND_WALL_THICKNESS;
    _hole_gap = KL_GRIDFINITY_ISLAND_CHAMFER;  // island to the hole, leaves it its full lead-in
    _base = _island + [_open[0], _open[1], 0, 0] * (_hole_gap + _hole + KL_GRIDFINITY_ISLAND_WALL_THICKNESS);
    // the slope runs into the back wall or ends at the floor, its rounding shrinks over the last rounding width
    _run = _base[2] + _base[3] - HR_EPSILON;
    _slope = min(height - _slope_top, _run);
    _taper = function (run) top_magnet_island_level(walls, _base - [0, 0, run, 0], -_slope_top - run, min(_rounding, _run - run));
    // a hole with a lead-in at the top, through the slope or down to the floor
    _hole_back = KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET - KL_GRIDFINITY_LABEL_PIN_HOLE_BACK;
    _hole_level = function (x, z, grow) kl_rounded_level([x - grow, _hole_back - _hole - grow], [x + _hole + grow, _hole_back + grow], z);
    tag_scope() diff() {
      kl_rounded_stack([_taper(_slope), if (_slope > _run - _rounding) _taper(_run - _rounding), _taper(0), top_magnet_island_level(walls, _base, -_seat, _rounding)]);
      for (x = [if (_open[0]) -_core[0] - _hole_gap - _hole, if (_open[1]) _core[1] + _hole_gap])
        tag("remove") kl_rounded_stack([_hole_level(x, -height - HR_EPSILON, 0), _hole_level(x, -_seat - _chamfer, 0), _hole_level(x, -_seat + HR_EPSILON, _chamfer + HR_EPSILON)]);
    }
  } else {
    // the cone tapers 45 degrees on every open side and ends where the taper closes, or at the floor
    _cone_closes = [for (axis = [[0, 1], [2, 3]]) let(_taper = _open[axis[0]] + _open[axis[1]]) if (_taper > 0)(_island[axis[0]] + _island[axis[1]]) / _taper];
    _cone_height = min(height - _block, min(_cone_closes));
    if (_cone_height > 0)
      kl_rounded_stack([
        top_magnet_island_level(walls, _island - _open * _cone_height, -_block - _cone_height, max(0, _rounding - _cone_height)),
        top_magnet_island_level(walls, _island, -_block + HR_EPSILON, _rounding)
      ]);
  }
}

/** Top Magnet Island Knob
  The baseplate ridge between the two cells meeting at a unit boundary, up to the stacking lip height, so stacked bins snap to the grid.
  It runs from the island top through the wall to the bin outline and meets the stacking lip without a gap.
  The free end is rounded concentrically over all three profile levels; behind it, the two baseplate cells cut from a block add the baseplate's fillets where the ridge meets the stacking lip.
  Origin at the island's top centre.
  @param walls [left, right, front, back] flags of the walls next to the island, one of them set
  @param span [x, y] distance between the island's two magnets
  @param top [left, right, front, back] extents of the island's flat top
*/
module top_magnet_island_knob(walls, span, top) {
  _wall_top = KL_GRIDFINITY_STACKING_CLEARANCE;
  _along = span.x > 0 ? [1, 1, 0, 0] : [0, 0, 1, 1];  // sides across the ridge
  _wall_side = [walls[1] ? 1 : walls[0] ? -1 : 0, walls[3] ? 1 : walls[2] ? -1 : 0, 0];
  _lower_height = BP_BOTTOM_LIP_HEIGHT + BP_MID_PART_HEIGHT;
  _bottom_width = GRIDFINITY_BASE_UNIT - BP_BOTTOM_LIP_SIDE_LENGTH;
  _mid_width = GRIDFINITY_BASE_UNIT - BP_MID_PART_SIDE_LENGTH;
  _top_width = _mid_width - (KL_GRIDFINITY_STACKING_LIP_HEIGHT - _lower_height) * 2;
  // ridge extents: half its width across, the island top's free end, the bin outline at the wall
  _level = function (width, z) top_magnet_island_level(walls, [for (i = [0:3]) _along[i] == 1 ? width / 2 : walls[i] ? KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET : top[i]], z, width / 2);

  // the ridge profile starts at the wall top, its bottom width reaches down to the island top between the stacked bin's feet
  kl_rounded_stack([
    _level(_bottom_width, -HR_EPSILON), _level(_bottom_width, _wall_top), _level(_mid_width, _wall_top + BP_BOTTOM_LIP_HEIGHT), _level(_mid_width, _wall_top + _lower_height),
    _level(_top_width, _wall_top + KL_GRIDFINITY_STACKING_LIP_HEIGHT)
  ]);
  // the block starts where the rounded end has reached the full ridge width on every level, and on the island top so it leaves the magnet pockets open
  _block = [for (i = [0:3]) _along[i] == 1 ? top[i] : walls[i] ? KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET : top[i] - _bottom_width / 2];
  tag_scope() diff() {
    cuboid(p1 = [-_block[0], -_block[2], _wall_top], p2 = [_block[1], _block[3], _wall_top + KL_GRIDFINITY_STACKING_LIP_HEIGHT]);
    for (side = [-1, 1])
      tag("remove") move((span.x > 0 ? RIGHT : BACK) * side * GRIDFINITY_BASE_UNIT / 2 - _wall_side * KL_GRIDFINITY_MAGNET_HOLE_SPACING / 2) up(_wall_top) baseplate_profile_cutout(anchor = BOTTOM);
  }
}

/** Top Magnet Islands
  Top magnet islands (see top_magnet_island()) laid out by top_magnet_islands_layout(), filling the inside of a bin wall.
  Attach it to a bin wall's "inside_bottom" anchor with BOTTOM.
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param units_y Number of grid units in Y direction (1 unit = 42mm)
  @param height Wall height
  @param wall_thickness Wall thickness
  @param back Islands along the back wall
  @param front Islands along the front wall
  @param sides Islands along the left and right walls
  @param side_corners Corner rows the side walls take without a back row: -1 front, 1 back
  @param between Islands between the corners
  @param between_back Islands between the corners along the back wall, defaults to between
  @param label_holes Back islands carry label pin holes
  @param knobs Islands across unit boundaries carry knobs, for bins with a stacking lip
*/
module top_magnet_islands(units_x = 1, units_y = 1, height = KL_GRIDFINITY_HEIGHT_UNIT, wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS,
  back = true, front = false, sides = false, label_holes = true, knobs = true, anchor = CENTER, spin = 0, orient = UP, side_corners = [-1, 1], between = true, between_back = undef) {
  _outline = bin_outline(units_x, units_y);
  attachable(anchor, spin, orient, size = [_outline.x - wall_thickness * 2, _outline.y - wall_thickness * 2, height]) {
    for (island = top_magnet_islands_layout(units_x, units_y, back, front, sides, side_corners, between, between_back))
      move([island[0].x, island[0].y, height / 2 - KL_GRIDFINITY_STACKING_CLEARANCE])
        top_magnet_island(island[1], KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET - wall_thickness, height - KL_GRIDFINITY_STACKING_CLEARANCE, island[2], island[3] && label_holes, knobs);
    children();
  }
}

/** Label Shelf
  A plain shelf along the back wall, KL_GRIDFINITY_STACKING_CLEARANCE below the wall top, on a 45 degree slope that ends at the floor.
  Attach it to a bin wall's "inside_back" anchor with BACK.
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param height Wall height
  @param wall_thickness Wall thickness
*/
module label_shelf(units_x = 1, height = KL_GRIDFINITY_HEIGHT_UNIT, wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS, anchor = CENTER, spin = 0, orient = UP) {
  _width = bin_outline(units_x, 1).x - wall_thickness * 2 + HR_EPSILON * 2;
  _depth = KL_GRIDFINITY_LABEL_SHELF_DEPTH - wall_thickness + HR_EPSILON;
  _slope = min(height - KL_GRIDFINITY_STACKING_CLEARANCE, _depth + KL_GRIDFINITY_LABEL_SHELF_THICKNESS) - KL_GRIDFINITY_LABEL_SHELF_THICKNESS;
  attachable(anchor, spin, orient, size = [_width, _depth, height]) {
    up(height / 2 - KL_GRIDFINITY_STACKING_CLEARANCE) cuboid([_width, _depth, KL_GRIDFINITY_LABEL_SHELF_THICKNESS], anchor = TOP)
      if (_slope > 0)
        position(BOTTOM + BACK) up(HR_EPSILON)
          prismoid([_width, _depth - _slope], [_width, _depth], h = _slope + HR_EPSILON, shift = [0, -_slope / 2], anchor = TOP + BACK);
    children();
  }
}

/** Label Supports
  Supports under the label plate ends, so the plate rests flat across its full depth.
  Without top magnets one sits at each side wall and unit boundary. They run from the back wall and take the label pins, each unit's two pins in vertical holes that run through the 45 degree slope below, which ends at the floor or the back wall.
  With top magnets the back islands take the pins, and a ledge along each side wall runs from the back wall under the corner island to the label front, on a 45 degree slope down to the wall.
  Their tops sit KL_GRIDFINITY_LABEL_SEAT_DEPTH below the islands' tops.
  Attach it to a bin wall's "inside_back" anchor with BACK.
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param height Wall height
  @param wall_thickness Wall thickness
  @param magnets Side wall ledges for back top magnet islands
*/
module label_supports(units_x = 1, height = KL_GRIDFINITY_HEIGHT_UNIT, wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS, magnets = false, anchor = CENTER, spin = 0, orient = UP) {
  _half = KL_GRIDFINITY_ISLAND_SIZE / 2;
  _rounding = KL_GRIDFINITY_ISLAND_ROUNDING;
  _pin = KL_GRIDFINITY_LABEL_PIN_SIZE;
  _clearance = KL_GRIDFINITY_LABEL_PIN_CLEARANCE;
  _hole = KL_GRIDFINITY_LABEL_PIN_HOLE;
  _inside_x = bin_outline(units_x, 1).x - wall_thickness * 2;
  // from the bin outline to the label front
  _front = magnets ? KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET + _half + KL_GRIDFINITY_LABEL_NOTCH_CLEARANCE + KL_GRIDFINITY_LABEL_DEPTH : KL_GRIDFINITY_LABEL_SHELF_DEPTH;
  _depth = _front - wall_thickness;
  _end = KL_GRIDFINITY_LABEL_END_GAP;
  // from a unit boundary or the bin outline: under the plate ends, or around the pin holes
  _reach = _end + (magnets ? KL_GRIDFINITY_LABEL_LEDGE_OVERLAP : _pin + _clearance + KL_GRIDFINITY_ISLAND_WALL_THICKNESS);
  _top = height / 2 - KL_GRIDFINITY_STACKING_CLEARANCE - KL_GRIDFINITY_LABEL_SEAT_DEPTH;
  _slope_top = KL_GRIDFINITY_ISLAND_WALL_THICKNESS;
  _y = [-_depth / 2, _depth / 2 + HR_EPSILON];  // [front, back], into the back wall
  // the supports' slopes run into the back wall or end at the floor, their rounding shrinks over the last rounding width
  _run = _depth;
  _slope = min(height - KL_GRIDFINITY_STACKING_CLEARANCE - KL_GRIDFINITY_LABEL_SEAT_DEPTH - _slope_top, _run);
  _hole_y = _depth / 2 + wall_thickness - KL_GRIDFINITY_LABEL_PIN_HOLE_BACK;
  _hole_level = function (x, z, grow) kl_rounded_level([x - grow, _hole_y - _hole - grow], [x + _hole + grow, _hole_y + grow], z);

  attachable(anchor, spin, orient, size = [_inside_x, _depth, height]) {
    if (magnets)
      for (side = [-1, 1])
        let(
          _wall = side * (_inside_x / 2 + HR_EPSILON),
          _edge = side * (units_x * GRIDFINITY_BASE_UNIT / 2 - _reach),
          _width = abs(_edge - _wall),
          _ledge_run = _width - HR_EPSILON,
          // tapers 45 degrees into the wall and towards the back, the free front corner's rounding shrinks over the last rounding width, rect() order: X+Y+, X-Y+, X-Y-, X+Y-
          _level = function (inset, z, rounding) let(_inner = _edge + side * inset)
          kl_rounded_level([min(_wall, _inner), _y[0] + inset], [max(_wall, _inner), _y[1]], z, side < 0 ? [0, 0, 0, rounding] : [0, 0, rounding, 0]),
          _taper = function (inset) _level(inset, _top - _slope_top - inset, min(_rounding, _ledge_run - inset))
        ) kl_rounded_stack([_taper(_ledge_run), _taper(_ledge_run - _rounding), _taper(0), _level(0, _top, _rounding)]);
    else tag_scope() diff() {
      for (j = [0:units_x])
        let(
          _boundary = (j - units_x / 2) * GRIDFINITY_BASE_UNIT,
          _x = [max(_boundary - _reach, -_inside_x / 2 - HR_EPSILON), min(_boundary + _reach, _inside_x / 2 + HR_EPSILON)],
          // rect() order: X+Y+, X-Y+, X-Y-, X+Y-, square where a support meets a wall
          _level = function (run, z, rounding) kl_rounded_level([_x[0], _y[0] + run], [_x[1], _y[1]], z, [0, 0, j == 0 ? 0 : rounding, j == units_x ? 0 : rounding]),
          _taper = function (run) _level(run, _top - _slope_top - run, min(_rounding, _run - run))
        ) {
          kl_rounded_stack([_taper(_slope), if (_slope > _run - _rounding) _taper(_run - _rounding), _taper(0), _level(0, _top, _rounding)]);
          // the pins of the units on both sides, holes with a lead-in through the slope or down to the floor
          for (x = [if (j > 0) _boundary - _end - _pin - _clearance, if (j < units_x) _boundary + _end - _clearance])
            tag("remove") kl_rounded_stack([
              _hole_level(x, -height / 2 - HR_EPSILON, 0), _hole_level(x, _top - KL_GRIDFINITY_ISLAND_CHAMFER, 0),
              _hole_level(x, _top + HR_EPSILON, KL_GRIDFINITY_ISLAND_CHAMFER + HR_EPSILON)
            ]);
        }
    }
    children();
  }
}

/** Bin
  A Gridfinity bin: bin base, floor, wall and an optional stacking lip.
  Inside anchors (see bin_inside_anchors()) span from the floor to the top of the wall.
  Total height is units_z * 7mm, plus 3.8mm with the stacking lip.
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param units_y Number of grid units in Y direction (1 unit = 42mm)
  @param units_z Number of height units (1 unit = 7mm, bin base included)
  @param wall_thickness Wall thickness
  @param floor_thickness Floor thickness above the bin base
  @param stacking_lip Adds a stacking lip on top
  @param magnet_holes Adds magnet pockets to the bin base
  @param scoop Adds a rounding along the front bottom edge inside the bin
  @param scoop_radius Scoop radius, limited to the inside height
  @param label Label along the back wall: "none", "fixed" for a plain shelf, or "detachable" for supports that take a label_plate(), top magnets turn a fixed label detachable
  @param top_magnets Magnet islands just below the wall top, at the bin base magnet positions: "none", "back", "front_back", "sides" (with the corners), "corners" or "perimeter"
  @param enforce_on_scoop Keeps the front top magnets with a scoop
  @param debug_colors Colors bin base and floor green, wall blue, stacking lip red, scoop white and shelf, supports or islands charcoal
  With detachable labels, named anchors "label_0" to "label_<units_x - 1>" mark each unit's label seat for label_plate(anchor = "seat").
  Top magnets and labels need bin_top_fits(), lower bins skip them with a warning. Knobs come with the stacking lip.
*/
module bin(units_x = 1, units_y = 1, units_z = 3,
  wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS, floor_thickness = KL_GRIDFINITY_BIN_FLOOR_THICKNESS,
  stacking_lip = true, magnet_holes = false, scoop = false, scoop_radius = KL_GRIDFINITY_BIN_SCOOP_RADIUS,
  label = "none", top_magnets = "none", enforce_on_scoop = false, debug_colors = false,
  anchor = CENTER, spin = 0, orient = UP) {
  assert(is_int(units_z) && units_z >= 1, "units_z must be an integer of at least 1");
  assert(wall_thickness > 0 && wall_thickness < KL_GRIDFINITY_STACKING_LIP_DEPTH, "wall_thickness must be between 0 and the stacking lip depth");
  assert(scoop_radius > 0, "scoop_radius must be positive");
  assert(in_list(top_magnets, KL_GRIDFINITY_TOP_MAGNETS), str("top_magnets must be one of ", KL_GRIDFINITY_TOP_MAGNETS));
  assert(in_list(label, KL_GRIDFINITY_LABELS), str("label must be one of ", KL_GRIDFINITY_LABELS));
  _outline = bin_outline(units_x, units_y);
  _body_height = units_z * KL_GRIDFINITY_HEIGHT_UNIT;
  _height = _body_height + (stacking_lip ? KL_GRIDFINITY_STACKING_LIP_HEIGHT : 0);
  _wall_height = _body_height - BB_HEIGHT - floor_thickness;
  _inside = [_outline.x - wall_thickness * 2, _outline.y - wall_thickness * 2, _wall_height];
  _inside_center = [0, 0, BB_HEIGHT + floor_thickness + _wall_height / 2 - _height / 2];
  _scoop_radius = min(scoop_radius, _wall_height);
  if (scoop && scoop_radius > _wall_height)
    echo(str("WARNING: scoop_radius ", scoop_radius, "mm exceeds the inside height, limited to ", _scoop_radius, "mm"));
  _scoop_color = debug_colors ? HR_WHITE : KL_GRIDFINITY_BIN_PRIMARY_COLOR;
  _top_color = debug_colors ? HR_CHARCOAL : KL_GRIDFINITY_BIN_PRIMARY_COLOR;
  _top_fits = bin_top_fits(units_z, floor_thickness);
  if (!_top_fits && (label != "none" || top_magnets != "none"))
    echo(str("WARNING: top magnets and label shelves need ", KL_GRIDFINITY_TOP_MIN_HEIGHT, "mm from the wall top to the floor, skipped"));
  _walls = bin_top_magnet_walls(top_magnets);
  _islands = _top_fits && top_magnets != "none";
  _back_islands = _islands && _walls[0];
  _label_seats = bin_has_label_seats(units_z, label, top_magnets, floor_thickness);
  _front_islands = _islands && _walls[1] && (!scoop || enforce_on_scoop);
  _side_islands = _islands && _walls[2];
  // side corners follow the rows: the scoop drops the front ones, a label on the back wall the back ones
  _side_corners = [if (!scoop || enforce_on_scoop) -1, if (label == "none") 1];
  _plain_shelf = _top_fits && label == "fixed" && !_label_seats;
  _top_z = _inside_center.z + _wall_height / 2;
  _label_anchors = !_label_seats ? [] : [
    for (i = [0:units_x - 1])
    named_anchor(str("label_", i), [(i - (units_x - 1) / 2) * GRIDFINITY_BASE_UNIT, _outline.y / 2 - KL_GRIDFINITY_STACKING_LIP_DEPTH - KL_TOLERANCE, _top_z - KL_GRIDFINITY_STACKING_CLEARANCE - KL_TOLERANCE], UP)
  ];

  attachable(anchor, spin, orient, size = [_outline.x, _outline.y, _height], anchors = concat(bin_inside_anchors(_inside, _inside_center), _label_anchors)) {
    down(_height / 2) color_this(debug_colors ? HR_GREEN : KL_GRIDFINITY_BIN_PRIMARY_COLOR)
      binbase_with_topplate(units_x, units_y, floor_thickness, magnet_holes = magnet_holes, anchor = BOTTOM)
        attach(TOP, BOTTOM) color_this(debug_colors ? HR_BLUE : KL_GRIDFINITY_BIN_PRIMARY_COLOR) bin_wall(units_x, units_y, _wall_height, wall_thickness) {
          if (stacking_lip)
            attach(TOP, BOTTOM, overlap = stacking_lip_support_height(wall_thickness)) color_this(debug_colors ? HR_RED : KL_GRIDFINITY_BIN_PRIMARY_COLOR) stacking_lip(units_x, units_y, wall_thickness);
          // inside parts stop at the rounded outline, which thin walls leave too little room for in the corners
          tag_scope() diff() {
            tag("remove") color(_top_color) rect_tube(size = _outline + [2, 2], isize = _outline, irounding = BB_TOP_PART_ROUNDING, h = _wall_height + HR_EPSILON * 2, anchor = CENTER);
            // with a stacking lip, the scoop starts from a front wall thickened to the lip's inner edge, so the lip doesn't overhang it
            if (scoop && stacking_lip)
              attach("inside_front", FRONT, overlap = HR_EPSILON) color_this(_scoop_color)
                cuboid([_inside.x + HR_EPSILON * 2, KL_GRIDFINITY_STACKING_LIP_DEPTH - wall_thickness + HR_EPSILON, _wall_height])
                  position(BOTTOM + BACK) color_this(_scoop_color) fillet(l = _inside.x + HR_EPSILON * 2, r = _scoop_radius, orient = RIGHT, spin = 90);
            if (scoop && !stacking_lip)
              position("inside_front_bottom") color_this(_scoop_color) fillet(l = _inside.x + HR_EPSILON * 2, r = _scoop_radius, orient = RIGHT, spin = 90);
            if (_islands)
              attach("inside_bottom", BOTTOM) color_this(_top_color)
                top_magnet_islands(units_x, units_y, _wall_height, wall_thickness, back = _back_islands, front = _front_islands, sides = _side_islands, side_corners = _side_corners, between = _walls[3], between_back = _walls[3] || _label_seats, label_holes = _label_seats, knobs = stacking_lip);
            if (_label_seats)
              attach("inside_back", BACK, overlap = HR_EPSILON) color_this(_top_color) label_supports(units_x, _wall_height, wall_thickness, magnets = _back_islands);
            if (_plain_shelf)
              attach("inside_back", BACK, overlap = HR_EPSILON) color_this(_top_color) label_shelf(units_x, _wall_height, wall_thickness);
          }
        }
    children();
  }
}
