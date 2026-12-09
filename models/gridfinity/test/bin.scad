// Gridfinity - Bin Test
//
// Test file for the bin modules.

include <../lib/label.scad>

// Layout spacing, wide enough to keep the largest case clear of its neighbours
COL = 100;

// Default 1x1x3 bin with stacking lip
bin();

// No stacking lip, flat rim
right(COL)
  bin(stacking_lip = false);

// Lowest bin, the lip support takes up most of the wall
right(COL * 2)
  bin(units_z = 1);

// gridfinity-rebuilt wall thickness with magnets
right(COL * 3)
  bin(wall_thickness = 0.95, magnet_holes = true);

// Multi-unit bin, one lip around the whole outline
right(COL * 4)
  bin(2, 3, 2);

// Debug colors: bin base green, wall blue, stacking lip red
right(COL * 5)
  bin(debug_colors = true);

// Scoop flush with the lip's inner edge
right(COL * 6)
  bin(1, 1, 6, scoop = true, scoop_radius = 21);

// Scoop without lip, radius limited to the inside height with a warning
right(COL * 7)
  bin(1, 1, 2, stacking_lip = false, scoop = true, scoop_radius = 21);

// Inside anchors: blocks on the floor and the left and back walls, a divider along the right bottom edge
right(COL * 8)
  bin(2, 1, 3) {
    attach("inside_bottom", BOTTOM) cuboid(5);
    attach("inside_left", LEFT) cuboid(5);
    attach("inside_back", BACK) cuboid(5);
    position("inside_right_bottom") cuboid([1.2, 10, 10], anchor = RIGHT + BOTTOM);
  }

// Back top magnets: corner islands with an inner label pin hole
right(COL * 9)
  bin(top_magnets = "back");

// Perimeter top magnets on a multi-unit bin: shared islands with a label pin hole on each side
right(COL * 10)
  bin(2, 2, 3, top_magnets = "perimeter", debug_colors = true);

// Perimeter top magnets with scoop: the front row is dropped
right(COL * 11)
  bin(1, 2, 4, top_magnets = "perimeter", scoop = true);

// Perimeter top magnets with scoop, front row enforced
right(COL * 12)
  bin(1, 2, 4, top_magnets = "perimeter", scoop = true, enforce_on_scoop = true);

// Plain label shelf, its slope ends at the floor
right(COL * 13)
  bin(2, 1, 3, label = "fixed", debug_colors = true);

// Plain label shelf in a tall bin, its slope ends at the wall
right(COL * 14)
  bin(1, 1, 6, label = "fixed");

// Fixed label with top magnets turns detachable: islands with pin holes and side wall ledges
right(COL * 15)
  bin(1, 1, 3, label = "fixed", top_magnets = "back");

// Lowest bin with islands and ledges, the slopes and pin holes end at the floor
right(COL * 16)
  bin(1, 1, 2, label = "fixed", top_magnets = "back", wall_thickness = 0.95);

// Detachable label supports without magnets, at the walls and the unit boundary
right(COL * 18)
  bin(2, 1, 3, label = "detachable", debug_colors = true);

// Lowest bin with label supports, the slopes and pin holes end at the floor
right(COL * 19)
  bin(1, 1, 2, label = "detachable", wall_thickness = 0.95);

// 1u bin skips top magnets and shelf with a warning
right(COL * 17)
  bin(1, 1, 1, label = "fixed", top_magnets = "back");

// 2u bin with a thick floor skips the label, the seated pins wouldn't clear the floor
right(COL * 20)
  bin(1, 1, 2, floor_thickness = 3, label = "detachable");

// Thin walls: corner islands, supports and scoop stop at the rounded outline
right(COL * 22)
  bin(2, 2, 3, wall_thickness = 0.95, top_magnets = "perimeter", label = "detachable", scoop = true, enforce_on_scoop = true);

// Flat rim with top magnets: islands without knobs
right(COL * 21)
  bin(2, 1, 3, stacking_lip = false, top_magnets = "back");

// Detachable labels seated: a 2u label with text and a 1u label
back(COL)
  right(COL * 2)
    bin(3, 1, 3, label = "detachable") {
      position("label_0") label_plate(2, "M3 Screws", anchor = "seat");
      position("label_2") label_plate(1, anchor = "seat");
    }

// Detachable labels on back top magnets: a 2u label with text and a 1u label
back(COL)
  right(COL * 4)
    bin(3, 1, 3, label = "detachable", top_magnets = "back") {
      position("label_0") label_plate(2, "M3 Screws", magnets = true, anchor = "seat");
      position("label_2") label_plate(1, magnets = true, anchor = "seat");
    }

// Two bins stacked: the upper base sits in the lower lip
back(COL)
  bin(1, 1, 2)
    position(TOP) down(KL_GRIDFINITY_STACKING_LIP_HEIGHT) bin(1, 1, 2, anchor = BOTTOM);

// Top magnet walls per option: [back, front, sides, between]
assert(bin_top_magnet_walls("back") == [true, false, false, true]);
assert(bin_top_magnet_walls("front_back") == [true, true, false, true]);
assert(bin_top_magnet_walls("sides") == [false, false, true, true]);
assert(bin_top_magnet_walls("corners") == [true, true, false, false]);
assert(bin_top_magnet_walls("perimeter") == [true, true, true, true]);

// Side magnets without a back row take all four corners, front and back rows add no side islands
assert(len(top_magnet_islands_layout(2, 1, back = false, sides = true)) == 4);
assert(len(top_magnet_islands_layout(1, 3, back = false, sides = true)) == 8);
assert(len(top_magnet_islands_layout(1, 3, back = true, front = true)) == 4);
assert(len([for (island = top_magnet_islands_layout(1, 3, back = false, sides = true)) if (island[3]) island]) == 0);
// Side corners follow the rows: without the front (scoop) or the back (label), only the other pair stays
assert(len(top_magnet_islands_layout(2, 1, back = false, sides = true, side_corners = [-1])) == 2);
assert(len(top_magnet_islands_layout(2, 1, back = false, sides = true, side_corners = [])) == 0);
// Corner magnets only: four islands on any bin size; label seats keep the back islands between the corners
assert(len(top_magnet_islands_layout(3, 2, back = true, front = true, between = false)) == 4);
assert(len(top_magnet_islands_layout(3, 2, back = true, front = true, between = false, between_back = true)) == 6);

// Front and back top magnets on a long bin, side magnets on a wide one
back(COL * 2)
  bin(1, 3, 3, top_magnets = "front_back", debug_colors = true);
back(COL * 2) right(COL)
  bin(3, 1, 3, top_magnets = "sides", debug_colors = true);
// Side magnets with a fixed label keep a plain shelf, the label pins need back islands
back(COL * 2) right(COL * 3)
  bin(2, 2, 3, top_magnets = "sides", label = "fixed");
// Side magnets with a scoop and a detachable label: front corners drop for the scoop, back corners for the label
back(COL * 2) right(COL * 5)
  bin(2, 2, 3, top_magnets = "sides", scoop = true, label = "detachable");
// Corner magnets only, the walls between stay free; a detachable label keeps the back islands that seat its middle plate
back(COL * 2) right(COL * 7)
  bin(2, 2, 3, top_magnets = "corners", debug_colors = true);
back(COL * 2) right(COL * 9)
  bin(3, 2, 3, top_magnets = "corners", label = "detachable")
    position("label_1") label_plate(1, magnets = true, anchor = "seat");
