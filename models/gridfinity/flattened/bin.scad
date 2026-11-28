include <BOSL2/std.scad>

/* [Parameters] */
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

/* [Advanced] */
// wall thickness
wall_thickness = 1.2;  // [1.2:1.2mm (default), 0.95:0.95mm (gridfinity-rebuilt)]
// rim on top that receives a stacked bin's base
stacking_lip = true;
// 6x2mm magnet pockets in each cell's bottom corners
magnet_holes = true;

/* [Debug Parameters] */
debug_anchors = false;  // [false,true]
debug_colors = false;   // [false,true]

/* [Hidden] */
// --- from constants.scad ---
HR_EPSILON = 0.01;
PRINTING_LAYER_HEIGHT = 0.2;
BASE_STRENGTH = 2;
HR_YELLOW = "#f7b600";
HR_BLUE = "#0056b3";
HR_RED = "#c41e3a";
HR_GREEN = "#2d7a2e";
HR_WHITE = "#f0f0f0";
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
$fs = $preview ? 0.8 : 0.4;
$fa = $preview ? 6 : 2;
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
module bin(units_x = 1, units_y = 1, units_z = 3,
  wall_thickness = KL_GRIDFINITY_BIN_WALL_THICKNESS, floor_thickness = KL_GRIDFINITY_BIN_FLOOR_THICKNESS,
  stacking_lip = true, magnet_holes = false, scoop = false, scoop_radius = KL_GRIDFINITY_BIN_SCOOP_RADIUS, debug_colors = false,
  anchor = CENTER, spin = 0, orient = UP) {
  assert(is_int(units_z) && units_z >= 1, "units_z must be an integer of at least 1");
  assert(wall_thickness > 0 && wall_thickness < KL_GRIDFINITY_STACKING_LIP_DEPTH, "wall_thickness must be between 0 and the stacking lip depth");
  assert(scoop_radius > 0, "scoop_radius must be positive");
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

  attachable(anchor, spin, orient, size = [_outline.x, _outline.y, _height], anchors = bin_inside_anchors(_inside, _inside_center)) {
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
        }
    children();
  }
}

bin(grid_x, grid_y, grid_z, wall_thickness = wall_thickness, stacking_lip = stacking_lip, magnet_holes = magnet_holes, scoop = scoop, scoop_radius = scoop_radius, debug_colors = debug_colors)
  if (debug_anchors) show_anchors();
