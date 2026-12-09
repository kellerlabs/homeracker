---
paths: ["**/*.scad"]
---

# OpenSCAD Guidelines

## BOSL2 Library

- Use [BOSL2](https://github.com/BelfrySCAD/BOSL2/wiki) for complex geometry operations (prefer attach/align over OpenSCAD's translate/rotate).
- Consult the BOSL2 wiki for available modules before writing custom geometry.
- Build cuboids with [`kl_cuboid`](../../models/essentials/lib/kl_cuboid.scad): roundings on the edges along one axis, chamfers on the faces across it; point that axis up on the print bed. See [print-optimized-kl-cuboid](../../docs/decisions/print-optimized-kl-cuboid.md).

## Composing Geometry (attach/align vs union/diff)

- **Build a part as a parent with attached children.** The main body is the parent; every other piece hangs off it (or off a sibling) via `attach`/`align`/`position`. No `union()`, `difference()` or `intersection()` wrapped around siblings: children of an attachable already union, and cutters go into `diff()` with tags. Plain CSG belongs only inside low-level primitives such as `kl_cuboid`.
- **Position with anchors, not offsets.** No `move()`/`translate()` with hand-computed centre coordinates. A bare `move()` is fine only to place geometry inside its own `attachable()` box; any other offset is a named directional shift (`up`, `left`, `move(hook_side * x)`) after an `attach`/`align`.
- **`attach`/`align` with `inside = true` default their child to the `remove` tag.** Harmless without a `diff()`, but once the parent sits in one, that child turns into a cutter. Tag a solid inside child `keep` explicitly.
- **`attach`/`align` place a child by its own anchor box.** An offset baked into a child's 2D path (e.g. a shifted `rect()` in `offset_sweep`) gets re-centered away. Give the child a fixed reference point (`offset_sweep(..., cp = [0, 0, 0])`) or shift after the `attach`.
- **`align()` offsets act on the whole alignment direction.** `inset` does nothing with `inside = true`, and `shiftout` or an `overlap` on an edge or corner anchor moves along the normalized diagonal (0.707 per axis on an edge). For an offset on one axis, anchor on a single face (`align(-hook_side, BACK, inside = true, overlap = -x)`) or add a directional shift.
- **`diff()` is tag-based.** Kept (untagged) geometry and `remove`-tagged cutters coexist in one `diff()`; cutters only subtract where they overlap. A part welded on after the bores belongs *inside* the same `diff()` as an untagged child, do **not** wrap it in `union()` to "shield" it.
- **Isolate a child's own `diff()`/`edge_mask` with `tag_scope()`.** A nested chamfer (edge_mask applies a `remove` tag) leaks into an enclosing `diff()` and gets cancelled. Wrap the module's `attachable()` in `tag_scope()`, as `sleeve()` does.
- **Tag masks explicitly under a tagged parent.** `edge_mask`/`corner_mask` only default to `remove` when no tag is inherited, so under `tag("keep")` they turn into solid geometry. Write `tag("remove") edge_mask(...)`.
- **`keep` parts are added after all cuts.** A `remove` mask can't cut a `keep`-tagged part in the same `diff()`. Give that part its own `tag_scope()` + `diff()`, or use the shape's own `chamfer`/`rounding` + `edges` arguments.
- **BOSL2 directions are vectors.** `-TOP` is `BOTTOM`, `TOP + LEFT` names an edge, so `-side + LEFT` picks the opposite edge without a ternary.
- **Edge breaks in one pass.** Chamfer/fillet an assembly's outer edge with `edge_mask` on the bounding-box edges, not per-member, per-piece chamfers leave nubs at junctions.
- **Keep sub-parts ignorant of the parent.** A reusable part (e.g. a back brace) should take its own size and attach to a face; splitting/clipping belongs in the parent, not duplicated inside the part.

## Performance

- **Budget**: a model's extreme case (maxed grid, every option on) stays below 15s to preview and to render, ideally below 10s, measured on a Ryzen 9 7950X; hosted generators like MakerWorld's run at half that speed or worse. When optimized components can't reach it, ask the user for a smaller extreme case or to accept the runtime, and record an accepted runtime with date and reason. Use the `model-refactor` skill.
- **Script evaluation dominates**, the Manifold geometry engine rarely does. Rounded BOSL2 shapes (`cuboid`, `prismoid` with `rounding`) and `offset_sweep` cost tens of ms per call; inside a grid or per-island loop they add up.
- **Stacked rounded profiles** use [`kl_rounded_stack`](../../models/essentials/lib/kl_rounded_stack.scad), it backs `kl_cuboid` too.
- **`diff()` evaluates its children more than once.** Keep parts no cutter touches outside it.
- **Pretty interfaces, fast internals.** Modules for models and components (`bin()`, `binbase()`) are attachables with a correct bounding box and anchors; functions stay easy to follow. Low-level primitives and internals may skip attachable and use plain OpenSCAD when measurably faster. See [fast-library-internals-behind-attachable-interfaces](../../docs/decisions/fast-library-internals-behind-attachable-interfaces.md).

## Colors

- **Libraries own their colors.** Each lib defines a primary color constant (`KL_GRIDFINITY_BIN_PRIMARY_COLOR = HR_YELLOW;`) and wraps every part in `color_this(debug_colors ? HR_<COLOR> : <primary>)`, see [rackmount_adapter.scad](../../models/rackmount_adapter/lib/rackmount_adapter.scad). Parts files only pass `debug_colors` from their **Debug Parameters** section.
- **Never color a lib module from outside.** In OpenSCAD an outer `color()` overrides every color inside it, so a `color_this()` in the parts file hides the debug colors.

## Naming

- **Use descriptive variable names.** Spell out intent: `usable_width`, `seam_edge`, `row_center`, not `uw`, `se`, `rc`. The only exception is loop counters (`i`, `j`, `k`) and BOSL2/OpenSCAD idioms (`$fn`, `$idx`).
- Local variables in functions/modules carry a leading underscore by convention (`_usable_width`); keep the descriptive name after it.
- **Prefix every new constant**: `HR_` for HomeRacker-specific values, `KL_` plus the library name for generic KellerLab libraries (`KL_GRIDFINITY_MAGNET_HOLE_SPACING`). OpenSCAD has one global namespace, so this avoids collisions in downstream models. See [prefix-constants-with-kl-or-hr](../../docs/decisions/prefix-constants-with-kl-or-hr.md).
- **Renaming an existing constant** keeps the old name as an alias, marked deprecated with a comment naming the replacement and its removal in the next major version.


## Formatting

- The `scadfmt` pre-commit hook formats every `.scad` file except generated `flattened/` output and the deliberately unformatted canary input `cmd/scadfmt/tests/canary/canary.scad`. Run `scadfmt format <file>` before committing ([cmd/scadfmt/README.md](../../cmd/scadfmt/README.md)); don't hand-format against it. Use `// fmt: off` / `// fmt: on` only for hand-aligned tables.

## Quality Settings

- Set `$fn=100` for production renders.
- Use lower `$fn` values (e.g., 32) during development for faster previews.

## Customizer Parameters

- Group parameters with `/* [Section] */` comment markers.
- Use `/* [Hidden] */` for internal constants that shouldn't appear in the Customizer UI.
- Include sanity checks (assertions) for critical parameters.
- Test parameter ranges for edge cases, especially min/max and boundary values.
- **Test the rule itself.** When a rule picks the outcome across parameter ranges, assert it for every combination when that runs in seconds; otherwise for every extreme against every other, one normal case, and the values on either side of each threshold in the rule.

## File Organization

- **Parts**: Printable models go in `models/<type>/parts/`.
- **Libraries**: Shared modules/functions go in `models/<type>/lib/` or `models/core/lib/`.
- **Tests**: Test files go in `models/<type>/test/`.
- **Flattened exports**: Auto-generated via `scadm flatten` into `models/<type>/flattened/`, never edit these manually.

## Include Conventions

- Use `include <BOSL2/std.scad>` for BOSL2 (resolved by OpenSCAD library path).
- Use `include <homeracker/...>` for cross-model library includes (resolved by scadm).
- Use relative paths (`include <../lib/foo.scad>`) for same-model includes.

## Render PNGs

- When adding or modifying a parts file or an `examples/` scene, **regenerate its render PNG** with `scadm export-png`.
- `scadm export-png` always passes `--render`, so catalog images are **full F6 renders**, not OpenCSG previews. Always recreate them this way, preview screenshots show triangulation seams on coplanar/coincident faces that full renders avoid.
- If a full render still shows a diagonal seam on a flat face, the geometry has two coplanar coincident faces. Fix it in the model (e.g. overlap unioned boxes by `HR_EPSILON`) rather than re-rendering.
- PNGs are stored in a `renders/` subfolder next to their source (e.g., `parts/foo.scad` → `parts/renders/foo.png`).
- Show the render in the model's README and update the `models/README.md` index accordingly. Example scenes follow [markdown.md](markdown.md#-model-readme-template).
- **Dark models** (e.g., `HR_CHARCOAL` primary color): use `--colorscheme Tomorrow`, its near-white background keeps them visible. The default `BeforeDawn` has a dark background that makes charcoal/black models invisible.
- **Repo-wide regeneration**: recreate every parts and example PNG:
  ```bash
  find models -path '*/parts/*.scad' -not -name '_*' -exec scadm export-png {} \;
  find models -path '*/examples/*.scad' -exec scadm export-png {} \;
  ```
Renders with their own camera or color scheme are listed in each model's README 📸 Renders section, re-run those commands too.

## Self-Test Renders

For quick geometry verification during development:

1. Create a temporary preset JSON in `parts/` with `_test_` prefix:
   ```json
   { "parameterSets": { "my_test": { "param": "value" } } }
   ```
2. Prefer `scadm export-png` when available, fall back to direct OpenSCAD:
   ```bash
   # Preferred (when scadm export-png is available):
   scadm export-png models/<type>/parts/<file>.scad -p _test_preset.json -P my_test

   # Fallback (direct OpenSCAD: use openscad.com on Windows, openscad on Linux/macOS):
   bin/openscad/openscad.com models/<type>/parts/<file>.scad \
     -o models/<type>/parts/_test_output.png --render \
     --imgsize=1200,900 --colorscheme BeforeDawn --viewall --autocenter \
     -p models/<type>/parts/_test_preset.json -P my_test
   ```
3. **Render multiple angles**: a single view can miss geometry issues:
   - Default (`--viewall --autocenter`): overall shape
   - Front: `--camera=0,0,0,90,0,0,0`
   - Side: `--camera=0,0,0,90,0,90,0`
   - Close-up of changed area: `--camera=x,y,z,rx,ry,rz,dist`
4. Use `debug_colors=true` and low `$fn` (32) for fast iteration.
5. **Clean up** all `_test_*` files after verification.
