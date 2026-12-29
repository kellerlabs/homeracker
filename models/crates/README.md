# 📦 Crates

Thin-walled crates that stack and lock together, with no moving parts on the crate itself.

> [!NOTE]
> Work in progress. The closing stations are test-printed, a complete crate is not.

## 📌 What

- **Stacking**: a crate centers itself in the rim of the one below and also stands there without any connector.
- **Closing stations**: rib pairs on all four sides take either a latch or a splice bar. Everything stays inside the crate's outline.
- **Any size**: cavity, bottom and number of stations are parameters.
- **Gridfinity crate**: a crate with a baseplate and magnet pockets built into its bottom, sized in grid units.

![Open closing station](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/closing_station_open.jpg)

## 🔗 Joining Crates

| Connector | Material | Use |
|---|---|---|
| 🔴 [Latch](parts/latch.scad) | TPU 95A | Transport and everything you open often |
| 🟣 [Splice bar](parts/splice_bar.scad) + [lock pin](../core/README.md) | Rigid filament | Joints that stay closed, such as wall extensions |

Tips for latches:

- 🔁 Latches are consumables, so keep spares and replace one when the crates start to wobble. There is no data yet on how fast they wear, a [creep test](latch-creep-test.md) is running.
- 🖨️ Test latches are printed in TPU 95A with 3 walls and 100% infill in a rectilinear pattern.
- 🌡️ Don't leave closed latches in the heat, for example in a parked car. They deform permanently and lose tension.

See [join-crates-with-tpu-latches-and-splice-bars](../../docs/decisions/join-crates-with-tpu-latches-and-splice-bars.md) for the reasons and the creep data.

## 📸 Catalog

| Part | Render | Printed |
|---|---|---|
| [Crate](parts/crates.scad) | ![Crate](parts/renders/crates.png) | |
| [Gridfinity crate](parts/gridfinity_crate.scad) | ![Gridfinity crate](parts/renders/gridfinity_crate.png) | |
| [Gridfinity wall extension](parts/gridfinity_extension.scad) | ![Gridfinity wall extension](parts/renders/gridfinity_extension.png) | |
| [Lid](parts/lid.scad), shown upside down | ![Lid](parts/renders/lid.png) | |
| [Gridfinity lid](parts/gridfinity_lid.scad), shown upside down | ![Gridfinity lid](parts/renders/gridfinity_lid.png) | |
| [Latch](parts/latch.scad) | ![Latch](parts/renders/latch.png) | ![Latch in a closing station](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/closing_station_latch.jpg) |
| [Splice bar](parts/splice_bar.scad) | ![Splice bar](parts/renders/splice_bar.png) | ![Splice bar in a closing station](https://raw.githubusercontent.com/kellerlabs/assets/main/homeracker/models/crates/closing_station_splice_bar.jpg) |

## 🔧 Configuration

| Parameter | Default | Meaning |
|---|---|---|
| `width_inner`, `depth_inner` | 84 | Cavity in mm. The footprint is 20mm larger. |
| `height_inner` | 82 | Cavity height in mm. A stacked crate adds this plus the bottom, at least 42mm together. |
| `bottom_strength` | 2 | Thickness of the bottom in mm. Wide or heavily loaded crates need more. 0 makes a wall extension. |
| `mid_ribs` | 0 | Horizontal ribs, spread evenly between the rims. One needs at least 75mm of cavity plus bottom, each further one 37.5mm more, so that lock pins remain reachable. |
| `stations_x`, `stations_y` | 0 | Closing stations per side, at most one per 39mm. 0 places as many as fit. |

Values that don't fit are reduced with a warning in the console.

In code, `crate()` has the anchors `"stack"` for the next crate and `"station_<side>_<i>"` for connectors:

```openscad
crate([84, 84, 82])
  attach("stack", BOTTOM) crate([84, 84, 40])
    attach("station_front_0", "station") crate_latch();
```

### 📐 Gridfinity crate

| Parameter | Default | Meaning |
|---|---|---|
| `units_x`, `units_y` | 2 | Inner size in units of 42mm, 1 to 7. |
| `units_z` | 6 | Inner height in units of 7mm, 6 to 44. The largest crate, 7 x 7 x 44, is 314 x 314 x 313mm outside. |
| `magnet_holes` | true | Pockets for 6x2mm magnets in each cell's corners. |
| `mid_ribs` | 0 | Horizontal ribs, spread evenly between the rims. 0 places one per 84mm of outer height. |

- All sizes are inner measurements. Bins stand on the bottom, so the grid and the magnets take none of the height.
- The bottom is 2.8mm thick: 2.2mm for magnets and glue, 0.6mm below them. The grid stiffens it.
- ⚠️ A stacking lip needs 3.8mm on top of a bin's own units. Under the lid there is space for it. Under another crate, the topmost bin has to be one without a lip, or one unit lower.

Lowest inner heights with closing stations at top and bottom:

| Part | Units | Height from seam to seam |
|---|---|---|
| Crate with bottom | 6 (42mm) | 44.8mm |
| Wall extension | 6 (42mm) | 42mm |
| Lid | 0 | 8.2mm |

At 5 units the lock pin hole at the top runs into the cradle at the bottom. See [build-gridfinity-grid-into-crate-bottom](../../docs/decisions/build-gridfinity-grid-into-crate-bottom.md).

### 🧱 Wall extensions

- An extension is a crate without a bottom. It goes between a crate and its lid, or on another extension.
- [gridfinity_extension.scad](parts/gridfinity_extension.scad) adds 6, 12 or 24 units. Combine them for other heights, for example 24 + 6 for 30.
- Join extensions with splice bars when they stay on, with latches when they come off often.

### 🎩 Lids

- A lid takes the same latches and splice bars as a crate on top would. Size and stations have to match the crate.
- Print it upside down, as the parts files place it. It needs no supports.
- The underside of the Gridfinity lid is a bin base grid. It nests in the stacking lips of the topmost bins and keeps them in place, with `magnet_holes` also magnetically on bins with top magnets.
- The top is flat, so a crate on top of a lid isn't held in place.

## 🎨 Two-color prints

Walls and bottom are charcoal, rims, ribs and closing stations yellow. To print them that way with Bambu Studio 2.5 or newer:

1. Export the part as 3MF and save the file.
2. Import the file in Bambu Studio and assign a filament to each color in the dialog.

Sending the part to Bambu Studio straight from OpenSCAD can lose the colors.

## 🧪 Testing

Run both after every change to a crate, station, lid or connector:

- `python models/crates/test/check_fit.py` measures whether crates, lids, latch, splice bar and lock pin overlap anywhere on their way in and out, and whether bins and magnets fit the Gridfinity crate.
- `python models/crates/test/check_mesh.py` exports all parts in several sizes and looks for non-manifold edges and loose bodies.

## 🗃️ History

The [drafts](https://github.com/kellerlabs/assets/tree/main/homeracker/models/crates/drafts) show how the closing stations evolved, with sources and STLs.

## 🗺️ Planned

- Low bottoms and detachable label plates
- L-shaped rails that carry the lowest crate by its bottom rim in a HomeRacker frame

### 💡 Ideas

Not planned for now:

- A checkbox that adds height for the stacking lip of the topmost bin. Heights then stop being multiples of 7mm.
- Wall extensions in every height from 6 units up. The three sizes are easier to reuse when a crate gets rebuilt for new contents.
- A bumper bottom in TPU for AMS. It connects to nothing below, so it can have a smaller footprint.
