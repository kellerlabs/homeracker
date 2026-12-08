# 📋 Hold Detachable Bin Labels on Pins

## 📌 Status

**Accepted**: 2026-11-29

## 🤔 Context

- Gridfinity bins carry labels on a shelf at the top of the back wall, just below the stacking lip. The [spec](https://www.printables.com/model/417152-gridfinity-specification) fixes neither size nor shape. Labels stuck on the shelf can't be swapped.
- The gridfinity bin in [bin.scad](../../models/gridfinity/lib/bin.scad) should take detachable labels that fit anywhere along a wall and can span several grid units.
- Magnets in the bin base already pair with the baseplate. Magnets at the same XY positions on top of a bin let stacked bins and lids hold too.

## 🔧 Decision

- **Top magnets**: magnet pockets at the bin base magnet positions next to a wall, so the wall top acts like a baseplate. Islands, label supports and shelves sit 0.8mm (four layers) below the wall top, since a stacked bin's feet reach 0.35mm below it and test prints still rested on islands three layers down. Corner magnets sit in their own island, the two magnets on either side of a unit boundary share one, so every cone ends at a wall and prints without support. Cones are 45° and end at the floor when the bin is too low.
- **Knobs**: with a stacking lip, each shared island carries the baseplate ridge between its two magnets, cut to the stacking lip height with a rounded free end. The stacking lip only locates a bin of the same size, the knobs also hold smaller bins on the grid.
- **Labels and magnets are independent**: `label` offers `detachable` (the default), `fixed` and `none`, `top_magnets` offers `none`, `back` and `perimeter`. A fixed label with top magnets turns detachable, since the back islands take the shelf's place.
- **Vertical pins hold the label**: each unit holds a 2mm plate with two 4.8 × 4.8 × 4mm pins at its back edge in vertical 5mm holes, so the plate drops in from the top. That leaves 0.1mm per side. The pins' vertical edges are rounded 2mm, which keeps bulging corners out of the square holes, and their tips are chamfered 1mm to guide them in. Filaments print fits differently: `pin_adjust` on the label widens or narrows the pins, checked with a fit test part that prints the label and a 4mm slice of the bin. The holes stay the same in every bin, so a label is the only part to reprint and fits any bin. The holes run through the 45° slope below, so a broken pin pushes out from below; in low bins the slope reaches the floor first and they end there. Plates span one or more units.
- **Without magnets**: a label support at each side wall and unit boundary reaches under the plate ends, from the back wall to the plate's front, and holds the pin holes of the units on both sides. The plate is 12.8mm deep, which fits 12mm tape, and rests on the supports. The gaps between supports leave room for a finger to lift it.
- **With back magnets**: the plate sits over the islands with a notch for each, 12.8mm of label in front of them, the pins beside each island on the side facing the unit's centre, 0.6mm from it, so each hole keeps its full lead-in. A ledge along each side wall runs from the back wall under the corner island to the plate's front, tapering 45° towards the wall and the back, and reaches 2mm under the plate ends. A plate that reaches neither side wall rests on the island bases alone and may tip forward until the pins catch it, about 0.5mm at the front edge. The notches get 0.2mm per side, since the pins locate the plate. Outer plate corners are rounded, inner ones stay square, so no rounding can bind against an island.
- **Labels at the back only**: side and front islands carry no holes, so labels stay where people look for them and several plates line up along one wall without meeting at a corner.
- **Magnets at the back by default**: a scoop drops the front row unless `enforce_on_scoop` keeps it.
- **Text** is optional, 6mm Liberation Sans Bold inlaid 1mm into the face. The slicer offers more fonts and options.

Alternatives rejected:

- **Detachable labels imply magnets**: a magnet plate reaches 25mm into the bin, which leaves no room for fingers in a 1-unit-deep bin.
- **Snap-fit hooks like the keystone labels**: need tight print tolerances and a retention lip that wears.
- **Magnets in the label**: a 2mm magnet under a label lowers the shelf by more than 2mm, and an intermediate piece is then needed before bins stack magnetically.
- **Islands only at the outer back corners**: frees the whole back wall for labels, but a smaller bin stacked mid-span gets no magnet.
- **Pin holes on every island**: side and front labels would meet back labels at the corners, and the option confuses more than it helps.
- **Labels with holes over every island**: no pins needed, but the holes break up the label face.
- **Bendable side tabs, front-rail chips**: no magnets, and chips need accurate printing.
- **1.2mm ribs in vertical grooves around the islands**: test prints broke ribs off in the grooves after a few insertions, and the plate tips forward until the front rib catches it.
- **Bumps on the ribs for grip**: broke off on the first pull.
- **45° pegs in slots running down to the back wall**: hold the plate without tipping, but the plate only went in along that path, and printers with less accurate curves kept it from settling.
- **Hole size adjusted per filament**: the bin is the slow part to reprint, and a bin's holes would fit only labels printed for it.
- **Longer pins against tipping**: the pin clearance over the pin length sets the tilt, so 6mm pins only shrink it and add leverage that breaks them.
- **A wedge under the plate against the islands' front**: the pins catch the tilt first unless the wedge fits with almost no gap, a press fit that failed in earlier prints.
- **A full-width shelf under the label**: stops all tipping, but leaves no gap to lift the plate.
- **Ribs at the unit boundaries with back magnets**: also hold centred plates flat, but take room in the middle of the bin opening.

## 📊 Consequences

- ✅ Bins stack onto each other magnetically without a lid or adapter, lids can follow. Smaller stacked bins snap to the grid on the knobs.
- ✅ One label plate fits any unit along the back wall, wider plates span adjacent units.
- ✅ Detachable labels work without magnets and take 15.6mm from the back outline.
- ⚠️ A plate fits only bins of its kind, with or without back magnets.
- ⚠️ Back-only magnets hold a lid less firmly than magnets on every wall. `perimeter` covers that at the cost of scoop room.
- ⚠️ With magnets a plate that reaches neither side wall may tip about 0.5mm at its front edge.
- ⚠️ With magnets the label reaches 25mm in from the back outline, which takes most of a 1-unit-deep bin's opening. It lifts out to reach the contents.
- ⚠️ Every magnet goes in north pole up, otherwise stacked parts repel.
- ⚠️ Knobs rise to the stacking lip height, so a lid needs recesses for them.
- ⚠️ Bins with less than 7mm from the wall top to the floor (1 unit high, or a thick floor) have no room for islands, supports or a shelf and skip them with a warning.
