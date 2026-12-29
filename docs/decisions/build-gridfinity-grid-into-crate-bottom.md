# 📋 Build the Gridfinity Grid into the Crate Bottom

## 📌 Status

**Accepted**: 2026-12-29

## 🤔 Context

- [Crates](../../models/crates/README.md) have a thin bottom that bends, more so the wider they are.
- Gridfinity crates are planned by their inner size. Everything below the bins costs usable height.
- A baseplate with magnets carries a 3.4mm magnet layer below its grid.

## 🔧 Decision

- `gridfinity_crate()` wraps `crate()`, which stays independent of Gridfinity.
- The baseplate's grid is part of the crate, on a 2.8mm bottom.
- Magnet pockets are cut into that bottom: 2.2mm for a 2mm magnet and glue, 0.6mm below it.
- All sizes are inner measurements in Gridfinity units, 42mm wide and 7mm high.
- The inner height is at least 6 units, for crates and wall extensions alike. Below 41mm from seam to seam, the lock pin hole runs into the cradle.
- Crate heights stay multiples of 7mm, without extra height for the stacking lip of the topmost bin.
- The lid's underside is a bin base grid, so the topmost bins nest in it like in another bin.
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
- **Thicker flat bottom**: about 55g more filament per millimeter on a 5 x 5 crate.

## 📊 Consequences

- ✅ Crates and wall extensions can be combined freely, their heights add up in whole units.
- ⚠️ Under another crate, the topmost bin has to be one without a stacking lip, or one unit lower.
- ✅ The grid acts as stiffening ribs.
- ✅ Bins stand on the bottom and get the full inner height.
- ⚠️ A Gridfinity crate can't be turned into a plain one. `crate()` covers that case.
