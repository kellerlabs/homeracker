# 📋 Hold Detachable Bin Labels on Top Magnet Islands

## 📌 Status

**Accepted**: 2026-11-29

## 🤔 Context

- Gridfinity bins carry labels on a shelf at the top of the back wall, just below the stacking lip. The [spec](https://www.printables.com/model/417152-gridfinity-specification) fixes neither size nor shape. Labels stuck on the shelf can't be swapped.
- The gridfinity bin in [bin.scad](../../models/gridfinity/lib/bin.scad) should take detachable labels that fit anywhere along a wall and can span several grid units.
- Magnets in the bin base already pair with the baseplate. Magnets at the same XY positions on top of a bin let stacked bins and lids hold too.

## 🔧 Decision

- **Top magnets**: magnet pockets at the bin base magnet positions next to a wall, so the wall top acts like a baseplate. Islands and shelves sit 0.6mm (three layers) below the wall top, since a stacked bin's feet reach 0.35mm below it and would otherwise rest on them. Corner magnets sit in their own island, the two magnets on either side of a unit boundary share one, so every cone ends at a wall and prints without support. Cones are 45° and end at the floor when the bin is too low. Back islands stand on a base that slopes 45° down to the back wall.
- **Knobs**: each shared island carries the baseplate ridge between its two magnets, cut to the stacking lip height with a rounded free end. The stacking lip only locates a bin of the same size, the knobs also hold smaller bins on the grid.
- **Labels**: a 2mm plate sits 0.2mm below the island tops in front of the islands, with a notch for each island. Each unit holds the plate with two 4 × 4 × 4mm pins at its back edge in vertical 4.2mm holes, one beside each back island on the side facing the unit's centre, so a shared island carries two holes and a corner island one. The holes run through the slope, so a broken pin pushes out from below; in 2-unit-high bins the slope reaches the floor first and they end there. Plates span one or more units, and 12.8mm of label in front of the islands fits 12mm tape.
- **Labels at the back only**: side and front islands carry no holes, so labels stay where people look for them and several plates line up along one wall without meeting at a corner.
- **Magnets at the back by default**: `top_magnets` offers `none`, `back` and `perimeter`. A scoop drops the front row unless `enforce_on_scoop` keeps it.
- **Detachable implies magnets**: `label_detachable` forces back top magnets, and a `label_shelf` with top magnets becomes islands. A `label_shelf` alone is the plain spec shelf. Both switches lead to the same geometry, so people find detachable labels without knowing about magnets.
- **Vertical pins hold the label**: the plate drops in from the top and rests on the island bases. The pins are as thick as a HomeRacker lock pin, with the same 0.1mm clearance per side, and locate the plate, so the notches around the islands get 0.2mm per side. Outer plate corners are rounded, inner ones stay square, so no rounding can bind against an island. The plate's centre of mass sits about 1.8mm in front of the island bases, so it may tip forward until the pins catch it, about 0.3mm at the front edge. A bin in transport gets a lid, which also keeps the label in.
- **Text** is optional, 6mm Liberation Sans Bold inlaid 1mm into the face. The slicer offers more fonts and options.

Alternatives rejected:

- **Snap-fit hooks like the keystone labels**: need tight print tolerances and a retention lip that wears.
- **Magnets in the label**: a 2mm magnet under a label lowers the shelf by more than 2mm, and an intermediate piece is then needed before bins stack magnetically.
- **Islands only at the outer back corners**: frees the whole back wall for labels, but a smaller bin stacked mid-span gets no magnet.
- **Pin holes on every island**: side and front labels would meet back labels at the corners, and the option confuses more than it helps.
- **Labels with holes over every island**: no pins needed, but the holes break up the label face.
- **Bendable side tabs, front-rail chips**: no magnets, and chips need accurate printing.
- **1.2mm ribs in vertical grooves around the islands**: test prints broke ribs off in the grooves after a few insertions, and the plate tips forward until the front rib catches it.
- **Bumps on the ribs for grip**: broke off on the first pull.
- **45° pegs in slots running down to the back wall**: hold the plate without tipping, but the plate only went in along that path, and printers with less accurate curves kept it from settling.
- **Side wall ledges under the label's front**: only support plates that reach a side wall, a plate in the middle of a wider bin still tips.

## 📊 Consequences

- ✅ Bins stack onto each other magnetically without a lid or adapter, lids can follow. Smaller stacked bins snap to the grid on the knobs.
- ✅ One label plate fits any unit along the back wall, wider plates span adjacent units.
- ⚠️ Back-only magnets hold a lid less firmly than magnets on every wall. `perimeter` covers that at the cost of scoop room.
- ⚠️ The label reaches 25mm in from the back outline, which takes most of a 1-unit-deep bin's opening. It lifts out to reach the contents.
- ⚠️ Every magnet goes in north pole up, otherwise stacked parts repel.
- ⚠️ Knobs rise to the stacking lip height, so a lid needs recesses for them.
- ⚠️ 1-unit-high bins have no room for islands or a shelf and skip them with a warning.
