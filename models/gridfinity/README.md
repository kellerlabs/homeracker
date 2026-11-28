# 📦 HomeRacker Gridfinity

## 📌 What

Gridfinity-compatible baseplates and bin bases implemented as reusable OpenSCAD modules for anyone to use. This library makes it easy to integrate Gridfinity interfaces into your models.

- **Baseplate**: Use for Gridfinity-compatible shelves or drawers
- **Bin Base**: Use as a foundation for custom Gridfinity bins

## 🤔 Why

Mainly because I can, but also other implementations I found were pretty complicated and I just wanted simple interfaces.

- Standard 42mm Gridfinity grid, compatible with the entire ecosystem
- Parametric OpenSCAD modules, include in your own projects
- Spec-compliant with [grizzie17's Gridfinity specification](https://www.printables.com/model/417152-gridfinity-specification)

## 🔧 How

### Using the Library

Include Gridfinity modules in your OpenSCAD projects:

```scad
include <gridfinity/lib/baseplate.scad>
include <gridfinity/lib/binbase.scad>

// Create a 3×2 baseplate
baseplate(units_x=3, units_y=2);

// Create a 1×2 bin base
binbase(units_x=3, units_y=2);

// Create a 1×2 bin base with 6×2mm magnet pockets in each cell's corners
binbase(units_x=1, units_y=2, magnet_holes=true);

// Create a bin base with a flat top plate (useful as foundation for custom geometry)
binbase_with_topplate(units_x=2, units_y=2, topplate_thickness=2);
```

### Customizing Parts

Open any file in `parts/` with OpenSCAD and use the **Customizer** panel to adjust parameters:

- **`baseplate.scad`**: Customize grid dimensions (x and y units)
- **`binbase.scad`**: Customize grid dimensions, toggle magnet pockets and preview with baseplate

### Exporting Variants

The `flattened/` folder contains pre-configured variants for export as self-contained files to MakerWorld or other platforms.

## 🧩 Core Components

### 1. **Baseplate**
Mounting surface for Gridfinity bins and organizers.
- Standard Gridfinity 42mm grid spacing
- Precise dimensional compliance with grizzie17's specification
- Optimized for 0.4mm nozzle printing
- Compatible with all standard Gridfinity bins

### 2. **Bin Base**
Bottom mounting component for custom Gridfinity-compatible containers.
- Standard Gridfinity 42mm grid spacing
- Matches baseplate cutout geometry
- Stack securely on Gridfinity baseplates
- Optional `magnet_holes`: Ø6.5 × 2mm pockets for 6×2mm disc magnets in each cell's corners, 4.8mm in from the bottom lip edge
- `binbase_with_topplate()` adds a flat plate on top, handy as a foundation for custom geometry
- All modules are BOSL2-attachable (`anchor`, `spin`, `orient`)

## 📐 Dimensional Standards

All dimensions follow [grizzie17's Gridfinity specification](https://www.printables.com/model/417152-gridfinity-specification) for maximum compatibility.

> [!IMPORTANT]
> Magnet pockets follow the [bin base plan view](https://www.printables.com/model/417152-gridfinity-specification) to the dot: Ø6.5 × 2mm, hole centres 4.8mm in from the bottom lip edge, so 26.2mm apart. Other implementations such as [gridfinity-rebuilt](https://github.com/kennetek/gridfinity-rebuilt-openscad) space them 26mm apart, a 0.1mm offset per side that magnets tolerate.

## 📸 Catalog

| Part | Preview |
|------|---------|
| Baseplate | ![Baseplate](parts/renders/baseplate.png) |
| Bin Base | ![Bin Base](parts/renders/binbase.png) |
| Bin Base with Magnets (from below) | ![Bin Base with Magnets](parts/renders/binbase_magnets.png) |

To generate or refresh previews:

```bash
scadm export-png models/gridfinity/parts/<part>.scad
scadm export-png models/gridfinity/parts/binbase.scad -D magnet_holes=true --camera 0,0,0,140,0,30,130 --output models/gridfinity/parts/renders/binbase_magnets.png
```

## 📝 License

- **Source Code**: MIT License

## 📚 References

- [BOSL2 Library Documentation](https://github.com/BelfrySCAD/BOSL2/wiki)
- [Gridfinity Specification](https://www.printables.com/model/417152-gridfinity-specification)
