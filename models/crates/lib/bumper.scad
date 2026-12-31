// HomeRacker - Crate Bumper Library
//
// This file is part of HomeRacker implementation by KellerLab.
// It contains the bumper: a soft TPU bottom that snaps over the bottom rim of a crate.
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

KL_CRATE_BUMPER_PRIMARY_COLOR = HR_RED;

KL_CRATE_BUMPER_FLOOR_STRENGTH = 3;
KL_CRATE_BUMPER_WALL_STRENGTH = 1.6;
KL_CRATE_BUMPER_LIP = 1;          // how far it reaches over the rim
KL_CRATE_BUMPER_GRIP = 0.2;       // how much smaller than the rim it is, on each side
KL_CRATE_BUMPER_SHRINKAGE = 0.3;  // percent, measured on TPU for AMS
KL_CRATE_BUMPER_CHAMFER = 0.8;    // at the bottom
KL_CRATE_BUMPER_TOP_CHAMFER = 0.6;
KL_CRATE_BUMPER_STATION_GAP = 0.5;  // between the lip and a closing station, on each side

_KL_CRATE_BUMPER_RIM_TOP = KL_CRATE_SINK + KL_CRATE_RIM_STRENGTH;  // the lip starts here, above the crate's bottom face
_KL_CRATE_BUMPER_LIP_Z = _KL_CRATE_BUMPER_RIM_TOP + KL_CRATE_BUMPER_LIP;
_KL_CRATE_BUMPER_TOP = _KL_CRATE_BUMPER_LIP_Z + 0.9;
KL_CRATE_BUMPER_HEIGHT = KL_CRATE_BUMPER_FLOOR_STRENGTH + _KL_CRATE_BUMPER_TOP;

/**
 * 🛡️ crate_bumper
 *
 * BOSL2 attachable. Soft bottom that snaps over the bottom rim of the lowest crate. Print it as it stands, in TPU.
 * It is printed larger by the filament's shrinkage. Set shrinkage to 0 to show it on a crate.
 *
 * Parameters:
 *   size_inner (vector): [x, y] of the crate's cavity.
 *   stations_x, stations_y (int|list, default=0): Closing stations, the same as on the crate.
 *   shrinkage (number, default=0.3): How much the filament shrinks in percent.
 *   grip (number, default=0.2): How much smaller than the rim it is in mm, on each side. More holds tighter.
 *
 * Anchors:
 *   "seat": where the BOTTOM of the crate goes.
 *
 * Usage:
 *   crate_bumper([84, 84], shrinkage = 0) attach("seat", BOTTOM) crate([84, 84, 82]);
 */
module crate_bumper(size_inner = [84, 84], stations_x = 0, stations_y = 0, shrinkage = KL_CRATE_BUMPER_SHRINKAGE, grip = KL_CRATE_BUMPER_GRIP,
  debug_colors = false, anchor = CENTER, spin = 0, orient = UP) {
  _size_inner = _crate_footprint(size_inner);
  _sides = _crate_sides(_size_inner, stations_x, stations_y);
  _scale = 1 / (1 - shrinkage / 100);
  _rim = KL_CRATE_RIB_DEPTH - grip;
  _outside = _rim + KL_CRATE_BUMPER_WALL_STRENGTH;
  _lip = KL_CRATE_RIB_DEPTH - KL_CRATE_BUMPER_LIP;
  _shell = [
    [_outside - KL_CRATE_BUMPER_CHAMFER, -KL_CRATE_BUMPER_FLOOR_STRENGTH],
    [_outside, KL_CRATE_BUMPER_CHAMFER - KL_CRATE_BUMPER_FLOOR_STRENGTH],
    [_outside, _KL_CRATE_BUMPER_TOP - KL_CRATE_BUMPER_TOP_CHAMFER],
    [_outside - KL_CRATE_BUMPER_TOP_CHAMFER, _KL_CRATE_BUMPER_TOP]
  ];
  // the crate's bottom rim, then the lip's tip and a slope that leads the crate in
  _inside = [
    [_KL_CRATE_SEAT_DEPTH - KL_TOLERANCE, 0],
    [_rim, KL_CRATE_SINK + _KL_CRATE_BOTTOM_RIM_SEAT],
    [_rim, _KL_CRATE_BUMPER_RIM_TOP],
    [_lip, _KL_CRATE_BUMPER_LIP_Z],
    [_lip, _KL_CRATE_BUMPER_LIP_Z + 0.3],
    [_lip + 0.8, _KL_CRATE_BUMPER_LIP_Z + 1.1]
  ];
  _size = [each _scale * add_scalar(_size_inner, 2 * _outside), KL_CRATE_BUMPER_HEIGHT];
  attachable(anchor, spin, orient, size = _size, anchors = [named_anchor("seat", [0, 0, KL_CRATE_BUMPER_FLOOR_STRENGTH - _size.z / 2], UP)]) {
    color(debug_colors ? HR_BLUE : KL_CRATE_BUMPER_PRIMARY_COLOR) up(KL_CRATE_BUMPER_FLOOR_STRENGTH - _size.z / 2) scale([_scale, _scale, 1])
      render(convexity = KL_CRATE_CONVEXITY) difference() {
        kl_rounded_stack(_crate_levels(_size_inner, _shell));
        kl_rounded_stack(_crate_levels(_size_inner, _inside));
        for (side = _sides, position = side[2])
          move(position + v_mul(side[0], point3d(_size_inner)) / 2) zrot(side[3]) up(_KL_CRATE_BUMPER_RIM_TOP) _crate_bumper_station_gap(_rim);
      }
    children();
  }
}

// Interrupts the lip at a closing station, y = 0 is the cavity. The lip runs out at 45 degrees.
module _crate_bumper_station_gap(rim) {
  _half = KL_CRATE_STATION_WIDTH / 2 + KL_CRATE_BUMPER_STATION_GAP;
  _depth = 3;
  linear_extrude(_KL_CRATE_BUMPER_TOP)
    polygon([[-_half, -rim], [_half, -rim], [_half + _depth, _depth - rim], [-_half - _depth, _depth - rim]]);
}
