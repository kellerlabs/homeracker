// HomeRacker - Gridfinity Crate
//
// This file is part of HomeRacker implementation by KellerLab.
// It contains the Gridfinity crate, a crate with a baseplate and magnet pockets built into its bottom, with wall extensions, lid and bumper.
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
include <crates.scad>
include <bumper.scad>
include <../../gridfinity/lib/baseplate.scad>
include <../../gridfinity/lib/binbase.scad>
include <../../essentials/lib/kl_fonts.scad>

KL_GRIDFINITY_CRATE_MAGNET_DEPTH = 2.2;                                                                                          // 6x2mm magnets and glue
KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH = 3.8;                                                                                       // leaves 1.2mm between the grid and the lip grooves in the underside
KL_GRIDFINITY_CRATE_MAGNET_FLOOR = KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH - KL_GRIDFINITY_CRATE_MAGNET_DEPTH;                       // below the magnets
KL_GRIDFINITY_CRATE_CLEARANCE = 0.2;                                                                                             // between the bins and the cavity, on the full width
KL_GRIDFINITY_CRATE_GRID_HEIGHT = BP_BOTTOM_LIP_HEIGHT + BP_MID_PART_HEIGHT + BP_TOP_PART_HEIGHT - KL_GRIDFINITY_TOP_EDGE_TRIM;  // leaves 0.25mm above a stacking lip

KL_GRIDFINITY_CRATE_SIZE_MARK_TEXT_SIZE = 6;  // keeps the largest crate's size on the flat part of a cell
KL_GRIDFINITY_CRATE_SIZE_MARK_DEPTH = 3 * PRINTING_LAYER_HEIGHT;

// Station centers in grid units from the middle, for 1 to 7 units
KL_GRIDFINITY_CRATE_STATIONS = [[0], [0], [0], [-1, 1], [-1, 1], [-1.5, 1.5], [-2, 0, 2]];
KL_GRIDFINITY_CRATE_UNITS_MAX = len(KL_GRIDFINITY_CRATE_STATIONS);
KL_GRIDFINITY_CRATE_MID_RIB_SPACING = 2 * GRIDFINITY_BASE_UNIT;  // outer height per automatic rib

/**
 * get_gridfinity_crate_units_z_min
 *
 * Parameters:
 *   bottom_strength (number): Thickness of the bottom, 0 for a wall extension.
 *
 * Returns:
 *   The lowest inner height in 7mm units that has room for the closing stations.
 */
function get_gridfinity_crate_units_z_min(bottom_strength = KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH) =
  ceil((KL_CRATE_STACK_HEIGHT_MIN - bottom_strength) / KL_GRIDFINITY_HEIGHT_UNIT);

/**
 * 📦 gridfinity_crate
 *
 * BOSL2 attachable with the anchors of crate(). All units are inner measurements.
 * The magnet pockets sit in the bottom below the grid, so bins stand on the bottom and use the full inner height.
 * The underside is a bin base grid that nests in the stacking lips of the topmost bins in the crate below.
 *
 * Parameters:
 *   units_x, units_y (int): Grid units of 42mm, 1 to 7.
 *   units_z (int): Inner height in units of 7mm. Too low values grow with a warning.
 *   magnet_holes (bool, default=true): Pockets for 6x2mm magnets in each cell's corners.
 *   mid_ribs (int, default=0): Horizontal ribs, spread evenly between the two rims. 0 for one per 84mm of outer height.
 *   label_slits (bool, default=true): Slits for label plates, on sides of 2 units and more.
 *   size_mark (bool, default=true): Size in grid units, engraved into the underside of the front left cell.
 *
 * Usage:
 *   gridfinity_crate(3, 2, 6);
 *   gridfinity_crate(2, 2, 6) attach("floor", BOTTOM) bin(2, 2, 3);
 */
module gridfinity_crate(units_x = 2, units_y = 2, units_z = 6, magnet_holes = true, mid_ribs = 0, label_slits = true, size_mark = true,
  debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {

  $kl_crate_level = _gridfinity_crate_level();
  _cutouts = str("crate_cutouts_", $kl_crate_level);
  diff(_cutouts) _gridfinity_crate_walls(units_x, units_y, units_z, KL_GRIDFINITY_CRATE_BOTTOM_STRENGTH, mid_ribs, label_slits, debug_colors, anchor, spin, orient) {
    attach("floor", BOTTOM) color(debug_colors ? HR_WHITE : KL_CRATE_PRIMARY_COLOR) _gridfinity_crate_grid(units_x, units_y);
    if (magnet_holes)
      attach("floor", TOP, inside = true, overlap = HR_EPSILON) tag(_cutouts)
        color(debug_colors ? HR_RED : KL_CRATE_PRIMARY_COLOR) _gridfinity_crate_magnets(units_x, units_y);
    if (size_mark)
      align(BOTTOM, inside = true, shiftout = HR_EPSILON) tag(_cutouts)
        color(debug_colors ? HR_WHITE : KL_CRATE_PRIMARY_COLOR) _gridfinity_crate_size_mark(units_x, units_y, units_z);
    align(BOTTOM, inside = true, shiftout = HR_EPSILON) tag(_cutouts)
      color(debug_colors ? HR_GREEN : KL_CRATE_PRIMARY_COLOR) _gridfinity_crate_lip_grooves(units_x, units_y);
    children();
  }
}

/**
 * 🧱 gridfinity_crate_extension
 *
 * BOSL2 attachable with the anchors of crate(). Walls that go on top of a Gridfinity crate and add whole height units.
 *
 * Parameters:
 *   units_x, units_y (int): Grid units of the crate, 1 to 7.
 *   units_z (int, default=6): Height to add in units of 7mm. Too low values grow with a warning.
 *   mid_ribs (int, default=0): Horizontal ribs, spread evenly between the two rims. 0 for one per 84mm of outer height.
 *   label_slits (bool, default=true): Slits for label plates, on sides of 2 units and more.
 *
 * Usage:
 *   gridfinity_crate(3, 2, 6) attach("stack", BOTTOM) gridfinity_crate_extension(3, 2, 6);
 */
module gridfinity_crate_extension(units_x = 2, units_y = 2, units_z = 6, mid_ribs = 0, label_slits = true,
  debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  _gridfinity_crate_walls(units_x, units_y, units_z, 0, mid_ribs, label_slits, debug_colors, anchor, spin, orient) children();
}

// Crate in Gridfinity units, without the grid
module _gridfinity_crate_walls(units_x, units_y, units_z, bottom_strength, mid_ribs, label_slits, debug_colors, anchor, spin, orient) {
  assert(is_int(units_z), "units_z must be an integer");
  _cavity = _gridfinity_crate_cavity(units_x, units_y);
  _height = KL_GRIDFINITY_HEIGHT_UNIT * _crate_limited("units_z", units_z, get_gridfinity_crate_units_z_min(bottom_strength), INF);
  crate([_cavity.x, _cavity.y, _height], bottom_strength = bottom_strength,
    stations_x = _gridfinity_crate_stations(units_x), stations_y = _gridfinity_crate_stations(units_y),
    mid_ribs = mid_ribs == 0 ? floor((_height + bottom_strength) / KL_GRIDFINITY_CRATE_MID_RIB_SPACING) : mid_ribs,
    label_slits = label_slits, debug_colors = debug_colors, anchor = anchor, spin = spin, orient = orient) children();
}

/**
 * 🎩 gridfinity_crate_lid
 *
 * BOSL2 attachable with the anchors of crate_lid(). The underside is a bin base grid that nests in the stacking lips of
 * the topmost bins. Print it upside down, the top gets the print bed's texture.
 *
 * Parameters:
 *   units_x, units_y (int): Grid units of the crate, 1 to 7.
 *   magnet_holes (bool, default=false): Magnet pockets in the underside, for bins with top magnets.
 *
 * Usage:
 *   gridfinity_crate(3, 2, 6) attach("stack", BOTTOM) gridfinity_crate_lid(3, 2);
 */
module gridfinity_crate_lid(units_x = 2, units_y = 2, magnet_holes = false,
  debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  _cavity = _gridfinity_crate_cavity(units_x, units_y);
  $kl_crate_level = _gridfinity_crate_level();
  _cutouts = str("crate_cutouts_", $kl_crate_level);
  diff(_cutouts) crate_lid(_cavity, stations_x = _gridfinity_crate_stations(units_x), stations_y = _gridfinity_crate_stations(units_y),
    debug_colors = debug_colors, anchor = anchor, spin = spin, orient = orient) {
    align(BOTTOM, inside = true, shiftout = HR_EPSILON) tag(_cutouts) {
      color(debug_colors ? HR_GREEN : KL_CRATE_PRIMARY_COLOR) _gridfinity_crate_lip_grooves(units_x, units_y);
      if (magnet_holes) color(debug_colors ? HR_RED : KL_CRATE_PRIMARY_COLOR) _gridfinity_crate_magnets(units_x, units_y);
    }
    children();
  }
}

/**
 * 🛡️ gridfinity_crate_bumper
 *
 * BOSL2 attachable with the anchors of crate_bumper(). Soft TPU bottom for the lowest Gridfinity crate of a stack.
 *
 * Parameters:
 *   units_x, units_y (int): Grid units of the crate, 1 to 7.
 *   shrinkage (number, default=0.3): How much the filament shrinks in percent. 0 shows it on a crate.
 *   grip (number, default=0.2): How much smaller than the rim it is in mm, on each side.
 *
 * Usage:
 *   gridfinity_crate_bumper(3, 2, shrinkage = 0) attach("seat", BOTTOM) gridfinity_crate(3, 2, 6);
 */
module gridfinity_crate_bumper(units_x = 2, units_y = 2, shrinkage = KL_CRATE_BUMPER_SHRINKAGE, grip = KL_CRATE_BUMPER_GRIP,
  debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  crate_bumper(_gridfinity_crate_cavity(units_x, units_y), stations_x = _gridfinity_crate_stations(units_x), stations_y = _gridfinity_crate_stations(units_y),
    shrinkage = shrinkage, grip = grip, debug_colors = debug_colors, anchor = anchor, spin = spin, orient = orient) children();
}

/**
 * get_gridfinity_crate_labels
 *
 * Returns:
 *   One label for each kind of field on a crate, widest first: [widest plate, anchor of the first such field].
 */
function get_gridfinity_crate_labels(units_x, units_y) =
  let(
    _cavity = _gridfinity_crate_cavity(units_x, units_y),
    _labels = [
      for (side = [["front", units_x, _cavity.x], ["right", units_y, _cavity.y]])
      let(_fields = get_crate_label_fields(_gridfinity_crate_stations(side[1]), side[2]))
      for (i = idx(_fields))[quant(_fields[i][1], 0.1), str("label_", side[0], "_", i, "_0")]
    ],
    _widths = [for (label = _labels) label[0]]
  )
  len(_labels) == 0 ? [] : [for (width = reverse(unique(_widths)))[for (label = _labels) if (label[0] == width) label][0]];

/**
 * 🏷️ gridfinity_crate_labels
 *
 * One label plate for each kind of field, laid out for printing beside the longer side of a crate at the origin.
 */
module gridfinity_crate_labels(units_x = 2, units_y = 2, debug_colors = false) {
  _gap = 5;
  _widths = [for (label = get_gridfinity_crate_labels(units_x, units_y)) label[0]];
  _starts = [0, each cumsum([for (width = _widths) width + _gap])];
  _turned = units_y > units_x;
  _crate_depth = min(_gridfinity_crate_cavity(units_x, units_y)) + 2 * KL_CRATE_RIB_DEPTH;
  zrot(_turned ? 90 : 0) for (i = idx(_widths))
    move([_starts[i] - (last(_starts) - _gap) / 2, -_crate_depth / 2 - _gap - KL_CRATE_LABEL_HEIGHT / 2])
      crate_label_plate(_widths[i], debug_colors = debug_colors, anchor = FRONT + LEFT, orient = FRONT);
}

/**
 * 🏷️ gridfinity_crate_label_set
 *
 * One label plate for each kind of field, as a child of the crate or extension. Nothing when its ribs leave no room for labels.
 *
 * Parameters:
 *   units_x, units_y (int): Grid units of the parent.
 *   assembled (bool, default=true): White plates stand in their slits, otherwise they lie beside the parent for printing.
 *
 * Usage:
 *   gridfinity_crate(3, 2, 6) gridfinity_crate_label_set(3, 2);
 */
module gridfinity_crate_label_set(units_x = 2, units_y = 2, assembled = true, debug_colors = false) {
  if ($kl_crate_label_rows > 0) {
    if (assembled)
      for (label = get_gridfinity_crate_labels(units_x, units_y)) attach(label[1], "seat") crate_label_plate(label[0], plate_color = HR_WHITE, debug_colors = debug_colors);
    else position(BOTTOM) gridfinity_crate_labels(units_x, units_y, debug_colors = debug_colors);
  }
}

// How many Gridfinity crates and lids this one is attached to, counting itself. Nested diff() calls need different tags.
function _gridfinity_crate_level() = is_undef($kl_crate_level) ? 1 : $kl_crate_level + 1;

// Inner width and depth in mm
function _gridfinity_crate_cavity(units_x, units_y) =
  assert(is_int(units_x) && is_int(units_y) && min(units_x, units_y) >= 1 && max(units_x, units_y) <= KL_GRIDFINITY_CRATE_UNITS_MAX,
    str("units_x and units_y must be integers from 1 to ", KL_GRIDFINITY_CRATE_UNITS_MAX))
  add_scalar(GRIDFINITY_BASE_UNIT * [units_x, units_y], KL_GRIDFINITY_CRATE_CLEARANCE);

// Station centers in mm for a side
function _gridfinity_crate_stations(units) = GRIDFINITY_BASE_UNIT * KL_GRIDFINITY_CRATE_STATIONS[units - 1];

// The baseplate's grid, reaching into the crate's walls
module _gridfinity_crate_grid(units_x, units_y, anchor = CENTER, spin = 0, orient = UP) {
  _radius = KL_CRATE_CORNER_RADIUS + _KL_CRATE_INSIDE_WALL;
  _height = KL_GRIDFINITY_CRATE_GRID_HEIGHT;
  _outline = add_scalar(_gridfinity_crate_cavity(units_x, units_y), 2 * _KL_CRATE_INSIDE_WALL);
  attachable(anchor, spin, orient, size = [_outline.x, _outline.y, _height]) {
    render(convexity = KL_CRATE_CONVEXITY) difference() {
      kl_rounded_stack([[_outline, _radius, -_height / 2], [_outline, _radius, _height / 2]]);
      down(_height / 2) grid_copies(n = [units_x, units_y], spacing = GRIDFINITY_BASE_UNIT) baseplate_cutout();
    }
    children();
  }
}

// Space around the bin bases on an underside, for the stacking lips of the bins below
module _gridfinity_crate_lip_grooves(units_x, units_y, anchor = CENTER, spin = 0, orient = UP) {
  _cavity = _gridfinity_crate_cavity(units_x, units_y);
  _height = KL_GRIDFINITY_CRATE_GRID_HEIGHT + HR_EPSILON;
  attachable(anchor, spin, orient, size = [_cavity.x, _cavity.y, _height]) {
    render(convexity = KL_CRATE_CONVEXITY) difference() {
      cuboid([_cavity.x, _cavity.y, _height], rounding = KL_CRATE_CORNER_RADIUS, edges = "Z");
      down(_height / 2) binbase(units_x, units_y, anchor = BOTTOM);
    }
    children();
  }
}

/**
 * get_gridfinity_crate_size_mark
 *
 * Returns:
 *   The size of a crate as its underside shows it, such as "6x7x17". Too low heights count as the lowest one that works.
 */
function get_gridfinity_crate_size_mark(units_x, units_y, units_z) = str(units_x, "x", units_y, "x", max(units_z, get_gridfinity_crate_units_z_min()));

// Text in the middle of the front left cell, readable from below with the front of the crate tipped up
module _gridfinity_crate_size_mark(units_x, units_y, units_z, anchor = CENTER, spin = 0, orient = UP) {
  _height = KL_GRIDFINITY_CRATE_SIZE_MARK_DEPTH + HR_EPSILON;
  attachable(anchor, spin, orient, size = [GRIDFINITY_BASE_UNIT * units_x, GRIDFINITY_BASE_UNIT * units_y, _height]) {
    move(-GRIDFINITY_BASE_UNIT / 2 * [units_x - 1, units_y - 1]) xrot(180) linear_extrude(_height, center = true)
      text(get_gridfinity_crate_size_mark(units_x, units_y, units_z), size = KL_GRIDFINITY_CRATE_SIZE_MARK_TEXT_SIZE, font = KL_FONT_BODY, halign = "center", valign = "center");
    children();
  }
}

// Magnet pockets at the bin base's magnet positions
module _gridfinity_crate_magnets(units_x, units_y, anchor = CENTER, spin = 0, orient = UP) {
  _height = KL_GRIDFINITY_CRATE_MAGNET_DEPTH + HR_EPSILON;
  attachable(anchor, spin, orient, size = [GRIDFINITY_BASE_UNIT * units_x, GRIDFINITY_BASE_UNIT * units_y, _height]) {
    render(convexity = KL_CRATE_CONVEXITY) grid_copies(n = [units_x, units_y], spacing = GRIDFINITY_BASE_UNIT)
      grid_copies(n = 2, spacing = KL_GRIDFINITY_MAGNET_HOLE_SPACING)
        cylinder(d = KL_GRIDFINITY_MAGNET_HOLE_DIAMETER, h = _height, center = true);
    children();
  }
}
