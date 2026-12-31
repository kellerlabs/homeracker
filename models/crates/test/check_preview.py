"""Check that OpenSCAD can preview every crate part: python models/crates/test/check_preview.py

Previews the parts at their default and largest sizes. The preview shows nothing when a model has too many single pieces.
Exits with 1 when a part fails.
"""

import re

from openscad_checks import PARTS, run_checks, run_openscad

ELEMENTS_MAX = 2000  # OpenSCAD gives up at 100000

LARGEST = {"units_x": 7, "units_y": 7}
LARGEST_CRATE = {"width_inner": 330, "depth_inner": 330}
PRINT = {"part": "print"}

CHECKS = [
    *((path.stem, {}) for path in sorted(PARTS.glob("*.scad"))),
    ("crates", {**LARGEST_CRATE, "height_inner": 330, "mid_ribs": 7}),
    ("lid", LARGEST_CRATE),
    ("bumper", LARGEST_CRATE),
    ("gridfinity_bumper", LARGEST),
    ("gridfinity_lid", {**LARGEST, "magnet_holes": True}),
    ("gridfinity_crate", {"units_x": 1, "units_y": 1}),
    ("gridfinity_crate", {**PRINT, "units_x": 1, "units_y": 1}),
    ("gridfinity_crate", {"units_x": 4, "units_y": 2}),
    ("gridfinity_crate", {**PRINT, "units_x": 6, "units_y": 4}),
    ("gridfinity_crate", {**LARGEST, "units_z": 44}),
    ("gridfinity_crate", {**LARGEST, "units_z": 44, "mid_ribs": 7}),  # ribs too close for labels
    ("gridfinity_extension", {**LARGEST, "units_z": 24}),
    ("gridfinity_extension", {**PRINT, **LARGEST}),
]


def check_preview(folder, index):
    """Preview one part and count its elements. Reports the log when it failed."""
    part, params = CHECKS[index]
    succeeded, log = run_openscad(PARTS / f"{part}.scad", folder / f"{index}.png", params, "--preview")
    found = re.search(r"Normalized CSG tree has (\d+) elements", log)
    if not succeeded or not found or re.search(r"WARNING|ERROR:", log):
        return False, f"{part} {params}: {log}"
    return int(found[1]) <= ELEMENTS_MAX, f"{part} {params}: {found[1]} elements"


if __name__ == "__main__":
    run_checks(CHECKS, check_preview)
