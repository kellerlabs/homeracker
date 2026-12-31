# 📋 Build the Gridfinity Grid into the Crate Bottom

## 📌 Status

**Accepted**: 2026-12-31

## 🤔 Context

- [Crates](../../models/crates/README.md) have a thin bottom that bends, more so the wider they are.
- Gridfinity crates are planned by their inner size. Everything below the bins costs usable height.
- A baseplate with magnets carries a 3.4mm magnet layer below its grid.

## 🔧 Decision

- `gridfinity_crate()` wraps `crate()`, which stays independent of Gridfinity.
- The baseplate's grid is part of the crate, on a 3.8mm bottom.
- Magnet pockets are cut into that bottom: 2.2mm for a 2mm magnet and glue, 1.6mm below it.
- All sizes are inner measurements in Gridfinity units, 42mm wide and 7mm high.
- The inner height is at least 6 units, for crates and wall extensions alike. Below 41mm from seam to seam, the lock pin hole runs into the cradle.
- Crate heights stay multiples of 7mm. The stacking lip of the topmost bin reaches into the underside of the crate or lid above.
- The underside of crates and lids is a bin base grid, flush with the bottom rim. Its grooves are 4.05mm deep and run inside the ridges of the baseplate grid, so every cell stands on the print bed. The bottom is just thick enough to leave 1.2mm between grooves and grid, like the walls of the crate.
- Horizontal ribs are spread evenly between the rims, by default one per 84mm of outer height.
- Closing stations per side, by grid units:

| Units | Stations | Position |
|---|---|---|
| 1, 2, 3 | 1 | Middle |
| 4 | 2 | Between units 1 and 2, and 3 and 4 |
| 5 | 2 | Units 2 and 4 |
| 6 | 2 | Units 2 and 5 |
| 7 | 3 | Units 2, 4 and 6 |

### ❌ Alternatives

- **Loose baseplate as an insert**: it doesn't stiffen the bottom, and its magnet layer takes 3.4mm of height.
- **2.8mm bottom**: enough for the magnets, but it leaves only 0.45mm between grooves and grid. [Photo of both](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2x6_bottom_2_8_and_3_8.jpg), 2.8mm on the left.
- **Thicker flat bottom**: about 55g more filament per millimeter on a 5 x 5 crate.

## 📊 Consequences

- ✅ Crates and wall extensions can be combined freely, their heights add up in whole units.
- ✅ Any bin as high as the crate fits under another crate, with or without a stacking lip.
- ✅ Gridfinity lids print either way up. The parts file places them upside down, so the top gets the print bed's texture.
- ⚠️ A stacked crate adds 45.8mm for 42mm of inner height.
- ✅ Bins with a stacking lip have 0.25mm of vertical play, so bins that print slightly too high still let the latches close.
- ✅ The grid acts as stiffening ribs.
- ✅ Bins stand on the bottom and get the full inner height.
- ⚠️ A Gridfinity crate can't be turned into a plain one. `crate()` covers that case.
