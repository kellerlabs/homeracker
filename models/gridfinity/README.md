# 📦 HomeRacker Gridfinity

![A 3×3 baseplate with a 2×2 bin and a detachable label](examples/renders/hero.png)

## 📌 What

Gridfinity-compatible baseplates, bin bases, bins and labels implemented as reusable OpenSCAD modules for anyone to use. This library makes it easy to integrate Gridfinity interfaces into your models.

### 1. **Baseplate**

![Baseplate](parts/renders/baseplate.png)

Mounting surface for Gridfinity bins and organizers.
- Standard Gridfinity 42mm grid spacing
- Precise dimensional compliance with grizzie17's specification
- Optimized for 0.4mm nozzle printing
- Compatible with all standard Gridfinity bins
- Optional `magnet_holes`: adds a 3.4mm magnet layer below the profile, with a pad in each cell corner holding a Ø6.5 × 2.4mm pocket over a 1mm floor
- Optional `magnet_pushout_holes`: Ø2mm hole through each pad's floor to push a magnet out with a pin

### 2. **Bin Base**

![Bin base](parts/renders/binbase.png)

Bottom mounting component for custom Gridfinity-compatible containers.
- Standard Gridfinity 42mm grid spacing
- Matches baseplate cutout geometry
- Stack securely on Gridfinity baseplates
- Optional `magnet_holes`: Ø6.5 × 2.2mm pockets for 6×2mm disc magnets in each cell's corners, 4.8mm in from the bottom lip edge
- `binbase_with_topplate()` adds a flat plate on top, handy as a foundation for custom geometry
- All modules are BOSL2-attachable (`anchor`, `spin`, `orient`)
- `baseplate()` has a `"binbase"` anchor where a bin base's bottom rests: the floor, or the pad tops when `magnet_holes` adds the magnet layer

### 3. **Bin**

![Bin](parts/renders/bin.png)

Complete bin built from bin base, floor, wall and stacking lip.
- Height in units of 7mm, bin base included, stacking lip excluded: a 1×1×3 bin is 21mm, 24.8mm with the lip
- `wall_thickness`: 1.2mm by default, 0.95mm matches gridfinity-rebuilt
- `floor_thickness`: 0.6mm (3 layers) above the bin base, enough to close the gaps between its cells
- Stacking lip on by default, `stacking_lip=false` gives a flat rim
- Optional `scoop`: a rounding along the front bottom edge inside, 7 to 21mm `scoop_radius`, limited to the inside height with a warning. With a stacking lip, the front wall thickens to the lip's inner edge so the lip doesn't overhang the scoop
- `stacking_lip()` receives a stacked bin's base like a baseplate cell; a 45° support underneath keeps it printable without supports
- `bin_wall()` and `stacking_lip()` are separate modules to build custom bins
- Optional `top_magnets`: magnet pockets 0.8mm below the wall top at the bin base magnet positions next to a wall: `"back"`, `"front_back"`, `"sides"` (left and right with all four corners), `"corners"` (the four corners only, plus the back islands a label needs) or `"perimeter"`. Bins and, later, lids stacked on top hold magnetically. A scoop drops the front row unless `enforce_on_scoop` keeps it. Corner pockets sit in their own island, the two pockets on either side of a unit boundary share one. With a stacking lip, a knob sits between them: the baseplate ridge up to the stacking lip height, so smaller bins stacked on top snap to the grid. Islands stand on a 45° cone that ends at the wall. With detachable labels, back islands stand on a base that slopes 45° down to the back wall, with a label pin hole at the back beside each side away from a wall
- Optional `label`: `"detachable"` adds supports that take a `label_plate()`, named anchors `"label_0"` to `"label_<units_x - 1>"` mark each unit's label seat. `"fixed"` is the plain spec shelf along the back wall, 0.8mm below the wall top, for stickers or 12mm tape. Top magnets turn a fixed label detachable
- `label_supports()`: supports under the label plate ends. Without top magnets one sits at each side wall and unit boundary and holds the pin holes. With back top magnets a ledge runs along each side wall from the back wall to the label front
- Top magnets and label shelves need 7mm from the wall top to the floor, so seated label pins clear it: `units_z >= 2` with the default floor. Lower bins skip them with a warning
- `bin()` and `bin_wall()` have inside anchors pointing into the bin: `"inside_front"`, `"inside_back"`, `"inside_left"`, `"inside_right"`, `"inside_bottom"` and the bottom edges `"inside_front_bottom"` etc. In `bin()` they span from the floor to the top of the wall

### 4. **Label**
Detachable label plate for bins with `label="detachable"`, see [hold-detachable-bin-labels-on-pins](../../docs/decisions/hold-detachable-bin-labels-on-pins.md).

![Detachable labels on 2 × 1 bins with back top magnets, in PETG Matte and ABS-GF](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/gridfinity/gridfinity_example_bins_abs_gf_and_petg_matte.jpg)

- `units`: one plate fits any grid unit, wider plates span adjacent units
- `magnets`: fits a bin with back top magnets. Without, the plate is 12.8mm deep for 12mm tape and rests on the label supports. With, it sits over the islands with a notch for each, 12.8mm of label in front of them, and rests on the island bases and side wall ledges. A plate that reaches neither side wall can tip forward about 0.5mm at its front edge
- Supports, islands and shelf sit 0.8mm below the wall top: a stacked bin's feet reach 0.35mm below it. The 2mm plate's face sits 0.2mm below the island tops
- Two 4.8 × 4.8 × 4mm pins per unit with 2mm rounded edges and 1mm chamfered tips at the label's back edge drop into 5mm holes, so the label goes in from the top. Next to a magnet island the pins keep 0.6mm from it, which leaves each hole its full lead-in. A lid keeps it in during transport
- `pin_adjust`: changes the pins' width for the filament, -0.3 to +0.15mm. The bin's holes stay 5mm, so every label fits every bin
- The holes open through the 45° slope from 3 units high, a broken pin pushes out from below. In 2-unit-high bins they end at the floor
- Labels go along the back wall only. A plate spans one unit up to the full bin width, so several labels share one back wall
- Optional `text`: 6mm, inlaid 1mm flush into the face for a second color, cut off at the plate edges. Adding text in the slicer gives more fonts and options
- Print face down

> [!TIP]
>
> Filaments print fits differently. Before a full bin, print `part = "label_fit_test"` in `bin.scad`: the label with a 4mm slice of the bin around its pin holes. If the label sits loose, raise `label_pin_adjust` by 0.05mm. If it doesn't go in, lower it by 0.05mm. Then print only the label again.
>
> ![Label fit tests in PLA Basic and PLA Matte](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/gridfinity/gridfinity_bin_label_test_piece.jpg)
>
> Filaments with bulging seams print tight fits. Bambu Lab PLA Basic Sunflower Yellow fits with `label_pin_adjust = -0.1`:
>
> ![Bulging seams on a bin corner in Bambu Lab PLA Basic Sunflower Yellow](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/gridfinity/gridfinity_bin_printed_in_bambu_pla_basic_sunflower_bulgy_seams.jpg)

> [!IMPORTANT]
>
> * Put every magnet in same (I always use north) pole up: in baseplates, bin bases, top magnets and lids. Magnets with mixed polarity repel instead.
>
> * Top magnets sit on the back wall by default to keep the front free for scooping. A lid held at the back only holds less firmly than one with magnets on every wall, `top_magnets="perimeter"` adds the other walls. `"front_back"` holds a long bin at both ends while its sides stay free, `"sides"` does the same across a wide one, `"corners"` keeps every wall free between the corners. Label pins need back islands, so `"sides"` keeps a fixed label a plain shelf. Its corner islands follow the rows: a scoop drops the front pair unless `enforce_on_scoop`, a label on the back wall drops the back pair.

## 🤔 Why

Mainly because I can, but also other implementations I found were pretty complicated and I just wanted simple interfaces.

- Standard 42mm Gridfinity grid, compatible with the entire ecosystem
- Parametric OpenSCAD modules, include in your own projects
- Spec-compliant with [grizzie17's Gridfinity specification](https://www.printables.com/model/417152-gridfinity-specification)

## 🔧 How

### Using the Library

Include the Gridfinity modules in your OpenSCAD project:

```scad
include <gridfinity/lib/baseplate.scad>
include <gridfinity/lib/binbase.scad>
include <gridfinity/lib/bin.scad>
include <gridfinity/lib/label.scad>
```

The scene at the top: a 3×3 magnet baseplate with a 2×2 magnet bin at the back left and its label:

<!-- example: examples/hero.scad -->
```scad
color_this(HR_CHARCOAL) baseplate(units_x = 3, units_y = 3, magnet_holes = true)
  attach("binbase", BOTTOM) left(GRIDFINITY_BASE_UNIT / 2) back(GRIDFINITY_BASE_UNIT / 2)
    bin(units_x = 2, units_y = 2, units_z = 3, label = "detachable", magnet_holes = true)
      position("label_0") label_plate(units = 2, text = "detachable", anchor = "seat");
```

#### Baseplate

A 3×2 baseplate:

<!-- example: examples/baseplate.scad -->
```scad
color_this(HR_YELLOW) baseplate(units_x = 3, units_y = 2);
```

![3×2 baseplate](examples/renders/baseplate.png)

With magnet pockets and push-out holes:

<!-- example: examples/baseplate_magnets.scad -->
```scad
color_this(HR_YELLOW) baseplate(units_x = 3, units_y = 2, magnet_holes = true, magnet_pushout_holes = true);
```

![3×2 baseplate with magnet pockets](examples/renders/baseplate_magnets.png)

#### Bin Base

A 1×2 bin base:

<!-- example: examples/binbase.scad -->
```scad
color_this(HR_YELLOW) binbase(units_x = 1, units_y = 2);
```

![1×2 bin base](examples/renders/binbase.png)

With 6×2mm magnet pockets in each cell's corners, seen from below:

<!-- example: examples/binbase_magnets.scad -->
```scad
color_this(HR_YELLOW) binbase(units_x = 1, units_y = 2, magnet_holes = true);
```

![Bin base magnet pockets from below](examples/renders/binbase_magnets.png)

Docked onto a baseplate, the `"binbase"` anchor accounts for the magnet layer:

<!-- example: examples/binbase_docked.scad -->
```scad
color_this(HR_CHARCOAL) baseplate(units_x = 2, units_y = 2, magnet_holes = true)
  attach("binbase", BOTTOM) color_this(HR_YELLOW) binbase(units_x = 2, units_y = 2, magnet_holes = true);
```

![Bin base docked onto a baseplate](examples/renders/binbase_docked.png)

With a flat top plate, a foundation for custom geometry:

<!-- example: examples/binbase_topplate.scad -->
```scad
color_this(HR_YELLOW) binbase_with_topplate(units_x = 2, units_y = 2, topplate_thickness = 2);
```

![Bin base with top plate](examples/renders/binbase_topplate.png)

#### Bin

A 2×1×3 bin (3 × 7mm high) with stacking lip and magnet pockets:

<!-- example: examples/bin.scad -->
```scad
bin(units_x = 2, units_y = 1, units_z = 3, magnet_holes = true);
```

![2×1×3 bin](examples/renders/bin.png)

Without stacking lip:

<!-- example: examples/bin_no_lip.scad -->
```scad
bin(units_x = 2, units_y = 1, units_z = 2, stacking_lip = false);
```

![Bin without stacking lip](examples/renders/bin_no_lip.png)

With a scoop along the front, seen from behind:

<!-- example: examples/bin_scoop.scad -->
```scad
bin(units_x = 1, units_y = 1, units_z = 4, scoop = true);
```

![1×1×4 bin with scoop](examples/renders/bin_scoop.png)

Magnets just below the wall top on every wall, so bins stacked on top hold magnetically:

<!-- example: examples/bin_top_magnets.scad -->
```scad
bin(units_x = 2, units_y = 2, units_z = 3, top_magnets = "perimeter");
```

![Bin with perimeter top magnets](examples/renders/bin_top_magnets.png)

Build your own bin from `bin_wall()` and `stacking_lip()`:

<!-- example: examples/bin_custom.scad -->
```scad
color_this(HR_YELLOW) bin_wall(units_x = 2, units_y = 1, height = 10)
  attach(TOP, BOTTOM, overlap = stacking_lip_support_height()) color_this(HR_YELLOW) stacking_lip(units_x = 2, units_y = 1);
```

![Custom bin from wall and stacking lip](examples/renders/bin_custom.png)

#### Label

A fixed label shelf for stickers or 12mm tape:

<!-- example: examples/bin_label_fixed.scad -->
```scad
bin(units_x = 2, units_y = 1, units_z = 3, label = "fixed");
```

![Bin with fixed label shelf](examples/renders/bin_label_fixed.png)

A 2-unit detachable label with text on a 3-unit bin:

<!-- example: examples/bin_label.scad -->
```scad
bin(units_x = 3, units_y = 1, units_z = 3, label = "detachable")
  position("label_0") label_plate(units = 2, text = "M3 Screws", anchor = "seat");
```

![Bin with detachable label](examples/renders/bin_label.png)

The same label on back top magnets:

<!-- example: examples/bin_label_magnets.scad -->
```scad
bin(units_x = 3, units_y = 1, units_z = 3, label = "detachable", top_magnets = "back")
  position("label_0") label_plate(units = 2, text = "M3 Screws", magnets = true, anchor = "seat");
```

![Detachable label on back top magnets](examples/renders/bin_label_magnets.png)

Label plates on their own, without and with magnet notches:

<!-- example: examples/label.scad -->
```scad
label_plate(units = 2, text = "M3 Screws");
back(30) label_plate(units = 2, text = "M3 Screws", magnets = true);
```

![Label plates](examples/renders/label.png)
### Customizing Parts

Open any file in `parts/` with OpenSCAD and use the **Customizer** panel to adjust parameters:

- **`baseplate.scad`**: Customize grid dimensions, toggle magnet pockets and push-out holes
- **`binbase.scad`**: Customize grid dimensions, toggle magnet pockets and preview with baseplate
- **`bin.scad`**: Customize grid dimensions and height, wall thickness, toggle stacking lip, scoop, `label` (detachable by default, fixed or none), bin base magnet pockets (on by default) and top magnets. `part` switches between the label seated in the bin (`assembly`), bin and label laid out for printing (`print`), the label face down in front of the bin, and `label_fit_test`: the label with a 4mm slice of the bin around its pin holes, a quick print to check the fit with a new filament

All parts have a `debug_anchors` toggle under **Debug Parameters** that shows the BOSL2 anchors, including the baseplate's `"binbase"` anchor. `bin.scad` also has `debug_colors`: bin base and floor green, wall blue, stacking lip red, scoop white, shelf, label supports and top magnet islands charcoal. Labels show their plate yellow and pins red.

### Exporting Variants

The `flattened/` folder contains pre-configured variants for export as self-contained files to MakerWorld or other platforms.

## 📐 Dimensional Standards

All dimensions follow [grizzie17's Gridfinity specification](https://www.printables.com/model/417152-gridfinity-specification) for maximum compatibility.

> [!IMPORTANT]
>
> * Magnet pockets follow the [bin base plan view](https://www.printables.com/model/417152-gridfinity-specification): Ø6.5mm, hole centres 4.8mm in from the bottom lip edge, so 26.2mm apart. Bin base pockets are 2.2mm deep, one layer more than the spec's 2mm, so magnets sit flush or deeper despite magnet tolerances and a sagging pocket ceiling. The baseplate reuses that spacing so bin and plate magnets line up. Other implementations such as [gridfinity-rebuilt](https://github.com/kennetek/gridfinity-rebuilt-openscad) space them 26mm apart, a 0.1mm offset per side that magnets tolerate.
>
> * The stacking lip follows the spec's bin stacking lip profile (0.7mm at 45°, 1.8mm vertical, 1.9mm at 45°).
>
> * Baseplate and stacking lip both stop 0.6mm (three layers) below the spec's sharp 45° top edge: the baseplate at 4.05mm instead of 4.65mm, the lip at 3.8mm instead of 4.4mm. A knife edge can't be printed with a 0.4mm nozzle and a thin top peels off easily, so the slopes end in a flat top: 0.6mm on the lip and the baseplate's outer rim, 1.2mm on the ridges between baseplate cells. Only material is removed, so all parts stay compatible with spec-compliant Gridfinity parts; a 1×1×4 bin is 31.8mm instead of 32.4mm.
>
> * The spec defines no wall or floor thickness and no lip support: the 1.2mm default wall is three 0.4mm lines, the floor is three 0.2mm layers, and the support is a 45° slope from the wall to the lip's inner edge.
>
> * The spec has no baseplate magnet drawing. Baseplate pocket depth (2.4mm) and floor (1mm) follow [gridfinity-rebuilt's constants](https://github.com/kennetek/gridfinity-rebuilt-openscad/blob/main/src/core/standard.scad) (`MAGNET_HOLE_DEPTH`, `h_skel`).

## 📸 Renders

The pictures above are full renders of the scenes in [examples/](examples/), the part pictures of [parts/](parts/). A pre-commit hook fails when a snippet drifts from its scene file. To refresh them:

```bash
find models/gridfinity -path '*/parts/*.scad' -not -name '_*' -exec scadm export-png {} \;
find models/gridfinity -path '*/examples/*.scad' -exec scadm export-png {} \;
scadm export-png models/gridfinity/examples/hero.scad --colorscheme Tomorrow
scadm export-png models/gridfinity/examples/binbase_docked.scad --colorscheme Tomorrow
scadm export-png models/gridfinity/examples/label.scad --colorscheme Tomorrow
scadm export-png models/gridfinity/examples/binbase_magnets.scad --camera 0,0,0,140,0,30,130
scadm export-png models/gridfinity/examples/bin_scoop.scad --camera 0,0,0,50,0,200,150
```

## 📝 License

- **Source Code**: MIT License

## 📚 References

- [show-readme-examples-as-checked-scene-files](../../docs/decisions/show-readme-examples-as-checked-scene-files.md): how the examples and their renders stay in sync
- [hold-detachable-bin-labels-on-pins](../../docs/decisions/hold-detachable-bin-labels-on-pins.md): top magnets and detachable labels, trade-offs and rejected alternatives
- [BOSL2 Library Documentation](https://github.com/BelfrySCAD/BOSL2/wiki)
- [Gridfinity Specification](https://www.printables.com/model/417152-gridfinity-specification) ([mirror, 2026-11-28](https://raw.githubusercontent.com/kellerlabs/assets/main/kellerlab/gridfinity-specification/grizzie17-gridfinity-specification-2026-11-28.pdf))
