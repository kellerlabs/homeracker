// KellerLab Essentials - Rounded Stack
//
// A solid through a stack of rounded rectangles, each pair of neighbouring levels joined by a hull.
// It builds the stepped profiles of print-friendly parts (45 degree slopes, vertical walls, rounded corners)
// from plain 2D paths, so a model with hundreds of copies stays fast to evaluate.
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

/**
 * kl_rounded_level
 *
 * Public, builds one level for kl_rounded_stack from opposite corners, like cuboid(p1, p2).
 *
 * Parameters:
 *   p1 (vector): [x, y] of one corner.
 *   p2 (vector): [x, y] of the opposite corner.
 *   z (number): Height of the level.
 *   rounding (number|list, default=0): Corner radius, or four radii in rect() order [X+Y+, X-Y+, X-Y-, X+Y-].
 *
 * Returns:
 *   A level [size, rounding, z, center].
 */
function kl_rounded_level(p1, p2, z, rounding = 0) = [[abs(p2.x - p1.x), abs(p2.y - p1.y)], rounding, z, (p1 + p2) / 2];

/**
 * kl_path_level
 *
 * Public, builds one level for kl_rounded_stack from a convex 2D path, for outlines a rounded rectangle can't describe.
 *
 * Parameters:
 *   path (list): Convex 2D path.
 *   z (number): Height of the level.
 *
 * Returns:
 *   A level [path, undef, z].
 */
function kl_path_level(path, z) = [path, undef, z];

/**
 * 🥞 kl_rounded_stack
 *
 * Public, a low-level primitive: coordinates are absolute, not attachable.
 * Hulls each pair of neighbouring levels, so a level-to-level segment is a prism or a frustum, and the stack as a whole may step in and out.
 * The segments merge into one mesh, so a stack used as a cutter previews without faces between its segments.
 * Rounded corners stay concentric when neighbouring levels differ by the same inset on both sides, which keeps 45 degree slopes round.
 * Evaluates far faster than rounded BOSL2 cuboids or prismoids: each level is one 2D rect(), the hull runs in the geometry engine,
 * and identical stacks share one cached geometry.
 *
 * Parameters:
 *   levels (list): Levels from bottom to top, each [size, rounding, z] or [size, rounding, z, center], or a kl_path_level().
 *     size is [x, y] or one number, rounding is one radius or four in rect() order [X+Y+, X-Y+, X-Y-, X+Y-], center is [x, y].
 *
 * Usage:
 *   kl_rounded_stack([[30, 2, 0], [32, 3, 1], [32, 3, 5]]);
 *   kl_rounded_stack([kl_rounded_level([0, 0], [10, 6], 0, [0, 0, 1, 1]), kl_rounded_level([0, 0], [10, 6], 4, [0, 0, 1, 1])]);
 */
module kl_rounded_stack(levels) {
  assert(len(levels) >= 2, "kl_rounded_stack: needs at least two levels");
  _rings = [for (level = levels) path3d(is_path(level[0]) ? level[0] : move(default(level[3], [0, 0]), rect(level[0], rounding = level[1])), level[2])];
  render() for (i = [0:len(_rings) - 2])
    hull() polyhedron(points = concat(_rings[i], _rings[i + 1]), faces = [count(len(_rings[i])), count(len(_rings[i + 1]), len(_rings[i]))]);
}
