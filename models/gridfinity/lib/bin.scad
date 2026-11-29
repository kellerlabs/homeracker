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
KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET = (GRIDFINITY_BASE_UNIT - KL_GRIDFINITY_MAGNET_HOLE_SPACING - BINBASE_SUBTRACTOR) / 2;  // bin outline to the nearest magnet centers
KL_GRIDFINITY_ISLAND_WALL_THICKNESS = 1.2;                                                                                  // island wall, groove outer wall and groove floor
KL_GRIDFINITY_ISLAND_SIZE = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER + KL_GRIDFINITY_ISLAND_WALL_THICKNESS * 2;
KL_GRIDFINITY_ISLAND_ROUNDING = 1;  // free vertical island edges, grooves, ribs and pads follow it concentrically
KL_GRIDFINITY_LABEL_THICKNESS = 2;
KL_GRIDFINITY_LABEL_DEPTH = 12.8;  // fits 12mm label tape
KL_GRIDFINITY_LABEL_RIB_THICKNESS = 1.2;
KL_GRIDFINITY_LABEL_RIB_HEIGHT = 4;
KL_GRIDFINITY_ISLAND_CHAMFER = KL_BASE_CHAMFER / 2;  // island top, groove lead-in and rib tips, keeps a flat on the 1.2mm walls
KL_GRIDFINITY_LABEL_GROOVE_WIDTH = KL_GRIDFINITY_LABEL_RIB_THICKNESS + KL_TOLERANCE;
KL_GRIDFINITY_LABEL_GROOVE_DEPTH = KL_GRIDFINITY_LABEL_RIB_HEIGHT + KL_TOLERANCE;
KL_GRIDFINITY_LABEL_SEAT_DEPTH = KL_GRIDFINITY_LABEL_THICKNESS + KL_TOLERANCE;                                  // wall top to the label's underside, so stacked bins clear the label
KL_GRIDFINITY_LABEL_SHELF_DEPTH = KL_GRIDFINITY_STACKING_LIP_DEPTH + KL_GRIDFINITY_LABEL_DEPTH + KL_TOLERANCE;  // from the bin outline
KL_GRIDFINITY_LABEL_SHELF_THICKNESS = 1.2;
KL_GRIDFINITY_TOP_MAGNETS = ["none", "back", "perimeter"];

/** Bin Outline
  Outer X/Y size of a bin spanning the given grid units.
*/
function bin_outline(units_x = 1, units_y = 1) = [GRIDFINITY_BASE_UNIT * units_x - BINBASE_SUBTRACTOR, GRIDFINITY_BASE_UNIT * units_y - BINBASE_SUBTRACTOR];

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
  Top magnet islands at the bin base magnet positions next to a wall, as [[x, y], span, walls, grooved].
  Corner islands hold one magnet, the two magnets on either side of a unit boundary share one island, span is the distance between them along X or Y.
  walls = [left, right, front, back] flags of the walls next to the island, grooved is true along the back wall, where labels go.
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param units_y Number of grid units in Y direction (1 unit = 42mm)
  @param back Includes the islands along the back wall
  @param front Includes the islands along the front wall
  @param sides Includes the islands along the left and right walls, the front corners only with front
*/
function top_magnet_islands_layout(units_x = 1, units_y = 1, back = true, front = false, sides = false) =
  let(
    _span = GRIDFINITY_BASE_UNIT - KL_GRIDFINITY_MAGNET_HOLE_SPACING,
    _corner = [for (u = [units_x, units_y]) u * GRIDFINITY_BASE_UNIT / 2 - GRIDFINITY_BASE_UNIT / 2 + KL_GRIDFINITY_MAGNET_HOLE_SPACING / 2],
    _rows = [if (front) -1, if (back) 1],
    _columns = sides ? [-1, 1] : []
  ) concat(
    [for (row = _rows, side = [-1, 1])[[side * _corner.x, row * _corner.y], [0, 0], [side < 0, side > 0, row < 0, row > 0], row > 0]],
    [for (row = _rows, j = [1:1:units_x - 1])[[(j - units_x / 2) * GRIDFINITY_BASE_UNIT, row * _corner.y], [_span, 0], [false, false, row < 0, row > 0], row > 0]],
    [for (column = _columns, j = [1:1:units_y - 1])[[column * _corner.x, (j - units_y / 2) * GRIDFINITY_BASE_UNIT], [0, _span], [column < 0, column > 0, false, false], false]]
  );

/** Top Magnet Island Rounded Edges
  The vertical edges of an island away from any wall, as BOSL2 edges for cuboid() and as [X+Y+, X-Y+, X-Y-, X+Y-] corner flags for prismoid().
  @param walls [left, right, front, back] flags of the walls next to the island
*/
function top_magnet_island_rounded_edges(walls) = [
  for (corner = [[1, 3, BACK + RIGHT], [0, 3, BACK + LEFT], [0, 2, FRONT + LEFT], [1, 2, FRONT + RIGHT]])
  if (!walls[corner[0]] && !walls[corner[1]]) corner[2]
];

function top_magnet_island_rounded_corners(walls) = [for (corner = [[1, 3], [0, 3], [0, 2], [1, 2]]) !walls[corner[0]] && !walls[corner[1]]];

/** Top Magnet Island
  Magnet pockets flush with the wall top in one island on a 45 degree cone. A grooved island sits in a pad with a groove that takes a label rib on every side away from a wall.
  An island across a unit boundary carries a knob between its magnets, the baseplate ridge profile up to the stacking lip height.
  Vertical edges away from the walls are rounded, concentric from the island over the groove to the pad.
  Origin at the island's top centre.
  @param walls [left, right, front, back] flags of the walls next to the island
  @param wall_distance Distance from the island centre to the inner wall faces
  @param height Height from the wall top down to the floor, the cone ends there
  @param span [x, y] distance between the two magnets of an island across a unit boundary, [0, 0] for one magnet
  @param grooved Adds the pad and groove for label ribs
*/
module top_magnet_island(walls, wall_distance, height, span = [0, 0], grooved = true) {
  _half = KL_GRIDFINITY_ISLAND_SIZE / 2;
  _span_half = [span.x / 2, span.x / 2, span.y / 2, span.y / 2];  // [left, right, front, back]
  _groove = KL_GRIDFINITY_LABEL_GROOVE_WIDTH;
  _seat = KL_GRIDFINITY_LABEL_SEAT_DEPTH;
  _groove_bottom = _seat + KL_GRIDFINITY_LABEL_GROOVE_DEPTH;
  _block = (grooved ? _groove_bottom : KL_GRIDFINITY_BB_MAGNET_HOLE_DEPTH) + KL_GRIDFINITY_ISLAND_WALL_THICKNESS;
  _pad_extra = grooved ? _groove + KL_GRIDFINITY_ISLAND_WALL_THICKNESS : 0;
  _pad = _half + _pad_extra;
  _rounding = KL_GRIDFINITY_ISLAND_ROUNDING;
  _pad_rounding = _rounding + _pad_extra;
  _edges = top_magnet_island_rounded_edges(walls);
  // [left, right, front, back] extents from the centre
  _ext = [for (i = [0:3]) walls[i] ? wall_distance + HR_EPSILON : _pad + _span_half[i]];
  _open = [for (wall = walls) wall ? 0 : 1];
  // the island reaches into the walls next to it, no label covers that strip
  _island = [for (i = [0:3]) walls[i] ? _ext[i] : _half + _span_half[i]];
  _groove_ext = [for (i = [0:3]) _half + _span_half[i] + (walls[i] ? 0 : _groove)];
  _cone_size = [_ext[0] + _ext[1], _ext[2] + _ext[3]];
  _cone_taper = [_open[0] + _open[1], _open[2] + _open[3]];
  _cone_height = min(height - _block, min([for (i = [0, 1]) if (_cone_taper[i] > 0) _cone_size[i] / _cone_taper[i]]));
  _cone_top = [(_ext[1] - _ext[0]) / 2, (_ext[3] - _ext[2]) / 2];
  _cone_shift = [(_open[1] - _open[0]) * _cone_height / 2, (_open[3] - _open[2]) * _cone_height / 2];
  _cone_corners = top_magnet_island_rounded_corners(walls);
  _lead_in = KL_GRIDFINITY_ISLAND_CHAMFER;
  _groove_size = [_groove_ext[0] + _groove_ext[1], _groove_ext[2] + _groove_ext[3]];

  tag_scope() diff() {
    if (grooved) tag_scope() diff() {
      cuboid(p1 = [-_ext[0], -_ext[2], -_block], p2 = [_ext[1], _ext[3], -_seat], rounding = _pad_rounding, edges = _edges);
      tag("remove") cuboid(p1 = [-_groove_ext[0], -_groove_ext[2], -_groove_bottom], p2 = [_groove_ext[1], _groove_ext[3], -_seat + HR_EPSILON], rounding = _rounding + _groove, edges = _edges);
      // 45 degree lead-in around the groove, including the ends at a wall
      tag("remove") move([(_groove_ext[1] - _groove_ext[0]) / 2, (_groove_ext[3] - _groove_ext[2]) / 2, -_seat - _lead_in])
        prismoid(
          _groove_size, _groove_size + [2, 2] * (_lead_in + HR_EPSILON), h = _lead_in + HR_EPSILON,
          rounding1 = [for (rounded = _cone_corners) rounded ? _rounding + _groove : 0], rounding2 = [for (rounded = _cone_corners) rounded ? _rounding + _groove + _lead_in + HR_EPSILON : 0], anchor = BOTTOM
        );
    }
    let(_island_p1 = [-_island[0], -_island[2], grooved ? -_groove_bottom - HR_EPSILON : -_block], _island_p2 = [_island[1], _island[3], 0])
      move(_island_p1)
        kl_cuboid(
          _island_p2 - _island_p1, rounding = _rounding, rounding_edges = _edges,
          chamfer = KL_GRIDFINITY_ISLAND_CHAMFER, chamfer_edges = [for (i = [0:3]) if (!walls[i]) TOP + [LEFT, RIGHT, FRONT, BACK][i]], anchor = BOTTOM + LEFT + FRONT
        );
    for (pocket = span == [0, 0] ? [[0, 0]] : [-span / 2, span / 2])
      tag("remove") move(pocket) up(HR_EPSILON) cyl(d = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER, h = KL_GRIDFINITY_BB_MAGNET_HOLE_DEPTH + HR_EPSILON, anchor = TOP);
    // knob: the baseplate ridge between the two cells meeting at the unit boundary, so stacked bins snap to the grid
    // it runs from the island front through the wall to the bin outline, so it meets the stacking lip without a gap; its free end is rounded concentrically over all three profile levels
    // behind the rounded end, the two baseplate cells cut from a block add the baseplate's fillets where the ridge meets the stacking lip
    if (span != [0, 0])
      let(
        _wall_side = [walls[1] ? 1 : walls[0] ? -1 : 0, walls[3] ? 1 : walls[2] ? -1 : 0],
        _front = _half - KL_GRIDFINITY_ISLAND_CHAMFER,
        _length = _front + KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET,
        _top_height = KL_GRIDFINITY_STACKING_LIP_HEIGHT - BP_BOTTOM_LIP_HEIGHT - BP_MID_PART_HEIGHT,
        _mid_width = GRIDFINITY_BASE_UNIT - BP_MID_PART_SIDE_LENGTH,
        _widths = [GRIDFINITY_BASE_UNIT - BP_BOTTOM_LIP_SIDE_LENGTH, _mid_width, _mid_width, _mid_width - _top_height * 2],
        _heights = [BP_BOTTOM_LIP_HEIGHT, BP_MID_PART_HEIGHT, _top_height],
        _bottoms = [0, BP_BOTTOM_LIP_HEIGHT, BP_BOTTOM_LIP_HEIGHT + BP_MID_PART_HEIGHT]
      )
        zrot(atan2(-_wall_side.x, _wall_side.y)) back((_length - _front * 2) / 2)
          for (i = [0:2])
            up(_bottoms[i] - HR_EPSILON)
              prismoid(
                [_widths[i], _length], [_widths[i + 1], _length], h = _heights[i] + HR_EPSILON,
                rounding1 = [0, 0, 1, 1] * _widths[i] / 2, rounding2 = [0, 0, 1, 1] * _widths[i + 1] / 2, anchor = BOTTOM
              );
    if (span != [0, 0])
      let(
        _knob = [for (i = [0:3]) walls[i] ? KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET : _island[i] - KL_GRIDFINITY_ISLAND_CHAMFER],
        _behind_end = (GRIDFINITY_BASE_UNIT - BP_BOTTOM_LIP_SIDE_LENGTH) / 2,
        _wall_side = [walls[1] ? 1 : walls[0] ? -1 : 0, walls[3] ? 1 : walls[2] ? -1 : 0, 0],
        // the block starts where the rounded end has reached the full ridge width on every level
        _start = [for (i = [0:3]) walls[i] || abs(_wall_side[floor(i / 2)]) == 0 ? _knob[i] : _knob[i] - _behind_end]
      )
        tag_scope() diff() {
          cuboid(p1 = [-_start[0], -_start[2], -HR_EPSILON], p2 = [_start[1], _start[3], KL_GRIDFINITY_STACKING_LIP_HEIGHT]);
          for (side = [-1, 1])
            tag("remove") move((span.x > 0 ? RIGHT : BACK) * side * GRIDFINITY_BASE_UNIT / 2 - _wall_side * KL_GRIDFINITY_MAGNET_HOLE_SPACING / 2) baseplate_profile_cutout(anchor = BOTTOM);
        }
    if (_cone_height > 0)
      move([_cone_top.x, _cone_top.y, -_block + HR_EPSILON])
        prismoid(
          _cone_size - _cone_taper * _cone_height, _cone_size, h = _cone_height + HR_EPSILON, shift = _cone_shift,
          rounding1 = [for (rounded = _cone_corners) rounded ? max(0, _pad_rounding - _cone_height) : 0], rounding2 = [for (rounded = _cone_corners) rounded ? _pad_rounding : 0], anchor = TOP
        );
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
*/
module top_magnet_islands(units_x = 1, units_y = 1, height = KL_GRIDFINITY_HEIGHT_UNIT, wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS,
  back = true, front = false, sides = false, anchor = CENTER, spin = 0, orient = UP) {
  _outline = bin_outline(units_x, units_y);
  attachable(anchor, spin, orient, size = [_outline.x - wall_thickness * 2, _outline.y - wall_thickness * 2, height]) {
    for (island = top_magnet_islands_layout(units_x, units_y, back, front, sides))
      move([island[0].x, island[0].y, height / 2])
        top_magnet_island(island[2], KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET - wall_thickness, height, island[1], island[3]);
    children();
  }
}

/** Label Shelf
  A plain shelf along the back wall, flush with the wall top, on a 45 degree slope that ends at the floor.
  Attach it to a bin wall's "inside_back" anchor with BACK.
  @param units_x Number of grid units in X direction (1 unit = 42mm)
  @param height Wall height
  @param wall_thickness Wall thickness
*/
module label_shelf(units_x = 1, height = KL_GRIDFINITY_HEIGHT_UNIT, wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS, anchor = CENTER, spin = 0, orient = UP) {
  _width = bin_outline(units_x, 1).x - wall_thickness * 2 + HR_EPSILON * 2;
  _depth = KL_GRIDFINITY_LABEL_SHELF_DEPTH - wall_thickness + HR_EPSILON;
  _slope = min(height, _depth + KL_GRIDFINITY_LABEL_SHELF_THICKNESS) - KL_GRIDFINITY_LABEL_SHELF_THICKNESS;
  attachable(anchor, spin, orient, size = [_width, _depth, height]) {
    up(height / 2) cuboid([_width, _depth, KL_GRIDFINITY_LABEL_SHELF_THICKNESS], anchor = TOP)
      if (_slope > 0)
        position(BOTTOM + BACK) up(HR_EPSILON)
          prismoid([_width, _depth - _slope], [_width, _depth], h = _slope + HR_EPSILON, shift = [0, -_slope / 2], anchor = TOP + BACK);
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
  @param label_shelf Adds a plain label shelf along the back wall, turned into detachable label islands by top magnets
  @param label_detachable Adds back top magnet islands that take detachable labels (see label_plate())
  @param top_magnets Magnet islands flush with the wall top, at the bin base magnet positions: "none", "back" or "perimeter"
  @param enforce_on_scoop Keeps the front top magnets with a scoop
  @param debug_colors Colors bin base and floor green, wall blue, stacking lip red, scoop white and shelf or islands charcoal
  With back top magnets, named anchors "label_0" to "label_<units_x - 1>" mark each unit's label seat for label_plate(anchor = "seat").
  Top magnets and the label shelf need units_z >= 2, lower bins skip them with a warning.
*/
module bin(units_x = 1, units_y = 1, units_z = 3,
  wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS, floor_thickness = KL_GRIDFINITY_BIN_FLOOR_THICKNESS,
  stacking_lip = true, magnet_holes = false, scoop = false, scoop_radius = KL_GRIDFINITY_BIN_SCOOP_RADIUS,
  label_shelf = false, label_detachable = false, top_magnets = "none", enforce_on_scoop = false, debug_colors = false,
  anchor = CENTER, spin = 0, orient = UP) {
  assert(is_int(units_z) && units_z >= 1, "units_z must be an integer of at least 1");
  assert(wall_thickness > 0 && wall_thickness < KL_GRIDFINITY_STACKING_LIP_DEPTH, "wall_thickness must be between 0 and the stacking lip depth");
  assert(scoop_radius > 0, "scoop_radius must be positive");
  assert(in_list(top_magnets, KL_GRIDFINITY_TOP_MAGNETS), str("top_magnets must be one of ", KL_GRIDFINITY_TOP_MAGNETS));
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
  _top_fits = units_z >= 2;
  if (!_top_fits && (label_shelf || label_detachable || top_magnets != "none"))
    echo("WARNING: top magnets and label shelves need units_z >= 2, skipped");
  _back_islands = _top_fits && (label_detachable || top_magnets != "none");
  _perimeter = _top_fits && top_magnets == "perimeter";
  _front_islands = _perimeter && (!scoop || enforce_on_scoop);
  _plain_shelf = _top_fits && label_shelf && !_back_islands;
  _top_z = _inside_center.z + _wall_height / 2;
  _label_anchors = !_back_islands ? [] : [
    for (i = [0:units_x - 1])
    named_anchor(str("label_", i), [(i - (units_x - 1) / 2) * GRIDFINITY_BASE_UNIT, _outline.y / 2 - KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET + KL_GRIDFINITY_ISLAND_SIZE / 2, _top_z - KL_TOLERANCE], UP)
  ];

  attachable(anchor, spin, orient, size = [_outline.x, _outline.y, _height], anchors = concat(bin_inside_anchors(_inside, _inside_center), _label_anchors)) {
    down(_height / 2) color_this(debug_colors ? HR_GREEN : KL_GRIDFINITY_BIN_PRIMARY_COLOR)
      binbase_with_topplate(units_x, units_y, floor_thickness, magnet_holes, anchor = BOTTOM)
        attach(TOP, BOTTOM) color_this(debug_colors ? HR_BLUE : KL_GRIDFINITY_BIN_PRIMARY_COLOR) bin_wall(units_x, units_y, _wall_height, wall_thickness) {
          if (stacking_lip)
            attach(TOP, BOTTOM, overlap = stacking_lip_support_height(wall_thickness)) color_this(debug_colors ? HR_RED : KL_GRIDFINITY_BIN_PRIMARY_COLOR) stacking_lip(units_x, units_y, wall_thickness);
          // with a stacking lip, the scoop starts from a front wall thickened to the lip's inner edge, so the lip doesn't overhang it
          if (scoop && stacking_lip)
            attach("inside_front", FRONT, overlap = HR_EPSILON) color_this(_scoop_color)
              cuboid([_inside.x + HR_EPSILON * 2, KL_GRIDFINITY_STACKING_LIP_DEPTH - wall_thickness + HR_EPSILON, _wall_height])
                position(BOTTOM + BACK) color_this(_scoop_color) fillet(l = _inside.x + HR_EPSILON * 2, r = _scoop_radius, orient = RIGHT, spin = 90);
          if (scoop && !stacking_lip)
            position("inside_front_bottom") color_this(_scoop_color) fillet(l = _inside.x + HR_EPSILON * 2, r = _scoop_radius, orient = RIGHT, spin = 90);
          if (_back_islands)
            attach("inside_bottom", BOTTOM) color_this(_top_color)
              top_magnet_islands(units_x, units_y, _wall_height, wall_thickness, back = true, front = _front_islands, sides = _perimeter);
          if (_plain_shelf)
            attach("inside_back", BACK, overlap = HR_EPSILON) color_this(_top_color) label_shelf(units_x, _wall_height, wall_thickness);
        }
    children();
  }
}
