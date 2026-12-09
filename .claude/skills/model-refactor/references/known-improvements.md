# ⚡ Known Improvements

Measured on OpenSCAD 2026.11 with the Manifold backend (default), on an AMD Ryzen 9 7950X (16 cores, 32 threads), 64GB RAM. Per-call costs are script evaluation, from 100-call micro-benchmarks.

## 🏆 Big impact

| Improvement | When | Measured |
|---|---|---|
| Stacked rounded profiles with `kl_rounded_stack` | Rounded `prismoid`/`cuboid` chains, bin feet, baseplate cutouts, frustums, chamfered rounded boxes | Bin base cell 150ms → 7ms; 10×10 bin base 15s → 1.3s |
| `kl_cuboid` on `kl_rounded_stack` | Already done in essentials | 70ms → 14ms per call |
| Pull uncut parts out of `diff()` | Children no `remove` tag touches (cones, knobs, welded-on parts) | `diff()` evaluates children more than once; −15% on the gridfinity extreme case |
| Combine a cutter and its lead-in or flare into one stack | Groove plus 45° lead-in, notch plus face chamfer | One stack replaces a rounded cuboid plus a rounded prismoid |
| Repeated cutters as one VNF polyhedron | Holes or pockets repeated across a grid inside `diff()`: build one copy with `vnf_vertex_array()`, `move()` it to every position and `vnf_join()` them into a single `vnf_polyhedron()` | Cheap to evaluate, and one element for the preview: 256 separate cutters in a 10×10 bin pushed the preview past OpenCSG's normalization limit and showed nothing. Astronomican handle top bin, 6×6 with 70 pockets: 158s → 8s |

## 📏 Reference costs

| Call | Cost |
|---|---|
| `cube(1)`, native `cylinder()`, `cyl()` | ~0ms |
| `linear_extrude()` of a 2D `rect(rounding=)` | ~0ms |
| `prismoid()` with rounding | ~28ms |
| `cuboid()` with rounding | ~47ms |
| `kl_rounded_stack()`, 4 levels | ~7ms |
| `linear_sweep()` of a 100-point path | ~500ms |
| `vnf_vertex_array()` of two 100-point levels, moved and joined | ~1ms per copy |
| BOSL2 `include` itself | ~0.3s once |

## 🚫 Doesn't help

| Idea | Why |
|---|---|
| One `hull()` over a whole stepped profile | Stepped profiles (45°, vertical, 45°) are concave, the hull fills them in; hull neighbouring levels instead |
| Swapping `diff()` for `difference()` with cheap children | Little gain once children evaluate fast, loses tag composition |
| `render()` wrappers | Caches geometry, but evaluation dominates. Around many cutters it keeps the preview under its normalization limit, at about 1.5s; a joined VNF does the same for free. Text can't be a VNF, so `render()` stays the way to merge many labels |
| Lowering `$fn`/`$fs` defaults | Costs print quality |

## 📊 Extreme case results

| Date | Model | Extreme case | Preview | Render | Hardware |
|---|---|---|---|---|---|
| 2026-11-29 | gridfinity bin | 10×10×20, scoop, magnet holes, perimeter top magnets enforced, 10-unit label with text | 41.9s → ~10s | 59.6s → ~11.7s | Ryzen 9 7950X |
| 2026-12-09 | astronomican painting handle stand | 10×10×6, 256 support holes, perimeter top magnets | 14.9s → 13.6s | 15.6s → 14.2s | Ryzen 9 7950X |
| 2026-12-09 | astronomican painting handle top bin | 10×10, 25mm tops with labelled pockets | 164.9s (6×6) → 11.6s | 158.0s (6×6) → 13.9s | Ryzen 9 7950X |

## ⏳ Accepted runtimes

Runtimes over budget that the user accepted, with the reason more optimization didn't pay off at the time.

| Date | Model | Extreme case | Preview | Render | Hardware | Why accepted |
|---|---|---|---|---|---|---|
