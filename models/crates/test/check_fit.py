"""Check that crates, connectors, labels, bumper and bins fit together: python models/crates/test/check_fit.py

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
NO_OVERLAP = "ERROR: Current top level object is empty."  # how OpenSCAD reports parts that share nothing

# Splice bar insertion, [away from the crate, up] in mm
SPLICE_PATH = [(0, 0), (0, 1.5), (0, 3), (0.8, 3.8), (1.6, 4.6), (2.5, 4.6), (3.5, 4.6), (5, 4.6), (7, 4.6), (9, 4.6)]

# Label plate removal, [away from the crate, up] in mm
# The foot's springy loop has to bend on the way up, so it is only checked where it is free
LABEL_PATH = [(0, 0), (0, 0.7), (1, 5), (2.5, 5), (4, 5), (6, 5), (10, 5)]
LABEL_LIFTS = (0, 1, 2, 3, 4, 5)

# Every kind of field on a side: grid units, field from the left
LABEL_FIELDS = [(2, 0), (2, 1), (3, 0), (4, 0), (4, 1), (5, 0), (5, 1), (6, 0), (6, 1), (7, 0), (7, 1)]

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
    ("6 unit bin with lip under a stacked crate", {"clash": "bin_lip"}, False),
    ("6 unit bin up 0.2 under a stacked crate", {"clash": "bin_lip", "lift": 0.2}, False),
    ("6 unit bin up 0.4 under a stacked crate", {"clash": "bin_lip", "lift": 0.4}, True),
    ("Gridfinity crate on its crate", {"clash": "gridfinity_crates"}, False),
    ("Gridfinity lid on its crate", {"clash": "lid_crate"}, False),
    ("6 unit bin with lip under the lid", {"clash": "lid_bin"}, False),
    ("6 unit bin without lip under the lid", {"clash": "lid_bin_no_lip"}, False),
    ("wall extension on a Gridfinity crate", {"clash": "extension"}, False),
    ("12 unit bin in a crate with extension and lid", {"clash": "extension_bin"}, False),
    *(
        (f"label out {out} up {up}, row {row}", {"clash": "label", "out": out, "lift": up, **rows}, False)
        for row, rows in ((0, {}), (1, {"label_units": [2, 12], "label_row": 1}))
        for out, up in LABEL_PATH
    ),
    *(
        (f"wide part of the label up {up}", {"clash": "label", "label_wide_part": 1, "lift": up}, False)
        for up in LABEL_LIFTS
    ),
    *((f"label held at up {up}", {"clash": "label", "lift": up}, True) for up in (1.5, 2.5)),
    ("label pulled straight out", {"clash": "label", "out": 0.4}, True),
    ("label pushed down", {"clash": "label", "lift": -0.1}, True),
    ("label moved to a side", {"clash": "label", "side": 0.09}, False),
    ("label moved too far to a side", {"clash": "label", "side": 0.2}, True),
    *(
        (
            f"label {units} units, field {field}, up {up}",
            {"clash": "label", "label_units": [units, 6], "label_field": field, "lift": up},
            False,
        )
        for units, field in LABEL_FIELDS
        for up in (0, 0.7)
    ),
    # 1.6mm down is 1.13mm across the grid's 45 degree slopes
    ("wall between grid and lip grooves is thick enough", {"clash": "bottom", "lift": -1.6}, False),
    ("wall between grid and lip grooves is measured", {"clash": "bottom", "lift": -1.8}, True),
    ("bumper without grip under a crate", {"clash": "bumper", "bumper_grip": 0}, False),
    ("bumper grips the crate's rim", {"clash": "bumper"}, True),
    ("bumper's lip holds the crate", {"clash": "bumper", "bumper_grip": 0, "lift": 0.5}, True),
    ("crate above the bumper", {"clash": "bumper", "lift": 5}, False),
    ("lock pin without grip beside a label", {"clash": "label_pin"}, False),
    *((f"lock pin pulled out {out} over a label", {"clash": "label_pin", "pin_out": out}, False) for out in (5, 10, 20)),
    ("lock pin with grip beside a label", {"clash": "label_pin", "label_pin_grip": 0}, False),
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
    problems = log.replace(NO_OVERLAP, "")
    if "WARNING" in problems or "ERROR" in problems or (not stl.exists() and NO_OVERLAP not in log):
        raise RuntimeError(f"{params}: {log}")
    return volume(stl) if stl.exists() else 0


def main():
    """Run all checks in parallel and print one line per check."""
    if OPENSCAD is None:
        sys.exit(f"OpenSCAD not found in {OPENSCAD_DIR}, run scadm install")
    with tempfile.TemporaryDirectory() as folder, ThreadPoolExecutor(max(1, (os.cpu_count() or 1) // 2)) as pool:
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
