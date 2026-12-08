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
