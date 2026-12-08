# 📋 Keep Library Internals Fast Behind Attachable Interfaces

## 📌 Status

**Accepted**: 2026-11-29

## 🤔 Context

- Rendering a 10×10×20 gridfinity bin with every option (scoop, perimeter top magnets, a full-width label with text) took 41.9s to preview and 59.6s to render, measured on an AMD Ryzen 9 7950X (16 cores, 32 threads), 64GB RAM.
- Hosted generators such as MakerWorld's Parametric Model Maker run at half that speed or worse, so a model that is slow locally times out there.
- Script evaluation took ~95% of that time, the geometry engine (Manifold) about 1s. Rounded BOSL2 shapes evaluate slowly: a rounded `prismoid` costs ~28ms, a rounded `cuboid` ~47ms, a `kl_cuboid` ~70ms, a bin base cell ~150ms. A model with hundreds of repeated parts multiplies that.
- OpenSCAD reruns a module for every call, and BOSL2's `diff()` evaluates its children more than once.

## 🔧 Decision

- **Pretty interfaces, fast internals**: modules that stand for a model or a component (`bin()`, `binbase()`, `kl_cuboid()`) are attachables with a correct bounding box and meaningful anchors, and functions stay easy to follow. Low-level primitives and internals may skip attachable and use plain OpenSCAD, precomputed paths and `hull()` when that is measurably faster. Models compose components with `attach` and `diff()` tags as before.
- **`kl_rounded_stack`** in [essentials](../../models/essentials/lib/kl_rounded_stack.scad) builds a solid from stacked rounded rectangles, hulling each pair of neighbouring levels. One 2D `rect()` per level replaces the 3D rounding code, the hull runs in the geometry engine, and identical stacks share one cached geometry.
- **`kl_cuboid`** builds its geometry with `kl_rounded_stack`: a chamfered face adds an inset level, a rounded corner between chamfered sides shrinks by the chamfer. Its interface and chain rule stay as in [print-optimized-kl-cuboid](print-optimized-kl-cuboid.md).
- **Gridfinity profiles** (bin base cells, baseplate cutouts, top magnet islands, knobs, label notches) use `kl_rounded_stack`. Parts no cutter touches sit outside `diff()`.
- **Budget**: the extreme case of a model stays below 15s to preview and render on the hardware above, ideally below 10s, so hosted generators stay around 30s. Changes that together gain less than 20% aren't worth less readable code.
- **Budget as a starting point**: when optimized components still can't reach it, a smaller extreme case or a longer accepted runtime is the user's call. An accepted runtime is recorded with its date, hardware and why more optimization didn't pay off at the time, in the [known improvements](../../.claude/skills/model-refactor/references/known-improvements.md).

Alternatives rejected:

- **One `hull()` over all levels**: wrong for stepped profiles, e.g. a bin foot's 45° slope, vertical wall and 45° slope is concave.
- **Plain `difference()` everywhere**: saves little once the children are cheap, and loses the tag composition the repo relies on.
- **Caching via functions returning VNFs**: fast too, but every caller has to handle VNFs.
- **Lower `$fn` defaults**: trades print quality for speed.

## 📊 Consequences

- ✅ The extreme bin case dropped to ~10s preview and ~11.7s render on the same hardware. 100 bin base cells evaluate in ~1.3s instead of ~15s.
- ✅ Every model using `kl_cuboid` gets ~5× faster evaluation of it, with the same geometry within tessellation noise.
- ⚠️ `kl_rounded_stack` isn't attachable. Callers wrap it in their own attachable or place it in absolute coordinates.
- ⚠️ Library internals read less like BOSL2. Their docs carry the shape, their tests carry the behaviour.
