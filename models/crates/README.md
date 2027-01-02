# 📦 Crates

![Two stacked crates on a bumper, with latches, label plates and a bin](examples/renders/hero.png)

Thin-walled crates that stack and lock together, with no moving parts on the crate itself.

> [!NOTE]
> All Gridfinity parts, latch, splice bar and label plates are test-printed, in sizes up to 2 x 2 units.

## 📌 What

- **Stacking**: a crate centers itself in the rim of the one below and also stands there without any connector.
- **Closing stations**: rib pairs on all four sides take either a latch or a splice bar. Everything stays inside the crate's outline.
- **Any size**: cavity, bottom and number of stations are parameters.
- **Labels**: detachable plates that stand in slits beside the closing stations.
- **Bumper**: a soft TPU bottom for the lowest crate that absorbs shocks.
- **Gridfinity crate**: a crate with a baseplate and magnet pockets built into its bottom, sized in grid units. Its underside nests in the stacking lips of the bins below.

![Open closing station](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/closing_station_open.jpg)

## 🤔 Why

- **Ribs carry the load**: rims and ribs keep the 1.2mm walls stiff, and the closing stations fit into their depth.
- **Connectors are separate parts**: latches wear, so they can be replaced on their own, and the crate prints without supports.
- **The grid is part of the bottom**: it stiffens the crate and leaves the full inner height for bins.

## 🔗 Joining Crates

| Connector | Material | Use |
|---|---|---|
| 🔴 [Latch](parts/latch.scad) | TPU 95A | Transport and everything you open often |
| 🟣 [Splice bar](parts/splice_bar.scad) + [lock pin](../core/README.md) | Rigid filament | Joints that stay closed, such as wall extensions |

Tips for latches:

- 🔁 Latches are consumables, so keep spares and replace one when the crates start to wobble. In a running [creep test](latch-creep-test.md), about half of the stretch became permanent within 24 hours.
- 🖨️ Test latches are printed in TPU 95A with 3 walls and 100% infill in a rectilinear pattern.
- 🌡️ Don't leave closed latches in the heat, for example in a parked car. They deform permanently and lose tension.

See [join-crates-with-tpu-latches-and-splice-bars](../../docs/decisions/join-crates-with-tpu-latches-and-splice-bars.md) for the reasons and the creep data.

## 📸 Catalog

| Part | Render | Printed |
|---|---|---|
| [Crate](parts/crates.scad) | ![Crate](parts/renders/crates.png) | |
| [Gridfinity crate](parts/gridfinity_crate.scad) | ![Gridfinity crate](parts/renders/gridfinity_crate.png) | ![Two printed Gridfinity crates from above](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_1x1x6_top.jpg) |
| [Gridfinity wall extension](parts/gridfinity_extension.scad) | ![Gridfinity wall extension](parts/renders/gridfinity_extension.png) | ![Printed crate, wall extension and lid](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_extension_lid_1x1_parts.jpg) |
| [Lid](parts/lid.scad), shown upside down | ![Lid](parts/renders/lid.png) | |
| [Gridfinity lid](parts/gridfinity_lid.scad), shown upside down | ![Gridfinity lid](parts/renders/gridfinity_lid.png) | ![Underside of a printed lid](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_lid_1x1_underside.jpg) |
| [Bumper](parts/bumper.scad) | ![Bumper](parts/renders/bumper.png) | |
| [Gridfinity bumper](parts/gridfinity_bumper.scad) | ![Gridfinity bumper](parts/renders/gridfinity_bumper.png) | ![Crate on a bumper, with wall extension, latch and label plates](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2_extension_bumper.jpg) |
| [Label plate](parts/label_plate.scad), shown face down | ![Label plate](parts/renders/label_plate.png) | ![Two label plates in a wall extension](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/label_plates_in_extension.jpg) |
| [Latch](parts/latch.scad) | ![Latch](parts/renders/latch.png) | ![Latch in a closing station](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/closing_station_latch.jpg) |
| [Splice bar](parts/splice_bar.scad) | ![Splice bar](parts/renders/splice_bar.png) | ![Splice bar in a closing station](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/closing_station_splice_bar.jpg) |

Two printed Gridfinity crates of 1 x 1 x 6 units, stacked:

| Without connectors | With latches | With a splice bar and lock pin |
|---|---|---|
| ![Stacked crates](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_1x1x6_stacked.jpg) | ![Stacked crates with latches](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_1x1x6_stacked_latches.jpg) | ![Stacked crates with a splice bar](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_1x1x6_stacked_splice_bar.jpg) |

A Gridfinity crate of 2 x 2 x 6 units in two colors:

| Crate | With label plates |
|---|---|
| ![Two-color crate](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2x6_two_color.jpg) | ![Two-color crate with label plates](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2x6_label_plates.jpg) |

With bins of 6 units inside. Their stacking lips stick out and hold the crate or lid above:

| One 2 x 2 bin | Bins of 1 x 1 and 1 x 2 |
|---|---|
| ![Crate with a 2 x 2 bin](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2x6_with_bin_2x2.jpg) | ![Crate with a 1 x 1 and a 1 x 2 bin](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2x6_with_bins_1x1_1x2.jpg) |

The grooves in the underside take the stacking lips of the bins below:

| Stacking lip above the rim | Underside | Stacked, with an extension on top |
|---|---|---|
| ![Bin in a crate, its stacking lip stands above the rim](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2x6_bin_lip_sticking_out.jpg) | ![Underside of a crate above a crate with bins](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2x6_underside_above_bins.jpg) | ![Two crates and an extension on a bumper](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2_stacked_extension_bumper.jpg) |

Three crates and a wall extension of 2 x 2 units on a bumper, joined with latches (red) and splice bars (yellow):

![Three crates and a wall extension stacked on a bumper](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2_stack_of_four_bumper.jpg)

With wall extension and lid, and with one more crate added at the bottom:

| Crate, extension and lid | Another crate below |
|---|---|
| ![Crate with extension and lid](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_extension_lid_1x1_stacked.jpg) | ![Two crates, extension and lid](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_tower_1x1.jpg) |

## 🔧 Configuration

| Parameter | Default | Meaning |
|---|---|---|
| `width_inner`, `depth_inner` | 84 | Cavity in mm. The footprint is 20mm larger. |
| `height_inner` | 82 | Cavity height in mm. A stacked crate adds this plus the bottom, at least 42mm together. |
| `bottom_strength` | 2 | Thickness of the bottom in mm. Wide or heavily loaded crates need more. 0 makes a wall extension. |
| `mid_ribs` | 0 | Horizontal ribs, spread evenly between the rims. One needs at least 75mm of cavity plus bottom, each further one 37.5mm more, so that lock pins remain reachable. |
| `stations_x`, `stations_y` | 0 | Closing stations per side, at most one per 39mm. 0 places as many as fit. |
| `label_slits` | true | Slits for [label plates](#️-labels) on all four sides. |

Values that don't work are moved to the closest one that does, with a warning in the console.

In code, `crate()` has the anchors `"stack"` for the next crate and `"station_<side>_<i>"` for connectors:

```openscad
crate([84, 84, 82])
  attach("stack", BOTTOM) crate([84, 84, 40])
    attach("station_front_0", "station") crate_latch();
```

A Gridfinity stack with bumper, latches, label plates and a bin:

<!-- example: examples/hero.scad -->
```scad
gridfinity_crate_bumper(2, 2, shrinkage = 0) attach("seat", BOTTOM) gridfinity_crate(2, 2, 6) {
  gridfinity_crate_label_set(2, 2);
  attach("stack", BOTTOM) gridfinity_crate(2, 2, 6) {
    gridfinity_crate_label_set(2, 2);
    attach("floor", BOTTOM) back(GRIDFINITY_BASE_UNIT / 2) bin(2, 1, 6);
    for (side = ["front", "right"]) attach(str("station_", side, "_0"), "station") crate_latch();
  }
}
```

![Two stacked crates on a bumper, with latches, label plates and a bin](examples/renders/hero.png)

### 📐 Gridfinity crate

| Parameter | Default | Meaning |
|---|---|---|
| `part` | assembly | `assembly` shows the labels on the crate, `print` lays crate and labels out side by side. ⚠️ Switch to `print` before you export. |
| `units_x`, `units_y` | 2 | Inner size in units of 42mm, 1 to 7. |
| `units_z` | 6 | Inner height in units of 7mm, 6 to 44. The largest crate, 7 x 7 x 44, is 314 x 314 x 314mm outside. |
| `magnet_holes` | true | Pockets for 6x2mm magnets in each cell's corners. |
| `size_mark` | true | Size in grid units, such as `6x7x17`, engraved into the underside of the front left cell. It reads upright when you tip the crate back. |
| `mid_ribs` | 0 | Horizontal ribs, spread evenly between the rims. 0 places one per 84mm of outer height. |
| `label_slits` | true | Slits for [label plates](#️-labels) on all four sides. |
| `labels` | true | One blank label plate of each size that fits. Split the object in the slicer to move them separately. |

- All sizes are inner measurements. Bins stand on the bottom, so the grid and the magnets take none of the height.
- The bottom is 3.8mm thick: 2.2mm for magnets and glue, 1.6mm below them. This leaves 1.2mm between the grid and the grooves in the underside.
- A stacking lip rises 3.8mm above a bin's own units. Crates and lids have grooves for it in their underside, so a 6 unit crate takes 6 unit bins with or without a lip.

Lowest inner heights with closing stations at top and bottom:

| Part | Units | Height from seam to seam |
|---|---|---|
| Crate with bottom | 6 (42mm) | 45.8mm |
| Wall extension | 6 (42mm) | 42mm |
| Lid | 0 | 8.2mm |

At 5 units the lock pin hole at the top runs into the cradle at the bottom. See [build-gridfinity-grid-into-crate-bottom](../../docs/decisions/build-gridfinity-grid-into-crate-bottom.md).

### 🧱 Wall extensions

- An extension is a crate without a bottom. It goes between a crate and its lid, or on another extension. [Inside view](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_crate_2x2_extension_bumper_inside.jpg)
- [gridfinity_extension.scad](parts/gridfinity_extension.scad) adds 6, 12 or 24 units. Combine them for other heights, for example 24 + 6 for 30.
- Its `part`, `label_slits` and `labels` settings work like on the crate. ⚠️ Switch to `print` before you export.
- Join extensions with splice bars when they stay on, with latches when they come off often.

### 🎩 Lids

- A lid takes the same latches and splice bars as a crate on top would. Size and stations have to match the crate.
- Print it upside down, as the parts files place it. It needs no supports, and the top gets the print bed's texture.
- The underside of the Gridfinity lid is the same bin base grid as on the Gridfinity crate. It nests in the stacking lips of the topmost bins and keeps them in place, with `magnet_holes` also magnetically on bins with top magnets.
- It also fits on a single bin with a stacking lip, as a [hat](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/gridfinity_lid_1x1_on_bin.jpg).
- The top is flat, so a crate on top of a lid isn't held in place.

### 🛡️ Bumpers

- A bumper snaps over the bottom rim of the lowest crate. Nothing connects below it. Size and stations have to match the crate.
- **Put on**: press the crate in until it snaps in all around.
- **Take off**: pull it off one corner after the other.
- Print it in TPU for AMS, as the parts files place it, without supports:

| Setting | Value |
|---|---|
| Walls | 2, Arachne |
| Infill | 10% gyroid |
| Top shell layers | 3, with a top shell thickness of 0 |

- `shrinkage` is 0.3%, measured on Bambu Lab TPU for AMS. ⚠️ On large crates a wrong value adds up to more than the 0.2mm of grip on each side, so measure your filament on a small bumper first.

See [protect-crates-with-snap-on-tpu-bumpers](../../docs/decisions/protect-crates-with-snap-on-tpu-bumpers.md).

### 🏷️ Labels

Every field beside or between closing stations has a slit in the rib below it. Fields need 19.7mm of width and 39mm of height, so sides of 1 Gridfinity unit have none.

- **Put on**: tilt the top of the [label plate](parts/label_plate.scad) slightly to the front and push its foot into the slit. The foot is a springy loop that clicks into the hollow ends of the slit.
- **Take off**: tilt one side up first, then pull the plate up by 5mm and take it out to the front.
- The foot wears when a plate is changed many times. Print a new one when it gets loose.

The foot is the same on all plates, so any plate fits any slit that has room for its width. The wide part rests on the rib's slope, which keeps wide plates level. These are the widest plates for Gridfinity crates:

| Size | Width | Fits beside a station | Fits between two stations |
|---|---|---|---|
| S | 28.2mm | 2 and 4 units | |
| M | 49.2mm | 3, 5, 6 and 7 units | |
| L | 64.6mm | | 4, 5 and 7 units |
| XL | 106.6mm | | 6 units |

[gridfinity_crate.scad](parts/gridfinity_crate.scad) and [gridfinity_extension.scad](parts/gridfinity_extension.scad) add one blank plate of each size that fits. For text, print [label_plate.scad](parts/label_plate.scad), in Orbitron Black or Source Code Pro Medium. `scadm install` downloads both [fonts](../essentials/README.md#-fonts). On other crates, the widest plate is 0.2mm narrower than the field.

See [hold-crate-labels-in-slits](../../docs/decisions/hold-crate-labels-in-slits.md).

## 🎨 Two-color prints

Walls and bottom are charcoal, rims, ribs and closing stations yellow. To print them that way with Bambu Studio 2.5 or newer:

1. Export the part as 3MF and save the file.
2. Import the file in Bambu Studio and assign a filament to each color in the dialog.

Sending the part to Bambu Studio straight from OpenSCAD can lose the colors.

Text added to a label in Bambu Studio shows in the preview but not after slicing, because the import paints every face. Split the import into objects, select the label and erase all its paint under **Color Painting**. Then set the label's filament and add the text.

## 🧪 Testing

CI runs all three on every PR that touches a model. Run them locally after every change to a crate, station, lid, bumper, label or connector:

- `python models/crates/test/check_fit.py` measures whether crates, lids, latch, splice bar, lock pin and labels overlap anywhere on their way in and out, whether the bumper grips the crate, and whether bins and magnets fit the Gridfinity crate.
- `python models/crates/test/check_mesh.py` exports all parts in several sizes and looks for non-manifold edges and loose bodies.
- `python models/crates/test/check_preview.py` previews all parts up to the largest sizes, since OpenSCAD's preview stays empty when a model has too many single pieces.

## 📸 Renders

The label plate has its own color scheme, since charcoal disappears on the default one:

```bash
find models/crates -path '*/parts/*.scad' -not -name '_*' -exec scadm export-png {} \;
find models/crates -path '*/examples/*.scad' -exec scadm export-png {} \;
scadm export-png models/crates/parts/label_plate.scad --colorscheme Metallic
```

## 🗃️ History

The [drafts](https://github.com/kellerlabs/assets/tree/main/homeracker/models/crates/drafts) show how the closing stations evolved, with sources and STLs.

## 🗺️ Planned

- L-shaped rails that carry the lowest crate by its bottom rim in a HomeRacker frame, with storage for bumpers and lids ([#684](https://github.com/kellerlabs/homeracker/issues/684))

### 💡 Ideas

Not planned for now:

- Wall extensions in every height from 6 units up. The three sizes are easier to reuse when a crate gets rebuilt for new contents.
- 1mm thin label plates that bend into place between two ribs. Each rib distance needs its own plate.

## 📚 References

- [Gridfinity](../gridfinity/README.md): bins, bin bases and baseplates that these crates are built around
- [Core](../core/README.md): lock pins and the HomeRacker frame
