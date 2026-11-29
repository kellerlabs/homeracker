---
name: model-refactor
description: >
  Refactor a finished HomeRacker OpenSCAD model or branch with fresh eyes: measure its extreme case,
  bring preview and render time under budget, then make the code readable and BOSL2-idiomatic without
  losing that speed. Records every measurement in an evaluation table.
  USE FOR: a holistic pass over a feature branch or model once it is feature complete, slow previews or
  renders, code that grew complicated through many iterations, checking a changeset against the repo's
  OpenSCAD rules.
  DO NOT USE FOR: designing new geometry, grilling design decisions (use grill-my-model), docs-only changes.
---

# 🧹 Model Refactor, homeracker Skill

## 📌 What

A measure-first refactor loop for OpenSCAD models. Speed comes first until the extreme case fits the budget, then code beauty is king.

**Budget:** the extreme case previews and renders in under 15s each, ideally under 10s, on the reference machine (AMD Ryzen 9 7950X, 16 cores, 64GB RAM). Hosted generators such as MakerWorld's Parametric Model Maker run at half that speed or worse. Note your hardware next to every evaluation table.

**Credo:** libraries can be ugly inside, but need pretty interfaces. Modules for models and components (`bin()`, `binbase()`, `kl_cuboid()`) are attachables with a correct bounding box and meaningful anchors, and functions stay easy to follow. Low-level primitives and internals may skip attachable and trade BOSL2 elegance for speed. Model composition (parts files, `bin()`-style assemblies) stays BOSL2-idiomatic. See [fast-library-internals-behind-attachable-interfaces](../../../docs/decisions/fast-library-internals-behind-attachable-interfaces.md).

## 🔧 How

### 1. Define the extreme case

Max out every parameter that multiplies geometry (grid sizes, heights, counts) and switch on every feature at once, including text. Write it as `-D` overrides on the model's parts file.

### 2. Measure the baseline

Run [`scripts/bench.sh`](scripts/bench.sh) with the parts file and the overrides. It times a PNG export (preview, OpenCSG) and an STL export (render, Manifold), and appends a row to an evaluation table in the scratchpad. Every later change that could move the numbers gets its own row.

- Machine load shifts timings by 1-2s. Re-run a surprising datapoint before acting on it.
- When the baseline is within budget, skip to step 5.

### 3. Profile

- **Split evaluation from geometry**: export to `.csg` to time script evaluation alone. When it dominates (it usually does), the lever is fewer BOSL2 evaluations, not cheaper booleans.
- **One feature per row**: run the extreme grid with one feature switched on at a time to find the expensive one.
- **Micro-benchmark** suspects: call a module 100 times in a `for` loop, export `.csg`, subtract the time of 100 `cube(1)`.

### 4. Speed up, Pareto first

1. Search the web for current OpenSCAD and BOSL2 performance findings first. Tooling moves; an answer may postdate the sheet.
2. Apply the [known improvements](references/known-improvements.md) that match the profile, biggest impact first.
3. Benchmark every bigger change and add a row.
4. Stop when the remaining candidates together promise less than 20%; they aren't worth less readable code.
5. Budget out of reach with optimized components already in place? Ask the user: a smaller extreme case, or accept the runtime. Record an accepted runtime in the [known improvements](references/known-improvements.md) with date, hardware, times and why more optimization didn't pay off then, since tooling changes.
6. Add a newly found improvement that worked to the sheet.

**Equivalence check after every geometry change:** export the old version (`git archive HEAD models | tar -x -C <scratchpad>/head`) and the new one to STL for a handful of configurations, and compare both differences' volumes. Tessellation noise stays well below 1mm³ per part; anything larger is a real change.

### 5. Beauty pass

Read the whole changeset against the default branch with fresh eyes:

- The [OpenSCAD rules](../../rules/openscad.md): attachable parents with attached children, `diff()` with tags, anchors over computed `move()`, `kl_cuboid` for cuboids, descriptive names, prefixed constants.
- **Grown complexity**: nested `diff()`s, two representations of the same idea (e.g. BOSL2 edge lists next to corner flags), values computed twice, `let()` blocks that read like a second module, magic tuple indices that don't match the consuming module's parameter order.
- **One concept, one helper**: shapes that differ only in extents or levels share a function.
- **DRY across files**: a condition repeated in the parts file belongs in the lib as a function.
- Comments: one line, current state, house style.

### 6. Verify and present

- Run the full model suite (`cmd/test/test-models.sh`); shared libraries touch other models.
- Re-run the model's functional checks (fits, clearances, intersection tests).
- Update docs, rules and ADRs for any new library or convention.
- Present the evaluation table, the per-change gain, and what was deliberately left alone.

## 📚 References

- [Known improvements](references/known-improvements.md)
- [OpenSCAD rules](../../rules/openscad.md)
- [kl_rounded_stack](../../../models/essentials/lib/kl_rounded_stack.scad)
