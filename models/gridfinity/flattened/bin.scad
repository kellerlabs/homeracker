include <BOSL2/std.scad>

/* [Parameters] */
// What to show: the label seated in the bin, or bin and label laid out for printing
part = "assembly";  // [assembly, print]
// x dimensions (in multiples of 42mm)
grid_x = 1;  // [1:1:10]
// y dimensions (in multiples of 42mm)
grid_y = 1;  // [1:1:10]
// height (in multiples of 7mm, bin base included, stacking lip excluded)
grid_z = 3;  // [1:1:20]

/* [Scoop] */
// rounding along the front bottom edge inside the bin
scoop = false;
// scoop radius, limited to the inside height
scoop_radius = 14;  // [7:1:21]

/* [Label] */
// plain shelf along the back wall for stickers or tape, with top magnets it takes detachable labels instead
label_shelf = false;
// back top magnet islands that hold a detachable label, printed face down in front of the bin
label_detachable = false;
// label width in grid units, limited to grid_x, so the maximum fills the bin width
label_units = 10;  // [1:1:10]
// optional text inlaid into the label face, the slicer offers more fonts and options
label_text = "";

/* [Magnets] */
// 6x2mm magnet pockets in each cell's bottom corners
magnet_holes = true;
// magnet pockets flush with the wall top, so bins and lids stacked on top hold magnetically
top_magnets = "none";  // [none, back, perimeter]
// keeps the front top magnets when the scoop is on
enforce_on_scoop = false;

/* [Advanced] */
// wall thickness
wall_thickness = 1.2;  // [1.2:1.2mm (default), 0.95:0.95mm (gridfinity-rebuilt)]
// rim on top that receives a stacked bin's base
stacking_lip = true;

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
// --- from constants.scad ---
HR_EPSILON = 0.01;
KL_TOLERANCE = 0.2;
PRINTING_LAYER_HEIGHT = 0.2;
BASE_STRENGTH = 2;
KL_BASE_CHAMFER = 1;
HR_YELLOW = "#f7b600";
HR_BLUE = "#0056b3";
HR_RED = "#c41e3a";
HR_GREEN = "#2d7a2e";
HR_CHARCOAL = "#333333";
HR_WHITE = "#f0f0f0";
// --- from kl_cuboid.scad ---
KL_CUBOID_SIDES = [FRONT, RIGHT, BACK, LEFT];
KL_CUBOID_VERTICAL_EDGES = [FRONT + RIGHT, RIGHT + BACK, BACK + LEFT, LEFT + FRONT];
KL_CUBOID_CHAMFER_EDGES = [for (face = [TOP, BOTTOM]) each concat([face], [for (side = KL_CUBOID_SIDES) face + side])];
// --- from constants.scad ---
GRIDFINITY_BASE_UNIT = 42;
BINBASE_SUBTRACTOR = 0.5;
KL_GRIDFINITY_HEIGHT_UNIT = 7;
KL_GRIDFINITY_TOP_EDGE_TRIM = PRINTING_LAYER_HEIGHT * 3;
KL_GRIDFINITY_MAGNET_HOLE_DIAMETER = 6.5;
KL_GRIDFINITY_MAGNET_HOLE_SPACING = 26.2;
// --- from binbase.scad ---
BB_BOTTOM_LIP_SIDE_LENGTH = 35.8;
BB_BOTTOM_LIP_ROUNDING = 0.8;
BB_BOTTOM_LIP_HEIGHT = 0.8;
BB_MID_PART_SIDE_LENGTH = 37.2;
BB_MID_PART_ROUNDING = 1.6;
BB_MID_PART_HEIGHT = 1.8;
BB_TOP_PART_SIDE_LENGTH = 41.5;
BB_TOP_PART_ROUNDING = 3.75;
BB_TOP_PART_HEIGHT = 2.15;
BB_HEIGHT = BB_BOTTOM_LIP_HEIGHT + BB_MID_PART_HEIGHT + BB_TOP_PART_HEIGHT;
KL_GRIDFINITY_BB_MAGNET_HOLE_DEPTH = 2 + PRINTING_LAYER_HEIGHT;
// --- from baseplate.scad ---
BP_BOTTOM_LIP_SIDE_LENGTH = 36.3;
BP_BOTTOM_LIP_ROUNDING = 1.15;
BP_BOTTOM_LIP_HEIGHT = 0.7;
BP_MID_PART_SIDE_LENGTH = 37.7;
BP_MID_PART_ROUNDING = 1.85;
BP_MID_PART_HEIGHT = 1.8;
BP_TOP_PART_SIDE_LENGTH = GRIDFINITY_BASE_UNIT;
BP_TOP_PART_ROUNDING = 4;
BP_TOP_PART_HEIGHT = 2.15;
KL_GRIDFINITY_BP_MAGNET_HOLE_DEPTH = 2 + PRINTING_LAYER_HEIGHT * 2;
KL_GRIDFINITY_BP_MAGNET_FLOOR_HEIGHT = 1;
KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT = KL_GRIDFINITY_BP_MAGNET_HOLE_DEPTH + KL_GRIDFINITY_BP_MAGNET_FLOOR_HEIGHT;
KL_GRIDFINITY_BP_MAGNET_PAD_RADIUS = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER / 2 + BASE_STRENGTH;
KL_GRIDFINITY_BP_MAGNET_PUSHOUT_HOLE_DIAMETER = 2;
// --- from bin.scad ---
KL_GRIDFINITY_BIN_WALL_THICKNESS = 1.2;
KL_GRIDFINITY_BIN_FLOOR_THICKNESS = PRINTING_LAYER_HEIGHT * 3;
KL_GRIDFINITY_STACKING_LIP_HEIGHT = 4.4 - KL_GRIDFINITY_TOP_EDGE_TRIM;
KL_GRIDFINITY_STACKING_LIP_DEPTH = 2.6;
KL_GRIDFINITY_BIN_SCOOP_RADIUS = 14;
KL_GRIDFINITY_BIN_PRIMARY_COLOR = HR_YELLOW;
KL_GRIDFINITY_MAGNET_OUTLINE_OFFSET = (GRIDFINITY_BASE_UNIT - KL_GRIDFINITY_MAGNET_HOLE_SPACING - BINBASE_SUBTRACTOR) / 2;
KL_GRIDFINITY_ISLAND_WALL_THICKNESS = 1.2;
KL_GRIDFINITY_ISLAND_SIZE = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER + KL_GRIDFINITY_ISLAND_WALL_THICKNESS * 2;
KL_GRIDFINITY_ISLAND_ROUNDING = 1;
KL_GRIDFINITY_LABEL_THICKNESS = 2;
KL_GRIDFINITY_LABEL_DEPTH = 12.8;
KL_GRIDFINITY_LABEL_RIB_THICKNESS = 1.2;
KL_GRIDFINITY_LABEL_RIB_HEIGHT = 4;
KL_GRIDFINITY_ISLAND_CHAMFER = KL_BASE_CHAMFER / 2;
KL_GRIDFINITY_LABEL_GROOVE_WIDTH = KL_GRIDFINITY_LABEL_RIB_THICKNESS + KL_TOLERANCE;
KL_GRIDFINITY_LABEL_GROOVE_DEPTH = KL_GRIDFINITY_LABEL_RIB_HEIGHT + KL_TOLERANCE;
KL_GRIDFINITY_LABEL_SEAT_DEPTH = KL_GRIDFINITY_LABEL_THICKNESS + KL_TOLERANCE;
KL_GRIDFINITY_LABEL_SHELF_DEPTH = KL_GRIDFINITY_STACKING_LIP_DEPTH + KL_GRIDFINITY_LABEL_DEPTH + KL_TOLERANCE;
KL_GRIDFINITY_LABEL_SHELF_THICKNESS = 1.2;
KL_GRIDFINITY_TOP_MAGNETS = ["none", "back", "perimeter"];
// --- from label.scad ---
KL_GRIDFINITY_LABEL_PLATE_ROUNDING = 2;
KL_GRIDFINITY_LABEL_TEXT_SIZE = 6;
KL_GRIDFINITY_LABEL_TEXT_DEPTH = PRINTING_LAYER_HEIGHT * 5;
KL_GRIDFINITY_LABEL_FONT = "Liberation Sans:style=Bold";
KL_GRIDFINITY_LABEL_PRIMARY_COLOR = HR_CHARCOAL;
KL_GRIDFINITY_LABEL_TEXT_COLOR = HR_WHITE;
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;
// gap between parts on a print plate
plate_gap = 5;  // in mm
function kl_cuboid_chamfered_sides(face, rounding_edges, chamfer_edges) =
  let(
    _requested = [for (side = KL_CUBOID_SIDES) in_list(face, chamfer_edges) || in_list(face + side, chamfer_edges)],
    _rounded = [for (edge = KL_CUBOID_VERTICAL_EDGES) in_list(edge, rounding_edges)]
  )
  _kl_cuboid_chain(_requested, _rounded, 3);
function _kl_cuboid_chain(chamfered, rounded, passes) =
  passes == 0 ? chamfered
  : _kl_cuboid_chain(
    [for (i = [0:3]) chamfered[i] || (rounded[i] && chamfered[(i + 1) % 4]) || (rounded[(i + 3) % 4] && chamfered[(i + 3) % 4])],
    rounded, passes - 1
  );
function _kl_cuboid_outline(size, rounding, rounded, chamfered, grow) =
  let(
    _grow = [for (side_chamfered = chamfered) side_chamfered ? 0 : grow],
    _corner_rounding = [for (i = [1, 2, 3, 0]) rounded[i] ? rounding : 0]
  )
  move(
    [(_grow[1] - _grow[3]) / 2, (_grow[2] - _grow[0]) / 2],
    rect([size.x + _grow[1] + _grow[3], size.y + _grow[0] + _grow[2]], rounding = _corner_rounding)
  );
function kl_cuboid_axis(rounding_edges, chamfer_edges) =
  let(
    _rounding_axes = [for (edge = default(rounding_edges, []))[for (c = edge) c == 0 ? 1 : 0]],
    _face_axes = [for (edge = default(chamfer_edges, [])) if (len([for (c = edge) if (c != 0) c]) == 1)[for (c = edge) abs(c)]]
  )
  len(_rounding_axes) > 0 ? _rounding_axes[0]
  : len(_face_axes) > 0 ? _face_axes[0]
  : UP;
function _kl_cuboid_to_axis_frame(direction, axis) = [for (c = rot(from = axis, to = UP, p = direction)) round(c * 1e6) / 1e6];
module kl_cuboid(size, rounding = 0, rounding_edges, chamfer = 0, chamfer_edges,
  anchor = CENTER, spin = 0, orient = UP) {
  _size = scalar_vec3(size);
  _axis = kl_cuboid_axis(rounding_edges, chamfer_edges);
  for (edge = default(rounding_edges, []))
    assert(
      len([for (c = edge) if (abs(c) == 1) c]) == 2 && [for (c = edge) c == 0 ? 1 : 0] == _axis,
      str("kl_cuboid: rounding_edges must all run along one axis, got ", edge)
    );

  _axis_size = [for (c = _kl_cuboid_to_axis_frame(_size, _axis)) abs(c)];
  _axis_rounding_edges = is_undef(rounding_edges) ? KL_CUBOID_VERTICAL_EDGES : [for (edge = rounding_edges) _kl_cuboid_to_axis_frame(edge, _axis)];
  _axis_chamfer_edges = is_undef(chamfer_edges) ? [TOP, BOTTOM] : [for (edge = chamfer_edges) _kl_cuboid_to_axis_frame(edge, _axis)];
  for (i = idx(_axis_chamfer_edges))
    assert(in_list(_axis_chamfer_edges[i], KL_CUBOID_CHAMFER_EDGES), str("kl_cuboid: chamfer_edges must lie on a face across the rounding axis, got ", chamfer_edges[i]));
  assert(chamfer >= 0 && 2 * chamfer <= _axis_size.z, "kl_cuboid: chamfer must fit the length along the axis");

  _rounding_edges = rounding > 0 ? _axis_rounding_edges : [];
  _rounded = [for (edge = KL_CUBOID_VERTICAL_EDGES) in_list(edge, _rounding_edges)];

  _side_lengths = [_axis_size.x, _axis_size.y, _axis_size.x, _axis_size.y];
  for (i = [0:3])
    assert(
      rounding >= 0 && rounding * ((_rounded[(i + 3) % 4] ? 1 : 0) + (_rounded[i] ? 1 : 0)) <= _side_lengths[i],
      "kl_cuboid: rounding must fit the cross-section"
    );
  _bottom_sides = kl_cuboid_chamfered_sides(BOTTOM, _rounding_edges, _axis_chamfer_edges);
  _top_sides = kl_cuboid_chamfered_sides(TOP, _rounding_edges, _axis_chamfer_edges);
  _grow = 2 * chamfer + 1;

  attachable(anchor = anchor, spin = spin, orient = orient, size = _size) {
    rot(from = UP, to = _axis)
      intersection() {
        linear_sweep(_kl_cuboid_outline(_axis_size, rounding, _rounded, [true, true, true, true], 0), height = _axis_size.z, center = true);

        offset_sweep(
          _kl_cuboid_outline(_axis_size, rounding, _rounded, _bottom_sides, _grow), height = _axis_size.z,
          bottom = chamfer > 0 && any(_bottom_sides) ? os_chamfer(width = chamfer) : undef,
          anchor = "origin"
        );
        offset_sweep(
          _kl_cuboid_outline(_axis_size, rounding, _rounded, _top_sides, _grow), height = _axis_size.z,
          top = chamfer > 0 && any(_top_sides) ? os_chamfer(width = chamfer) : undef,
          anchor = "origin"
        );
      }
    children();
  }
}
module binbase_cell(magnet_holes = false) {

  difference() {
    prismoid(BB_BOTTOM_LIP_SIDE_LENGTH, BB_MID_PART_SIDE_LENGTH, rounding1 = BB_BOTTOM_LIP_ROUNDING, rounding2 = BB_MID_PART_ROUNDING, h = BB_BOTTOM_LIP_HEIGHT)
      attach(TOP, BOTTOM) cuboid([BB_MID_PART_SIDE_LENGTH, BB_MID_PART_SIDE_LENGTH, BB_MID_PART_HEIGHT], rounding = BB_MID_PART_ROUNDING, except = [BOTTOM, TOP])
        attach(TOP, BOTTOM) prismoid(BB_MID_PART_SIDE_LENGTH, BB_TOP_PART_SIDE_LENGTH, rounding1 = BB_MID_PART_ROUNDING, rounding2 = BB_TOP_PART_ROUNDING, h = BB_TOP_PART_HEIGHT);
    if (magnet_holes)
      grid_copies(n = 2, spacing = KL_GRIDFINITY_MAGNET_HOLE_SPACING)
        down(HR_EPSILON) cyl(d = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER, h = KL_GRIDFINITY_BB_MAGNET_HOLE_DEPTH + HR_EPSILON, anchor = BOTTOM);
  }
}
module binbase(units_x = 1, units_y = 1, magnet_holes = false, anchor = CENTER, spin = 0, orient = UP) {
  assert(is_int(units_x), "units_x must be an integer");
  assert(is_int(units_y), "units_y must be an integer");
  assert(units_x >= 1, "units_x must be at least 1");
  assert(units_y >= 1, "units_y must be at least 1");
  basebin_dimensions = [GRIDFINITY_BASE_UNIT * units_x - BINBASE_SUBTRACTOR, GRIDFINITY_BASE_UNIT * units_y - BINBASE_SUBTRACTOR, BB_HEIGHT];

  attachable(anchor, spin, orient, size = basebin_dimensions) {
    down(BB_HEIGHT / 2) grid_copies(n = [units_x, units_y], spacing = GRIDFINITY_BASE_UNIT)
      binbase_cell(magnet_holes);
    children();
  }
}
module binbase_with_topplate(units_x = 1, units_y = 1, topplate_thickness = 2, magnet_holes = false, anchor = CENTER, spin = 0, orient = UP) {

  length_x = GRIDFINITY_BASE_UNIT * units_x - BINBASE_SUBTRACTOR;
  length_y = GRIDFINITY_BASE_UNIT * units_y - BINBASE_SUBTRACTOR;
  height_total = BB_HEIGHT + topplate_thickness;

  attachable(anchor, spin, orient, size = [length_x, length_y, height_total]) {
    down(height_total / 2)
      binbase(units_x, units_y, magnet_holes, anchor = BOTTOM)
        attach(TOP, BOTTOM)
          cuboid([length_x, length_y, topplate_thickness],
            rounding = BB_TOP_PART_ROUNDING, except = [BOTTOM, TOP]);
    children();
  }
}
module baseplate_profile_cutout(units_x = 1, units_y = 1, anchor = BOTTOM, spin = 0, orient = UP) {
  _grow = [GRIDFINITY_BASE_UNIT * (units_x - 1), GRIDFINITY_BASE_UNIT * (units_y - 1)];
  _bottom_lip_size = [BP_BOTTOM_LIP_SIDE_LENGTH, BP_BOTTOM_LIP_SIDE_LENGTH] + _grow;
  _mid_part_size = [BP_MID_PART_SIDE_LENGTH, BP_MID_PART_SIDE_LENGTH] + _grow;
  _top_part_size = [BP_TOP_PART_SIDE_LENGTH, BP_TOP_PART_SIDE_LENGTH] + _grow;
  _lower_height = BP_BOTTOM_LIP_HEIGHT + BP_MID_PART_HEIGHT;
  _height = _lower_height + BP_TOP_PART_HEIGHT;
  attachable(anchor, spin, orient, size = [_top_part_size.x, _top_part_size.y, _height]) {
    down(_height / 2) {

      hull() prismoid(_bottom_lip_size, _mid_part_size, rounding1 = BP_BOTTOM_LIP_ROUNDING, rounding2 = BP_MID_PART_ROUNDING, h = BP_BOTTOM_LIP_HEIGHT, anchor = BOTTOM)
        attach(TOP, BOTTOM) cuboid([_mid_part_size.x, _mid_part_size.y, BP_MID_PART_HEIGHT + HR_EPSILON], rounding = BP_MID_PART_ROUNDING, except = [BOTTOM, TOP]);
      up(_lower_height) prismoid(_mid_part_size, _top_part_size, rounding1 = BP_MID_PART_ROUNDING, rounding2 = BP_TOP_PART_ROUNDING, h = BP_TOP_PART_HEIGHT, anchor = BOTTOM);
    }
    children();
  }
}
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
module baseplate_magnet_layer_cutout(anchor = CENTER, spin = 0, orient = UP) {
  attachable(anchor, spin, orient, size = [BP_BOTTOM_LIP_SIDE_LENGTH, BP_BOTTOM_LIP_SIDE_LENGTH, KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT]) {

    down(KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT / 2 + HR_EPSILON)
      linear_extrude(KL_GRIDFINITY_BP_MAGNET_LAYER_HEIGHT + HR_EPSILON * 2, convexity = 10) polygon(baseplate_magnet_opening());
    children();
  }
}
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

    baseplate_profile_cutout(units_x, units_y)
      position(BOTTOM)
        linear_extrude(HR_EPSILON * 2, center = true)
          polygon(rect([BP_BOTTOM_LIP_SIDE_LENGTH + GRIDFINITY_BASE_UNIT * (units_x - 1), BP_BOTTOM_LIP_SIDE_LENGTH + GRIDFINITY_BASE_UNIT * (units_y - 1)], rounding = BP_BOTTOM_LIP_ROUNDING));
  }
}
function bin_outline(units_x = 1, units_y = 1) = [GRIDFINITY_BASE_UNIT * units_x - BINBASE_SUBTRACTOR, GRIDFINITY_BASE_UNIT * units_y - BINBASE_SUBTRACTOR];
function stacking_lip_support_height(wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS) = KL_GRIDFINITY_STACKING_LIP_DEPTH - wall_thickness;
function bin_inside_anchors(size, center = [0, 0, 0]) = [
  for (dir = [FRONT, BACK, LEFT, RIGHT, BOTTOM, FRONT + BOTTOM, BACK + BOTTOM, LEFT + BOTTOM, RIGHT + BOTTOM])
  let(
    _names = [if (dir.y < 0) "front", if (dir.y > 0) "back", if (dir.x < 0) "left", if (dir.x > 0) "right", if (dir.z < 0) "bottom"],

    _spin = dir.x == 0 && dir.y == 0 ? 0 : atan2(-dir.y, -dir.x) + 90
  )
  named_anchor(str("inside_", str_join(_names, "_")), center + v_mul(dir, size / 2), -unit(dir), _spin)
];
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
function top_magnet_island_rounded_edges(walls) = [
  for (corner = [[1, 3, BACK + RIGHT], [0, 3, BACK + LEFT], [0, 2, FRONT + LEFT], [1, 2, FRONT + RIGHT]])
  if (!walls[corner[0]] && !walls[corner[1]]) corner[2]
];
function top_magnet_island_rounded_corners(walls) = [for (corner = [[1, 3], [0, 3], [0, 2], [1, 2]]) !walls[corner[0]] && !walls[corner[1]]];
module top_magnet_island(walls, wall_distance, height, span = [0, 0], grooved = true) {
  _half = KL_GRIDFINITY_ISLAND_SIZE / 2;
  _span_half = [span.x / 2, span.x / 2, span.y / 2, span.y / 2];
  _groove = KL_GRIDFINITY_LABEL_GROOVE_WIDTH;
  _seat = KL_GRIDFINITY_LABEL_SEAT_DEPTH;
  _groove_bottom = _seat + KL_GRIDFINITY_LABEL_GROOVE_DEPTH;
  _block = (grooved ? _groove_bottom : KL_GRIDFINITY_BB_MAGNET_HOLE_DEPTH) + KL_GRIDFINITY_ISLAND_WALL_THICKNESS;
  _pad_extra = grooved ? _groove + KL_GRIDFINITY_ISLAND_WALL_THICKNESS : 0;
  _pad = _half + _pad_extra;
  _rounding = KL_GRIDFINITY_ISLAND_ROUNDING;
  _pad_rounding = _rounding + _pad_extra;
  _edges = top_magnet_island_rounded_edges(walls);

  _ext = [for (i = [0:3]) walls[i] ? wall_distance + HR_EPSILON : _pad + _span_half[i]];
  _open = [for (wall = walls) wall ? 0 : 1];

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
function label_plate_width(units = 1) = bin_outline(units, 1).x - (KL_GRIDFINITY_STACKING_LIP_DEPTH + KL_TOLERANCE) * 2;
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

  _segments = concat([[_islands[0], _islands[0]]], [for (j = [1:1:units - 1])[_islands[j * 2 - 1], _islands[j * 2]]], [[last(_islands), last(_islands)]]);
  _text_y = -_depth / 2 + KL_GRIDFINITY_LABEL_DEPTH / 2;
  _seat = named_anchor("seat", [-(units - 1) / 2 * GRIDFINITY_BASE_UNIT, _depth / 2, _top], UP);

  attachable(anchor, spin, orient, size = [_width, _depth, _height], anchors = [_seat]) {
    color_this(debug_colors ? HR_YELLOW : KL_GRIDFINITY_LABEL_PRIMARY_COLOR) tag_scope() diff() {

      up(_bottom) kl_cuboid(
        [_width, _depth, _thickness], rounding = KL_GRIDFINITY_LABEL_PLATE_ROUNDING, rounding_edges = [FRONT + LEFT, FRONT + RIGHT],
        chamfer = KL_BASE_CHAMFER, chamfer_edges = [TOP + FRONT, TOP + BACK], anchor = BOTTOM
      );
      for (k = idx(_segments))
        let(
          _segment = _segments[k], _left = k > 0, _right = k < len(_segments) - 1, _rib_bottom = _bottom - KL_GRIDFINITY_LABEL_RIB_HEIGHT,

          _edges = top_magnet_island_rounded_edges([!_left, !_right, false, true])
        ) {

          tag("remove") cuboid(
            p1 = [_left ? _segment[0] - _notch : -_width / 2 - HR_EPSILON, _island_y - _notch, _rib_bottom - HR_EPSILON],
            p2 = [_right ? _segment[1] + _notch : _width / 2 + HR_EPSILON, _depth / 2 + HR_EPSILON, _top + HR_EPSILON],
            rounding = _rounding + _clearance, edges = _edges
          );
          let(
            _notch_p1 = [_left ? _segment[0] - _notch : -_width / 2 - HR_EPSILON, _island_y - _notch],
            _notch_p2 = [_right ? _segment[1] + _notch : _width / 2 + HR_EPSILON, _depth / 2 + HR_EPSILON],
            _corners = [false, false, _left, _right]
          )
            tag("remove") move(concat((_notch_p1 + _notch_p2) / 2, [_top - KL_BASE_CHAMFER]))
              prismoid(
                _notch_p2 - _notch_p1, _notch_p2 - _notch_p1 + [2, 2] * (KL_BASE_CHAMFER + HR_EPSILON), h = KL_BASE_CHAMFER + HR_EPSILON,
                rounding1 = [for (rounded = _corners) rounded ? _rounding + _clearance : 0], rounding2 = [for (rounded = _corners) rounded ? _rounding + _clearance + KL_BASE_CHAMFER + HR_EPSILON : 0], anchor = BOTTOM
              );

          let(
            _rib_p1 = [_left ? _segment[0] - _notch - _rib : _segment[0] - _half + _rounding, _island_y - _notch - _rib, _rib_bottom],
            _rib_p2 = [_right ? _segment[1] + _notch + _rib : _segment[1] + _half - _rounding, _island_y + _half - _clearance, _bottom + HR_EPSILON]
          )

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
module label_text_2d(text, width, center_y) {
  intersection() {
    back(center_y) text(text, size = KL_GRIDFINITY_LABEL_TEXT_SIZE, font = KL_GRIDFINITY_LABEL_FONT, halign = "center", valign = "center");
    back(center_y) square([width, KL_GRIDFINITY_LABEL_DEPTH], center = true);
  }
}

bin(
  grid_x, grid_y, grid_z, wall_thickness = wall_thickness, stacking_lip = stacking_lip, magnet_holes = magnet_holes, scoop = scoop, scoop_radius = scoop_radius,
  label_shelf = label_shelf, label_detachable = label_detachable, top_magnets = top_magnets, enforce_on_scoop = enforce_on_scoop, debug_colors = debug_colors
) {
  if (debug_anchors) show_anchors();
  if (grid_z >= 2 && (label_detachable || (label_shelf && top_magnets != "none"))) {
    if (part == "assembly")
      position("label_0") label_plate(min(label_units, grid_x), label_text, debug_colors = debug_colors, anchor = "seat");
    else
      position(FRONT + BOTTOM) fwd(plate_gap)
        label_plate(min(label_units, grid_x), label_text, debug_colors = debug_colors, orient = DOWN, anchor = TOP + BACK);
  }
}
