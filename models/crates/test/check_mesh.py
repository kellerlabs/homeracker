"""Check that slicers accept every crate part: python models/crates/test/check_mesh.py

Exports the parts in several sizes as 3MF. Each has to have the expected number of bodies, and each edge has to join
exactly two triangles. Slicers report anything else as non-manifold edges.
Exits with 1 when a part fails.
"""

import collections
import os
import re
import subprocess
import sys
import tempfile
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

PARTS = Path(__file__).resolve().parents[1] / "parts"
OPENSCAD_DIR = PARTS.parents[2] / "bin" / "openscad"
OPENSCAD = next((p for p in (OPENSCAD_DIR / "openscad.com", OPENSCAD_DIR / "openscad") if p.exists()), None)
TRIANGLE = re.compile(r'<triangle v1="(\d+)" v2="(\d+)" v3="(\d+)"')

# part, parameters, number of bodies when it isn't one
CHECKS = [
    ("latch", {}),
    ("splice_bar", {}),
    ("label_plate", {}),
    ("label_plate", {"width": 106.6, "text": '""'}),
    ("label_plate", {"custom_width": 19}),
    ("crates", {}),
    ("crates", {"width_inner": 42, "depth_inner": 42, "height_inner": 40}),
    ("crates", {"width_inner": 100, "depth_inner": 137, "height_inner": 150, "mid_ribs": 3}),
    ("crates", {"width_inner": 210, "depth_inner": 168, "bottom_strength": 4}),
    ("crates", {"bottom_strength": 0}),
    ("crates", {"label_slits": "false"}),
    ("lid", {}),
    ("lid", {"width_inner": 210, "depth_inner": 137}),
    ("bumper", {}),
    ("bumper", {"width_inner": 210, "depth_inner": 137}),
    ("gridfinity_crate", {"part": '"print"', "units_x": 1, "units_y": 1}),
    ("gridfinity_crate", {"part": '"print"'}, 2),
    ("gridfinity_crate", {"part": '"print"', "units_x": 2, "units_y": 6}, 4),
    ("gridfinity_crate", {"part": '"print"', "units_x": 6, "units_y": 4}, 5),
    ("gridfinity_extension", {"part": '"print"'}, 2),
    ("gridfinity_extension", {"part": '"print"', "units_x": 2, "units_y": 6}, 4),
    *(
        (part, {"units_x": x, "units_y": y, **height})
        for part, height in (
            ("gridfinity_crate", {"labels": "false"}),
            ("gridfinity_crate", {"labels": "false", "units_z": 12}),
            ("gridfinity_extension", {"labels": "false"}),
            ("gridfinity_extension", {"labels": "false", "units_z": 24}),
            ("gridfinity_lid", {"magnet_holes": "true"}),
            ("gridfinity_bumper", {}),
        )
        for x, y in ((1, 1), (2, 3), (4, 5), (7, 6))
    ),
]


def defects(folder, index):
    """Export one part and return the number of edges without exactly two triangles and the number of bodies."""
    part, params = CHECKS[index][:2]
    output = Path(folder) / f"{index}.3mf"
    defines = [f"-D{key}={value}" for key, value in params.items()]
    run = subprocess.run(
        [str(OPENSCAD), str(PARTS / f"{part}.scad"), "-o", str(output), *defines],
        capture_output=True,
        encoding="utf-8",
        check=False,
    )
    if not output.exists() or re.search(r"WARNING|ERROR:", run.stderr + run.stdout):
        raise RuntimeError(f"{part} {params}: {run.stdout}{run.stderr}")
    with zipfile.ZipFile(output) as archive:
        model = archive.read("3D/3dmodel.model").decode()
    edges, parent = collections.Counter(), {}

    def find(node):
        while parent.setdefault(node, node) != node:
            parent[node] = parent[parent[node]]
            node = parent[node]
        return node

    for match in TRIANGLE.finditer(model):
        a, b, c = map(int, match.groups())
        for start, end in ((a, b), (b, c), (c, a)):
            edges[min(start, end), max(start, end)] += 1
            parent[find(start)] = find(end)
    return sum(count != 2 for count in edges.values()), len({find(node) for node in list(parent)})


def main():
    """Run all checks in parallel and print one line per part."""
    if OPENSCAD is None:
        sys.exit(f"OpenSCAD not found in {OPENSCAD_DIR}, run scadm install")
    with tempfile.TemporaryDirectory() as folder, ThreadPoolExecutor(max(1, (os.cpu_count() or 1) // 2)) as pool:
        jobs = [pool.submit(defects, folder, index) for index in range(len(CHECKS))]
        failed = 0
        for (part, params, *expected), job in zip(CHECKS, jobs):
            bad_edges, bodies = job.result()
            passed = bad_edges == 0 and bodies == (expected or [1])[0]
            failed += not passed
            print(f"{'ok  ' if passed else 'FAIL'} {part} {params}: {bad_edges} bad edges, {bodies} bodies")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
