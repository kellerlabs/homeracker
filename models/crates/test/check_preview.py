"""Check that OpenSCAD can preview every crate part: python models/crates/test/check_preview.py

Previews the parts at their default and largest sizes. The preview shows nothing when a model has too many single pieces.
Exits with 1 when a part fails.
"""

import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from check_mesh import OPENSCAD, OPENSCAD_DIR, PARTS

ELEMENTS_MAX = 2000  # OpenSCAD gives up at 100000

LARGEST = {"units_x": 7, "units_y": 7}
LARGEST_CRATE = {"width_inner": 330, "depth_inner": 330}
PRINT = {"part": '"print"'}

CHECKS = [
    *((path.stem, {}) for path in sorted(PARTS.glob("*.scad"))),
    ("crates", {**LARGEST_CRATE, "height_inner": 330, "mid_ribs": 7}),
    ("lid", LARGEST_CRATE),
    ("bumper", LARGEST_CRATE),
    ("gridfinity_bumper", LARGEST),
    ("gridfinity_lid", {**LARGEST, "magnet_holes": "true"}),
    ("gridfinity_crate", {"units_x": 1, "units_y": 1}),
    ("gridfinity_crate", {**PRINT, "units_x": 1, "units_y": 1}),
    ("gridfinity_crate", {"units_x": 4, "units_y": 2}),
    ("gridfinity_crate", {**PRINT, "units_x": 6, "units_y": 4}),
    ("gridfinity_crate", {**LARGEST, "units_z": 44}),
    ("gridfinity_crate", {**LARGEST, "units_z": 44, "mid_ribs": 7}),  # ribs too close for labels
    ("gridfinity_extension", {**LARGEST, "units_z": 24}),
    ("gridfinity_extension", {**PRINT, **LARGEST}),
]


def elements(folder, index):
    """Preview one part and return the number of elements, or the log when it failed."""
    part, params = CHECKS[index]
    defines = [f"-D{key}={value}" for key, value in params.items()]
    run = subprocess.run(
        [str(OPENSCAD), str(PARTS / f"{part}.scad"), "--preview", "-o", str(Path(folder) / f"{index}.png"), *defines],
        capture_output=True,
        encoding="utf-8",
        check=False,
    )
    log = run.stdout + run.stderr
    found = re.search(r"Normalized CSG tree has (\d+) elements", log)
    return int(found[1]) if found and not re.search(r"WARNING|ERROR:", log) else log


def main():
    """Run all previews in parallel and print one line per part."""
    if OPENSCAD is None:
        sys.exit(f"OpenSCAD not found in {OPENSCAD_DIR}, run scadm install")
    with tempfile.TemporaryDirectory() as folder, ThreadPoolExecutor(4) as pool:
        jobs = [pool.submit(elements, folder, index) for index in range(len(CHECKS))]
        failed = 0
        for (part, params), job in zip(CHECKS, jobs):
            result = job.result()
            passed = isinstance(result, int) and result <= ELEMENTS_MAX
            failed += not passed
            print(f"{'ok  ' if passed else 'FAIL'} {part} {params}: {result} elements")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
