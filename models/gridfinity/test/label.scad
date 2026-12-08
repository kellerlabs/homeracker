// Gridfinity - Label Test
//
// Test file for the label plate.

include <../lib/label.scad>

// Layout spacing, wide enough to keep the largest case clear of its neighbours
COL = 140;

// Blank 1u label
label_plate();

// 1u label with text
right(COL)
  label_plate(1, "M3x8");

// 3u label with text that gets cut off at the edges
right(COL * 2)
  label_plate(3, "This text is far too long for the label, it gets cut off");

// Debug colors: plate yellow, pins red
right(COL * 3)
  label_plate(2, "Debug", debug_colors = true);

// Print orientation, face down
back(COL)
  label_plate(2, "Face down", orient = DOWN, anchor = TOP);

// Labels for bins with back top magnets: notches over the islands
back(COL)
  right(COL)
    label_plate(1, "M3x8", magnets = true);
back(COL)
  right(COL * 2)
    label_plate(3, "Magnets", magnets = true, debug_colors = true);

// Pins widened for a filament that prints loose fits, and narrowed for one that prints tight fits
back(COL * 2)
  label_plate(2, "Wider pins", pin_adjust = 0.15, debug_colors = true);
back(COL * 2)
  right(COL)
    label_plate(2, "Narrower pins", magnets = true, pin_adjust = -0.3, debug_colors = true);
