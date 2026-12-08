# ⚡ Known Improvements

Measured on OpenSCAD 2026.11 with the Manifold backend (default), on an AMD Ryzen 9 7950X (16 cores, 32 threads), 64GB RAM. Per-call costs are script evaluation, from 100-call micro-benchmarks.

## 🏆 Big impact

| Improvement | When | Measured |
|---|---|---|
| Stacked rounded profiles with `kl_rounded_stack` | Rounded `prismoid`/`cuboid` chains, bin feet, baseplate cutouts, frustums, chamfered rounded boxes | Bin base cell 150ms → 7ms; 10×10 bin base 15s → 1.3s |
| `kl_cuboid` on `kl_rounded_stack` | Already done in essentials | 70ms → 14ms per call |
| Pull uncut parts out of `diff()` | Children no `remove` tag touches (cones, knobs, welded-on parts) | `diff()` evaluates children more than once; −15% on the gridfinity extreme case |
| Combine a cutter and its lead-in or flare into one stack | Groove plus 45° lead-in, notch plus face chamfer | One stack replaces a rounded cuboid plus a rounded prismoid |

## 📏 Reference costs

| Call | Cost |
|---|---|
| `cube(1)`, native `cylinder()`, `cyl()` | ~0ms |
| `linear_extrude()` of a 2D `rect(rounding=)` | ~0ms |
| `prismoid()` with rounding | ~28ms |
| `cuboid()` with rounding | ~47ms |
| `kl_rounded_stack()`, 4 levels | ~7ms |
| BOSL2 `include` itself | ~0.3s once |

## 🚫 Doesn't help

| Idea | Why |
|---|---|
| One `hull()` over a whole stepped profile | Stepped profiles (45°, vertical, 45°) are concave, the hull fills them in; hull neighbouring levels instead |
| Swapping `diff()` for `difference()` with cheap children | Little gain once children evaluate fast, loses tag composition |
| `render()` wrappers | Caches geometry, but evaluation dominates |
| Lowering `$fn`/`$fs` defaults | Costs print quality |

## 📊 Extreme case results

| Date | Model | Extreme case | Preview | Render | Hardware |
|---|---|---|---|---|---|
| 2026-11-29 | gridfinity bin | 10×10×20, scoop, magnet holes, perimeter top magnets enforced, 10-unit label with text | 41.9s → ~10s | 59.6s → ~11.7s | Ryzen 9 7950X |

## ⏳ Accepted runtimes

Runtimes over budget that the user accepted, with the reason more optimization didn't pay off at the time.

| Date | Model | Extreme case | Preview | Render | Hardware | Why accepted |
|---|---|---|---|---|---|---|
