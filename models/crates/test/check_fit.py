"""Check that crates, latch, splice bar, lock pin and bins fit together: python models/crates/test/check_fit.py

Intersects the parts from fit.scad in every position a connector passes through and measures the overlap.
Exits with 1 when a result is not the expected one.
"""

import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

FIT = Path(__file__).resolve().parent / "fit.scad"
OPENSCAD_DIR = FIT.parents[3] / "bin" / "openscad"
OPENSCAD = next((p for p in (OPENSCAD_DIR / "openscad.com", OPENSCAD_DIR / "openscad") if p.exists()), None)
TOUCH_VOLUME = 0.01  # mm3, faces that touch leave slivers

# Splice bar insertion, [away from the crate, up] in mm
SPLICE_PATH = [(0, 0), (0, 1.5), (0, 3), (0.8, 3.8), (1.6, 4.6), (2.5, 4.6), (3.5, 4.6), (5, 4.6), (7, 4.6), (9, 4.6)]

# name, parameters, whether the parts may overlap
CHECKS = [
    ("crates stacked", {"clash": "crates"}, False),
    ("lock pin in ribs", {"clash": "pin"}, False),
    ("lock pin in splice bar", {"clash": "pin_splice"}, False),
    ("splice bar pulled straight out", {"clash": "splice", "out": 0.6}, True),
    ("closed latch stretched by the pocket", {"clash": "latch_lower"}, True),
    *((f"splice bar out {o} up {u}", {"clash": "splice", "out": o, "lift": u}, False) for o, u in SPLICE_PATH),
    *(
        (f"latch turned {turn} deg, out {out}", {"clash": "latch", "turn": turn, "out": out}, False)
        for turn in (0, 20, 45, 70, 90, 120)
        for out in (0, -1.1)
    ),
    ("magnets in the Gridfinity crate", {"clash": "magnets"}, False),
    ("6 unit bin in a 6 unit crate", {"clash": "bin"}, False),
    ("6 unit bin without lip under a stacked crate", {"clash": "bin_stacked"}, False),
    ("6 unit bin with lip under a stacked crate", {"clash": "bin_lip"}, True),
    ("Gridfinity lid on its crate", {"clash": "lid_crate"}, False),
    ("6 unit bin with lip under the lid", {"clash": "lid_bin"}, False),
    ("6 unit bin without lip under the lid", {"clash": "lid_bin_no_lip"}, False),
    ("wall extension on a Gridfinity crate", {"clash": "extension"}, False),
    ("12 unit bin in a crate with extension and lid", {"clash": "extension_bin"}, False),
    # lowest crate, and one with a mid rib right below the pockets
    *(
        (f"{name}, {label}", {**params, **variant}, False)
        for label, variant in (
            ("lowest crate", {"height_inner": 40}),
            ("mid rib", {"height_inner": 73, "mid_ribs": 1}),
            ("lid", {"lid": 1}),
        )
        for name, params in (
            ("crates stacked", {"clash": "crates"}),
            ("lock pin in ribs", {"clash": "pin"}),
            ("splice bar inserted", {"clash": "splice"}),
            ("splice bar half way in", {"clash": "splice", "out": 5, "lift": 4.6}),
            ("latch turned 120 deg", {"clash": "latch", "turn": 120}),
        )
    ),
]


def volume(stl):
    """Return the volume of an ASCII STL in mm3."""
    points = [
        tuple(map(float, line.split()[1:])) for line in stl.read_text(encoding="utf-8").splitlines() if "vertex" in line
    ]
    total = 0
    for a, b, c in zip(points[::3], points[1::3], points[2::3]):
        total += (
            a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])
        )
    return abs(total) / 6


def overlap(stl, params):
    """Return the volume shared by the parts that fit.scad intersects for these parameters."""
    defines = [f'-D{key}="{value}"' if isinstance(value, str) else f"-D{key}={value}" for key, value in params.items()]
    run = subprocess.run(
        [str(OPENSCAD), str(FIT), "-o", str(stl), "--export-format=asciistl", *defines],
        capture_output=True,
        encoding="utf-8",
        check=False,
    )
    log = run.stdout + run.stderr
    if "WARNING" in log or "ERROR" in log or (not stl.exists() and "object is empty" not in log):
        raise RuntimeError(f"{params}: {log}")
    return volume(stl) if stl.exists() else 0


def main():
    """Run all checks in parallel and print one line per check."""
    if OPENSCAD is None:
        sys.exit(f"OpenSCAD not found in {OPENSCAD_DIR}, run scadm install")
    with tempfile.TemporaryDirectory() as folder, ThreadPoolExecutor(min(8, os.cpu_count() or 1)) as pool:
        jobs = [pool.submit(overlap, Path(folder) / f"{i}.stl", params) for i, (_, params, _) in enumerate(CHECKS)]
        failed = 0
        for (name, _, may_overlap), job in zip(CHECKS, jobs):
            shared = job.result()
            passed = (shared > TOUCH_VOLUME) == may_overlap
            failed += not passed
            print(f"{'ok  ' if passed else 'FAIL'} {name}: {shared:.3f} mm3 overlap")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
